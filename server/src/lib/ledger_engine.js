import { DomainError, addCheckedPaise, parsePaise } from './money.js';
import { daysBetween } from './dates.js';

export const DEFAULT_THRESHOLDS = Object.freeze({
  first: 8,
  overdue: 16,
  critical: 31,
});

export function validateThresholds(thresholds = DEFAULT_THRESHOLDS) {
  const { first, overdue, critical } = thresholds;
  if (
    !Number.isInteger(first) ||
    !Number.isInteger(overdue) ||
    !Number.isInteger(critical) ||
    first < 1 ||
    !(first < overdue) ||
    !(overdue < critical) ||
    critical > 3650
  ) {
    throw new DomainError('VALIDATION_ERROR', 'Thresholds must satisfy 1 <= first < overdue < critical <= 3650.');
  }
  return { first, overdue, critical };
}

/**
 * Resolves append-only ledgerEvents for a single customer into effective entries,
 * enforcing single-reversal-per-target and chain integrity.
 */
export function resolveCustomerEffectiveEntries(events) {
  const byId = new Map();
  const reversalsByTarget = new Map();
  const replacementsByTarget = new Map();

  for (const ev of events) {
    if (byId.has(ev.entryId)) {
      throw new DomainError('VALIDATION_ERROR', `Duplicate entryId: ${ev.entryId}`);
    }
    byId.set(ev.entryId, ev);
  }

  for (const ev of events) {
    if (ev.eventRole === 'reversal') {
      if (!ev.targetId || !byId.has(ev.targetId)) {
        throw new DomainError('VALIDATION_ERROR', `Reversal target not found: ${ev.targetId}`);
      }
      const target = byId.get(ev.targetId);
      if (target.eventRole === 'reversal') {
        throw new DomainError('VALIDATION_ERROR', 'Cannot reverse a reversal event.');
      }
      if (reversalsByTarget.has(ev.targetId)) {
        throw new DomainError('ALREADY_REVERSED', `Entry ${ev.targetId} is already reversed.`);
      }
      reversalsByTarget.set(ev.targetId, ev);
    } else if (ev.eventRole === 'replacement') {
      if (!ev.targetId || !byId.has(ev.targetId)) {
        throw new DomainError('VALIDATION_ERROR', `Replacement target not found: ${ev.targetId}`);
      }
      if (replacementsByTarget.has(ev.targetId)) {
        throw new DomainError('VALIDATION_ERROR', `Duplicate replacement for ${ev.targetId}.`);
      }
      replacementsByTarget.set(ev.targetId, ev);
    } else if (ev.eventRole !== 'original') {
      throw new DomainError('VALIDATION_ERROR', `Unknown eventRole: ${ev.eventRole}`);
    }
  }

  const effective = [];
  let hasAnyHistory = false;

  for (const ev of events) {
    if (ev.eventRole !== 'original') continue;
    hasAnyHistory = true;
    const rootSlot = ev.originalSlot;
    const rootDay = ev.businessDay;

    let current = ev;
    const visited = new Set([current.entryId]);
    while (reversalsByTarget.has(current.entryId)) {
      const replacement = replacementsByTarget.get(current.entryId);
      if (!replacement) {
        current = null; // Pure void
        break;
      }
      if (visited.has(replacement.entryId)) {
        throw new DomainError('VALIDATION_ERROR', 'Circular replacement chain detected.');
      }
      visited.add(replacement.entryId);
      current = replacement;
    }

    if (current) {
      effective.push({
        entryId: current.entryId,
        rootId: ev.rootId || ev.entryId,
        customerId: current.customerId,
        kind: current.kind,
        amountPaise: parsePaise(current.amountPaise),
        businessDay: rootDay,
        originalSlot: rootSlot,
        note: current.note ?? null,
        mode: current.mode ?? null,
        createdUtc: current.createdUtc,
        opId: current.opId,
      });
    }
  }

  effective.sort((a, b) => {
    if (a.businessDay !== b.businessDay) {
      return a.businessDay < b.businessDay ? -1 : 1;
    }
    if (a.originalSlot !== b.originalSlot) {
      return a.originalSlot < b.originalSlot ? -1 : 1;
    }
    return a.entryId < b.entryId ? -1 : a.entryId > b.entryId ? 1 : 0;
  });

  return { effective, hasAnyHistory, reversalsByTarget, replacementsByTarget };
}

export function classifyBucket(balancePaise, hasAnyHistory, ageDays, thresholds = DEFAULT_THRESHOLDS) {
  if (balancePaise === 0n) {
    return hasAnyHistory ? 'settled' : 'new';
  }
  if (ageDays === null || ageDays === undefined) {
    return 'normal';
  }
  if (ageDays < thresholds.first) return 'normal';
  if (ageDays < thresholds.overdue) return 'reminder';
  if (ageDays < thresholds.critical) return 'overdue';
  return 'critical';
}

