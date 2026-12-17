import '../core/dates.dart';
import '../core/errors.dart';
import '../core/money.dart';
import 'models.dart';

ThresholdsConfig validateThresholds(ThresholdsConfig t) {
  if (t.first < 1 || !(t.first < t.overdue) || !(t.overdue < t.critical) || t.critical > 3650) {
    throw const DomainException(
      'VALIDATION_ERROR',
      'Thresholds must satisfy 1 <= first < overdue < critical <= 3650.',
    );
  }
  return t;
}

AgingBucket classifyBucket(
  int balancePaise,
  bool hasAnyHistory,
  int? ageDays,
  ThresholdsConfig thresholds,
) {
  if (balancePaise == 0) {
    return hasAnyHistory ? AgingBucket.settled : AgingBucket.newCustomer;
  }
  if (ageDays == null) return AgingBucket.normal;
  if (ageDays < thresholds.first) return AgingBucket.normal;
  if (ageDays < thresholds.overdue) return AgingBucket.reminder;
  if (ageDays < thresholds.critical) return AgingBucket.overdue;
  return AgingBucket.critical;
}

class ResolvedEntriesResult {
  const ResolvedEntriesResult({
    required this.effective,
    required this.hasAnyHistory,
    required this.reversalsByTarget,
    required this.replacementsByTarget,
  });

  final List<EffectiveEntryModel> effective;
  final bool hasAnyHistory;
  final Map<String, LedgerEventModel> reversalsByTarget;
  final Map<String, LedgerEventModel> replacementsByTarget;
}

ResolvedEntriesResult resolveCustomerEffectiveEntries(List<LedgerEventModel> events) {
  final byId = <String, LedgerEventModel>{};
  final reversalsByTarget = <String, LedgerEventModel>{};
  final replacementsByTarget = <String, LedgerEventModel>{};

  for (final ev in events) {
    if (byId.containsKey(ev.entryId)) {
      throw DomainException('VALIDATION_ERROR', 'Duplicate entryId: ${ev.entryId}');
    }
    byId[ev.entryId] = ev;
  }

  for (final ev in events) {
    if (ev.eventRole == EventRole.reversal) {
      final targetId = ev.targetId;
      if (targetId == null || !byId.containsKey(targetId)) {
        throw DomainException('VALIDATION_ERROR', 'Reversal target not found: $targetId');
      }
      final target = byId[targetId]!;
      if (target.eventRole == EventRole.reversal) {
        throw const DomainException('VALIDATION_ERROR', 'Cannot reverse a reversal event.');
      }
      if (reversalsByTarget.containsKey(targetId)) {
        throw DomainException('ALREADY_REVERSED', 'Entry $targetId is already reversed.');
      }
      reversalsByTarget[targetId] = ev;
    } else if (ev.eventRole == EventRole.replacement) {
      final targetId = ev.targetId;
      if (targetId == null || !byId.containsKey(targetId)) {
        throw DomainException('VALIDATION_ERROR', 'Replacement target not found: $targetId');
      }
      if (replacementsByTarget.containsKey(targetId)) {
        throw DomainException('VALIDATION_ERROR', 'Duplicate replacement for $targetId.');
      }
      replacementsByTarget[targetId] = ev;
    }
  }

  final effective = <EffectiveEntryModel>[];
  var hasAnyHistory = false;

  for (final ev in events) {
    if (ev.eventRole != EventRole.original) continue;
    hasAnyHistory = true;
    final rootSlot = ev.originalSlot;
    final rootDay = ev.businessDay;

    LedgerEventModel? current = ev;
    final visited = <String>{current.entryId};
    while (current != null && reversalsByTarget.containsKey(current.entryId)) {
      final rep = replacementsByTarget[current.entryId];
      if (rep == null) {
        current = null; // Pure void
        break;
      }
      if (visited.contains(rep.entryId)) {
        throw const DomainException('VALIDATION_ERROR', 'Circular replacement chain detected.');
      }
      visited.add(rep.entryId);
      current = rep;
    }

    if (current != null) {
      effective.add(
        EffectiveEntryModel(
          entryId: current.entryId,
          rootId: ev.rootId,
          customerId: current.customerId,
          kind: current.kind,
          amountPaise: current.amountPaise,
          businessDay: rootDay,
          originalSlot: rootSlot,
          note: current.note,
          mode: current.mode,
          createdUtc: current.createdUtc,
          opId: current.opId,
          runningAfterPaise: 0,
          syncState: current.syncState,
        ),
      );
    }
  }

  effective.sort((a, b) {
    final dayCmp = a.businessDay.compareTo(b.businessDay);
    if (dayCmp != 0) return dayCmp;
    final slotCmp = a.originalSlot.compareTo(b.originalSlot);
    if (slotCmp != 0) return slotCmp;
    return a.entryId.compareTo(b.entryId);
  });

  return ResolvedEntriesResult(
    effective: effective,
    hasAnyHistory: hasAnyHistory,
    reversalsByTarget: reversalsByTarget,
    replacementsByTarget: replacementsByTarget,
  );
}