/**
 * Computes authoritative FIFO allocations, running balances, cycles, open lots, and aging
 * for a single customer's event list.
 */
export function replayCustomerLedger(events, asOfDay, thresholds = DEFAULT_THRESHOLDS) {
  const validThresholds = validateThresholds(thresholds);
  const { effective, hasAnyHistory } = resolveCustomerEffectiveEntries(events);

  let balance = 0n;
  const openLots = [];
  const allocations = [];
  const effectiveWithBalance = [];
  let cycleIndex = 0;
  let currentCycleId = null;

  for (const entry of effective) {
    if (entry.kind === 'opening' || entry.kind === 'credit') {
      if (balance === 0n) {
        cycleIndex += 1;
        currentCycleId = `cycle-${cycleIndex}`;
      }
      openLots.push({
        sourceEntryId: entry.entryId,
        rootId: entry.rootId,
        businessDay: entry.businessDay,
        originalSlot: entry.originalSlot,
        originalPaise: entry.amountPaise,
        remainingPaise: entry.amountPaise,
      });
      balance = addCheckedPaise(balance, entry.amountPaise);
    } else if (entry.kind === 'payment') {
      if (entry.amountPaise > balance) {
        const errCode = effectiveWithBalance.some((e) => e.entryId === entry.entryId)
          ? 'OVERPAYMENT'
          : 'OVERPAYMENT';
        throw new DomainError(errCode, `Payment ${entry.entryId} exceeds balance.`, {
          impactedPaymentId: entry.entryId,
          paymentDay: entry.businessDay,
          availablePaise: balance.toString(10),
          attemptedPaise: entry.amountPaise.toString(10),
        });
      }
      let remaining = entry.amountPaise;
      while (remaining > 0n) {
        const lot = openLots[0];
        const part = remaining < lot.remainingPaise ? remaining : lot.remainingPaise;
        allocations.push({
          paymentId: entry.entryId,
          sourceEntryId: lot.sourceEntryId,
          appliedPaise: part,
        });
        lot.remainingPaise -= part;
        remaining -= part;
        if (lot.remainingPaise === 0n) {
          openLots.shift();
        }
      }
      balance -= entry.amountPaise;
    } else {
      throw new DomainError('VALIDATION_ERROR', `Invalid effective entry kind: ${entry.kind}`);
    }

    if (balance < 0n) {
      throw new DomainError('HISTORICAL_NEGATIVE', 'Negative running balance encountered.', {
        impactedEntryId: entry.entryId,
      });
    }

    effectiveWithBalance.push({
      ...entry,
      runningAfterPaise: balance,
      cycleId: currentCycleId,
    });

    if (balance === 0n) {
      currentCycleId = null;
    }
  }

  let openLotsSum = 0n;
  for (const lot of openLots) {
    openLotsSum = addCheckedPaise(openLotsSum, lot.remainingPaise);
  }
  if (openLotsSum !== balance) {
    throw new DomainError('RESTORE_MISMATCH', 'FIFO open lots sum mismatch.');
  }

  const oldestUnpaidDay = openLots.length > 0 ? openLots[0].businessDay : null;
  const ageDays = oldestUnpaidDay && asOfDay ? daysBetween(oldestUnpaidDay, asOfDay) : null;
  const bucket = classifyBucket(balance, hasAnyHistory, ageDays, validThresholds);

  return {
    hasAnyHistory,
    balancePaise: balance,
    oldestUnpaidDay,
    ageDays,
    bucket,
    currentCycleId,
    openLots,
    allocations,
    effectiveEntries: effectiveWithBalance,
  };
}

/**
 * Computes period summary across all shop customers.
 */
export function computeShopPeriodSummary(allCustomerEventsMap, fromDay, throughDay) {
  let opening = 0n;
  let introducedOpening = 0n;
  let creditGiven = 0n;
  let moneyReceived = 0n;
  let creditsCount = 0;
  let paymentsCount = 0;

  for (const events of allCustomerEventsMap.values()) {
    const { effective } = resolveCustomerEffectiveEntries(events);
    for (const entry of effective) {
      if (entry.businessDay < fromDay) {
        if (entry.kind === 'opening' || entry.kind === 'credit') {
          opening = addCheckedPaise(opening, entry.amountPaise);
        } else if (entry.kind === 'payment') {
          opening = addCheckedPaise(opening, -entry.amountPaise);
        }
      } else if (entry.businessDay >= fromDay && entry.businessDay <= throughDay) {
        if (entry.kind === 'opening') {
          introducedOpening = addCheckedPaise(introducedOpening, entry.amountPaise);
        } else if (entry.kind === 'credit') {
          creditGiven = addCheckedPaise(creditGiven, entry.amountPaise);
          creditsCount += 1;
        } else if (entry.kind === 'payment') {
          moneyReceived = addCheckedPaise(moneyReceived, entry.amountPaise);
          paymentsCount += 1;
        }
      }
    }
  }

  const closing = opening + introducedOpening + creditGiven - moneyReceived;
  return {
    from: fromDay,
    through: throughDay,
    openingPaise: opening,
    introducedOpeningPaise: introducedOpening,
    creditsPaise: creditGiven,
    paymentsPaise: moneyReceived,
    closingPaise: closing,
    creditsCount,
    paymentsCount,
  };
}