CustomerReplayResult replayCustomerLedger(
  List<LedgerEventModel> events,
  String? asOfDay, {
  ThresholdsConfig thresholds = ThresholdsConfig.defaults,
}) {
  final validThresholds = validateThresholds(thresholds);
  final resolved = resolveCustomerEffectiveEntries(events);

  var balance = 0;
  final openLots = <_MutableLot>[];
  final allocations = <AllocationModel>[];
  final effectiveWithBalance = <EffectiveEntryModel>[];
  var cycleIndex = 0;
  String? currentCycleId;

  for (final entry in resolved.effective) {
    if (entry.kind == LedgerKind.opening || entry.kind == LedgerKind.credit) {
      if (balance == 0) {
        cycleIndex += 1;
        currentCycleId = 'cycle-$cycleIndex';
      }
      openLots.add(
        _MutableLot(
          sourceEntryId: entry.entryId,
          rootId: entry.rootId,
          businessDay: entry.businessDay,
          originalSlot: entry.originalSlot,
          originalPaise: entry.amountPaise,
          remainingPaise: entry.amountPaise,
        ),
      );
      balance = addCheckedPaise(balance, entry.amountPaise);
    } else if (entry.kind == LedgerKind.payment) {
      if (entry.amountPaise > balance) {
        throw DomainException(
          'OVERPAYMENT',
          'Payment ${entry.entryId} exceeds balance.',
          details: {
            'impactedPaymentId': entry.entryId,
            'paymentDay': entry.businessDay,
            'availablePaise': balance.toString(),
            'attemptedPaise': entry.amountPaise.toString(),
          },
        );
      }
      var remaining = entry.amountPaise;
      while (remaining > 0) {
        final lot = openLots.first;
        final part = remaining < lot.remainingPaise ? remaining : lot.remainingPaise;
        allocations.add(
          AllocationModel(
            paymentId: entry.entryId,
            sourceEntryId: lot.sourceEntryId,
            appliedPaise: part,
          ),
        );
        lot.remainingPaise -= part;
        remaining -= part;
        if (lot.remainingPaise == 0) {
          openLots.removeAt(0);
        }
      }
      balance -= entry.amountPaise;
    }

    if (balance < 0) {
      throw DomainException(
        'HISTORICAL_NEGATIVE',
        'Negative running balance encountered.',
        details: {'impactedEntryId': entry.entryId},
      );
    }

    effectiveWithBalance.add(
      EffectiveEntryModel(
        entryId: entry.entryId,
        rootId: entry.rootId,
        customerId: entry.customerId,
        kind: entry.kind,
        amountPaise: entry.amountPaise,
        businessDay: entry.businessDay,
        originalSlot: entry.originalSlot,
        note: entry.note,
        mode: entry.mode,
        createdUtc: entry.createdUtc,
        opId: entry.opId,
        runningAfterPaise: balance,
        cycleId: currentCycleId,
        syncState: entry.syncState,
      ),
    );

    if (balance == 0) {
      currentCycleId = null;
    }
  }

  var openLotsSum = 0;
  final immutableLots = <OpenLotModel>[];
  for (final lot in openLots) {
    openLotsSum = addCheckedPaise(openLotsSum, lot.remainingPaise);
    immutableLots.add(
      OpenLotModel(
        sourceEntryId: lot.sourceEntryId,
        rootId: lot.rootId,
        businessDay: lot.businessDay,
        originalSlot: lot.originalSlot,
        originalPaise: lot.originalPaise,
        remainingPaise: lot.remainingPaise,
      ),
    );
  }
  if (openLotsSum != balance) {
    throw const DomainException('RESTORE_MISMATCH', 'FIFO open lots sum mismatch.');
  }

  final oldestUnpaidDay = immutableLots.isNotEmpty ? immutableLots.first.businessDay : null;
  final ageDays =
      (oldestUnpaidDay != null && asOfDay != null) ? daysBetween(oldestUnpaidDay, asOfDay) : null;
  final bucket = classifyBucket(balance, resolved.hasAnyHistory, ageDays, validThresholds);

  return CustomerReplayResult(
    hasAnyHistory: resolved.hasAnyHistory,
    balancePaise: balance,
    oldestUnpaidDay: oldestUnpaidDay,
    ageDays: ageDays,
    bucket: bucket,
    currentCycleId: currentCycleId,
    openLots: immutableLots,
    allocations: allocations,
    effectiveEntries: effectiveWithBalance,
  );
}

PeriodSummaryModel computeShopPeriodSummary(
  Map<String, List<LedgerEventModel>> eventsByCustomer,
  String fromDay,
  String throughDay,
) {
  var opening = 0;
  var introducedOpening = 0;
  var creditGiven = 0;
  var moneyReceived = 0;
  var creditsCount = 0;
  var paymentsCount = 0;

  for (final events in eventsByCustomer.values) {
    final resolved = resolveCustomerEffectiveEntries(events);
    for (final entry in resolved.effective) {
      if (entry.businessDay.compareTo(fromDay) < 0) {
        if (entry.kind == LedgerKind.opening || entry.kind == LedgerKind.credit) {
          opening = addCheckedPaise(opening, entry.amountPaise);
        } else if (entry.kind == LedgerKind.payment) {
          opening = addCheckedPaise(opening, -entry.amountPaise);
        }
      } else if (entry.businessDay.compareTo(fromDay) >= 0 &&
          entry.businessDay.compareTo(throughDay) <= 0) {
        if (entry.kind == LedgerKind.opening) {
          introducedOpening = addCheckedPaise(introducedOpening, entry.amountPaise);
        } else if (entry.kind == LedgerKind.credit) {
          creditGiven = addCheckedPaise(creditGiven, entry.amountPaise);
          creditsCount += 1;
        } else if (entry.kind == LedgerKind.payment) {
          moneyReceived = addCheckedPaise(moneyReceived, entry.amountPaise);
          paymentsCount += 1;
        }
      }
    }
  }

  final closing = opening + introducedOpening + creditGiven - moneyReceived;
  return PeriodSummaryModel(
    fromDay: fromDay,
    throughDay: throughDay,
    openingPaise: opening,
    introducedOpeningPaise: introducedOpening,
    creditsPaise: creditGiven,
    paymentsPaise: moneyReceived,
    closingPaise: closing,
    creditsCount: creditsCount,
    paymentsCount: paymentsCount,
  );
}

int _bucketRank(AgingBucket b) {
  switch (b) {
    case AgingBucket.critical:
      return 3;
    case AgingBucket.overdue:
      return 2;
    case AgingBucket.reminder:
      return 1;
    case AgingBucket.normal:
      return 0;
    case AgingBucket.settled:
      return -1;
    case AgingBucket.newCustomer:
      return -2;
  }
}