const BUCKET_RANK = {
  critical: 3,
  overdue: 2,
  reminder: 1,
  normal: 0,
  settled: -1,
  new: -2,
};

/**
 * Computes live shop summary & recovery digest across all customers as of `asOfDay`.
 */
export function computeShopLiveSnapshot({
  customers,
  eventsByCustomer,
  reminderRulesByCustomer = new Map(),
  asOfDay,
  thresholds = DEFAULT_THRESHOLDS,
}) {
  const validThresholds = validateThresholds(thresholds);
  let outstandingPaise = 0n;
  let pendingCustomers = 0;
  let settledCustomers = 0;
  let overdueAndCriticalCount = 0;
  let overdueCustomerBalancesPaise = 0n;
  let overduePrincipalAtOverdueThresholdPaise = 0n;
  let eligibleCustomerBalancesPaise = 0n;

  const customerSummaries = [];
  const eligible = [];

  for (const c of customers) {
    const events = eventsByCustomer.get(c.customerId) || [];
    const replay = replayCustomerLedger(events, asOfDay, validThresholds);
    outstandingPaise = addCheckedPaise(outstandingPaise, replay.balancePaise);

    if (replay.balancePaise > 0n) {
      pendingCustomers += 1;
    } else if (replay.hasAnyHistory) {
      settledCustomers += 1;
    }

    if (replay.bucket === 'overdue' || replay.bucket === 'critical') {
      overdueAndCriticalCount += 1;
      overdueCustomerBalancesPaise = addCheckedPaise(overdueCustomerBalancesPaise, replay.balancePaise);
    }

    for (const lot of replay.openLots) {
      if (daysBetween(lot.businessDay, asOfDay) >= validThresholds.overdue) {
        overduePrincipalAtOverdueThresholdPaise = addCheckedPaise(
          overduePrincipalAtOverdueThresholdPaise,
          lot.remainingPaise
        );
      }
    }

    const rule = reminderRulesByCustomer.get(c.customerId) || {};
    const muted = Boolean(rule.muted);
    const snoozeUntilDay = rule.snoozeUntilDay || null;
    const isDueToday =
      replay.balancePaise > 0n &&
      replay.ageDays !== null &&
      replay.ageDays >= validThresholds.first &&
      !muted &&
      (!snoozeUntilDay || snoozeUntilDay <= asOfDay);

    if (isDueToday) {
      eligibleCustomerBalancesPaise = addCheckedPaise(eligibleCustomerBalancesPaise, replay.balancePaise);
      eligible.push({
        customerId: c.customerId,
        name: c.name,
        bucket: replay.bucket,
        oldestUnpaidDay: replay.oldestUnpaidDay,
        ageDays: replay.ageDays,
        balancePaise: replay.balancePaise,
        openLots: replay.openLots,
      });
    }

    customerSummaries.push({
      customerId: c.customerId,
      ...replay,
      muted,
      snoozeUntilDay,
      isDueToday,
    });
  }

  eligible.sort((a, b) => {
    const rankDiff = (BUCKET_RANK[b.bucket] ?? 0) - (BUCKET_RANK[a.bucket] ?? 0);
    if (rankDiff !== 0) return rankDiff;
    if (a.oldestUnpaidDay !== b.oldestUnpaidDay) {
      return a.oldestUnpaidDay < b.oldestUnpaidDay ? -1 : 1;
    }
    if (a.balancePaise !== b.balancePaise) {
      return b.balancePaise > a.balancePaise ? 1 : -1;
    }
    return a.customerId < b.customerId ? -1 : a.customerId > b.customerId ? 1 : 0;
  });

  return {
    asOfDay,
    outstandingPaise,
    pendingCustomers,
    settledCustomers,
    eligibleIdsInOrder: eligible.map((e) => e.customerId),
    eligibleCustomers: eligible,
    eligibleCustomerBalancesPaise,
    overdueAndCriticalCount,
    overdueCustomerBalancesPaise,
    overduePrincipalAtOverdueThresholdPaise,
    customerSummaries,
  };
}