LiveSnapshotModel computeShopLiveSnapshot({
  required List<CustomerModel> customers,
  required Map<String, List<LedgerEventModel>> eventsByCustomer,
  Map<String, ({bool muted, String? snoozeUntilDay})> reminderRulesByCustomer = const {},
  required String asOfDay,
  ThresholdsConfig thresholds = ThresholdsConfig.defaults,
}) {
  final validThresholds = validateThresholds(thresholds);
  var outstandingPaise = 0;
  var pendingCustomers = 0;
  var settledCustomers = 0;
  var overdueAndCriticalCount = 0;
  var overdueCustomerBalancesPaise = 0;
  var overduePrincipalAtThreshold = 0;
  var eligibleCustomerBalancesPaise = 0;

  final customerSummaries = <CustomerSummaryView>[];
  final eligible = <CustomerSummaryView>[];

  for (final c in customers) {
    final events = eventsByCustomer[c.customerId] ?? const <LedgerEventModel>[];
    final replay = replayCustomerLedger(events, asOfDay, thresholds: validThresholds);
    outstandingPaise = addCheckedPaise(outstandingPaise, replay.balancePaise);

    if (replay.balancePaise > 0) {
      pendingCustomers += 1;
    } else if (replay.hasAnyHistory) {
      settledCustomers += 1;
    }

    if (replay.bucket == AgingBucket.overdue || replay.bucket == AgingBucket.critical) {
      overdueAndCriticalCount += 1;
      overdueCustomerBalancesPaise = addCheckedPaise(overdueCustomerBalancesPaise, replay.balancePaise);
    }

    for (final lot in replay.openLots) {
      if (daysBetween(lot.businessDay, asOfDay) >= validThresholds.overdue) {
        overduePrincipalAtThreshold = addCheckedPaise(overduePrincipalAtThreshold, lot.remainingPaise);
      }
    }

    final rule = reminderRulesByCustomer[c.customerId];
    final muted = rule?.muted ?? false;
    final snoozeUntilDay = rule?.snoozeUntilDay;
    final isDueToday = replay.balancePaise > 0 &&
        replay.ageDays != null &&
        replay.ageDays! >= validThresholds.first &&
        !muted &&
        (snoozeUntilDay == null || snoozeUntilDay.compareTo(asOfDay) <= 0);

    final summary = CustomerSummaryView(
      customer: c,
      balancePaise: replay.balancePaise,
      oldestUnpaidDay: replay.oldestUnpaidDay,
      ageDays: replay.ageDays,
      bucket: replay.bucket,
      hasAnyHistory: replay.hasAnyHistory,
      openLots: replay.openLots,
      muted: muted,
      snoozeUntilDay: snoozeUntilDay,
      isDueToday: isDueToday,
    );
    customerSummaries.add(summary);

    if (isDueToday) {
      eligibleCustomerBalancesPaise = addCheckedPaise(eligibleCustomerBalancesPaise, replay.balancePaise);
      eligible.add(summary);
    }
  }

  eligible.sort((a, b) {
    final rankDiff = _bucketRank(b.bucket) - _bucketRank(a.bucket);
    if (rankDiff != 0) return rankDiff;
    final dayCmp = (a.oldestUnpaidDay ?? '').compareTo(b.oldestUnpaidDay ?? '');
    if (dayCmp != 0) return dayCmp;
    final balDiff = b.balancePaise.compareTo(a.balancePaise);
    if (balDiff != 0) return balDiff;
    return a.customer.customerId.compareTo(b.customer.customerId);
  });

  return LiveSnapshotModel(
    asOfDay: asOfDay,
    outstandingPaise: outstandingPaise,
    pendingCustomers: pendingCustomers,
    settledCustomers: settledCustomers,
    eligibleIdsInOrder: eligible.map((e) => e.customer.customerId).toList(growable: false),
    eligibleCustomers: eligible,
    eligibleCustomerBalancesPaise: eligibleCustomerBalancesPaise,
    overdueAndCriticalCount: overdueAndCriticalCount,
    overdueCustomerBalancesPaise: overdueCustomerBalancesPaise,
    overduePrincipalAtOverdueThresholdPaise: overduePrincipalAtThreshold,
    customerSummaries: customerSummaries,
  );
}

class _MutableLot {
  _MutableLot({
    required this.sourceEntryId,
    required this.rootId,
    required this.businessDay,
    required this.originalSlot,
    required this.originalPaise,
    required this.remainingPaise,
  });

  final String sourceEntryId;
  final String rootId;
  final String businessDay;
  final String originalSlot;
  final int originalPaise;
  int remainingPaise;
}
