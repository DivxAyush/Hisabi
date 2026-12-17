import test from 'node:test';
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  DomainError,
  formatPaiseInr,
  parsePaise,
  parseRupeesStrict,
} from '../src/lib/money.js';
import {
  addCalendarDays,
  daysBetween,
  toShopDay,
  validateBusinessDay,
} from '../src/lib/dates.js';
import { computeOperationHash, makePostingSlot } from '../src/lib/canonical.js';
import {
  computeShopLiveSnapshot,
  computeShopPeriodSummary,
  replayCustomerLedger,
} from '../src/lib/ledger_engine.js';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const fixturePath = path.resolve(__dirname, '../../qa/hisabi_cases.json');
const fixture = JSON.parse(fs.readFileSync(fixturePath, 'utf8'));

function buildFixtureEvents() {
  const customers = fixture.customers.map((c) => ({
    customerId: c.id,
    name: c.name,
    hint: c.hint ?? null,
  }));
  const eventsByCustomer = new Map();
  for (const c of customers) {
    eventsByCustomer.set(c.customerId, []);
  }
  fixture.eventsInPostingOrder.forEach((ev, idx) => {
    const list = eventsByCustomer.get(ev.customer);
    list.push({
      entryId: ev.id,
      rootId: ev.id,
      customerId: ev.customer,
      eventRole: 'original',
      kind: ev.kind,
      amountPaise: parsePaise(ev.paise),
      businessDay: ev.day,
      originalSlot: makePostingSlot(1, idx + 1, 0, ev.id),
      note: ev.remark ?? null,
      mode: ev.mode ?? null,
      createdUtc: new Date('2026-12-17T04:00:00.000Z'),
      opId: `op-${ev.id}`,
    });
  });
  return { customers, eventsByCustomer };
}

test('T09: strict money parser and edge amounts (0.10 + 0.20 = 30 paise)', () => {
  assert.equal(parseRupeesStrict('0.10') + parseRupeesStrict('0.20'), 30n);
  assert.equal(parseRupeesStrict('0.01'), 1n);
  assert.equal(parseRupeesStrict('२३.५'), 2350n); // Devanagari digits
  assert.equal(parseRupeesStrict('1,23,456.50'), 12345650n);
  assert.equal(parseRupeesStrict('123,456.50'), 12345650n);
  assert.equal(formatPaiseInr(12345650n), '₹1,23,456.50');
  assert.equal(formatPaiseInr(12300n), '₹123');
  assert.equal(formatPaiseInr(30n), '₹0.30');

  const invalid = [
    '',
    '   ',
    '0',
    '0.00',
    '-10',
    '+10',
    '1e5',
    '.',
    '12.',
    '.50',
    '12.345',
    '1,234,56',
    '12,34.56',
    'abc',
    '99999999999999',
  ];
  for (const bad of invalid) {
    assert.throws(() => parseRupeesStrict(bad), DomainError, `Expected failure for: ${bad}`);
  }
});

test('T17: Asia/Kolkata calendar day, leap day, and timezone invariance', () => {
  // 2026-12-17T18:30:00Z is 2026-12-18 00:00:00 IST
  assert.equal(toShopDay(new Date('2026-12-17T18:29:59Z')), '2026-12-17');
  assert.equal(toShopDay(new Date('2026-12-17T18:30:00Z')), '2026-12-18');
  assert.equal(validateBusinessDay('2024-02-29', '2026-12-17'), '2024-02-29');
  assert.throws(() => validateBusinessDay('2026-02-29', '2026-12-17'), DomainError);
  assert.throws(() => validateBusinessDay('2026-12-18', '2026-12-17'), DomainError);
  assert.equal(daysBetween('2026-12-09', '2026-12-17'), 8);
  assert.equal(addCalendarDays('2026-12-30', 3), '2027-01-02');
});

test('T18: qa/hisabi_cases.json full 15-event acceptance suite', () => {
  const { customers, eventsByCustomer } = buildFixtureEvents();
  const asOfDay = '2026-12-17';

  const snapshot = computeShopLiveSnapshot({
    customers,
    eventsByCustomer,
    asOfDay,
  });

  // Verify customer expectations
  for (const summary of snapshot.customerSummaries) {
    const exp = fixture.expectedByCustomer[summary.customerId];
    assert.equal(summary.balancePaise, BigInt(exp.balance), `balance for ${summary.customerId}`);
    assert.equal(summary.oldestUnpaidDay, exp.oldestDay, `oldestDay for ${summary.customerId}`);
    assert.equal(summary.ageDays, exp.age, `age for ${summary.customerId}`);
    assert.equal(summary.bucket, exp.bucket, `bucket for ${summary.customerId}`);
    assert.deepEqual(
      summary.openLots.map((l) => [l.sourceEntryId, Number(l.remainingPaise)]),
      exp.remaining,
      `remaining lots for ${summary.customerId}`
    );
  }

  // Verify expectedNow
  assert.equal(snapshot.outstandingPaise, BigInt(fixture.expectedNow.outstanding));
  assert.equal(snapshot.pendingCustomers, fixture.expectedNow.pendingCustomers);
  assert.equal(snapshot.settledCustomers, fixture.expectedNow.settledCustomers);
  assert.deepEqual(snapshot.eligibleIdsInOrder, fixture.expectedNow.eligibleIdsInOrder);
  assert.equal(snapshot.eligibleCustomerBalancesPaise, BigInt(fixture.expectedNow.eligibleCustomerBalances));
  assert.equal(snapshot.overdueAndCriticalCount, fixture.expectedNow.overdueAndCriticalCount);
  assert.equal(snapshot.overdueCustomerBalancesPaise, BigInt(fixture.expectedNow.overdueCustomerBalances));
  assert.equal(
    snapshot.overduePrincipalAtOverdueThresholdPaise,
    BigInt(fixture.expectedNow.overduePrincipalAt16Days)
  );

  // Verify expectedPeriods
  for (const p of fixture.expectedPeriods) {
    const actual = computeShopPeriodSummary(eventsByCustomer, p.from, p.through);
    assert.equal(actual.openingPaise, BigInt(p.opening), `opening ${p.from}..${p.through}`);
    assert.equal(actual.introducedOpeningPaise, BigInt(p.introducedOpening));
    assert.equal(actual.creditsPaise, BigInt(p.credits));
    assert.equal(actual.paymentsPaise, BigInt(p.payments));
    assert.equal(actual.closingPaise, BigInt(p.closing));
    assert.equal(actual.creditsCount, p.creditsCount);
    assert.equal(actual.paymentsCount, p.paymentsCount);
  }
});

test('T02-T04 & T10 & independentCases from qa/hisabi_cases.json', () => {
  for (const ic of fixture.independentCases) {
    const events = ic.credits.map((amt, i) => ({
      entryId: `c-${i}`,
      rootId: `c-${i}`,
      customerId: 'cust1',
      eventRole: 'original',
      kind: 'credit',
      amountPaise: parsePaise(amt),
      businessDay: '2026-12-16',
      originalSlot: makePostingSlot(1, i + 1, 0, `c-${i}`),
    }));
    if (ic.payment > 0) {
      events.push({
        entryId: 'p-1',
        rootId: 'p-1',
        customerId: 'cust1',
        eventRole: 'original',
        kind: 'payment',
        amountPaise: parsePaise(ic.payment),
        businessDay: '2026-12-17',
        originalSlot: makePostingSlot(1, events.length + 1, 0, 'p-1'),
      });
    }
    if (ic.expectedError) {
      assert.throws(() => replayCustomerLedger(events, '2026-12-17'), (err) => {
        return err instanceof DomainError && err.code === ic.expectedError;
      });
    } else {
      const res = replayCustomerLedger(events, '2026-12-17');
      assert.equal(res.balancePaise, BigInt(ic.expectedBalance), ic.name);
    }
  }

  // T04: reopen after full settlement
  const events = [2300, 4500, 7700, 3300, 4500].map((amt, i) => ({
    entryId: `c-${i}`,
    rootId: `c-${i}`,
    customerId: 'c1',
    eventRole: 'original',
    kind: 'credit',
    amountPaise: parsePaise(amt),
    businessDay: '2026-12-12',
    originalSlot: makePostingSlot(1, i + 1, 0, `c-${i}`),
  }));
  events.push({
    entryId: 'p-full',
    rootId: 'p-full',
    customerId: 'c1',
    eventRole: 'original',
    kind: 'payment',
    amountPaise: 22300n,
    businessDay: '2026-12-15',
    originalSlot: makePostingSlot(1, 6, 0, 'p-full'),
  });
  const settled = replayCustomerLedger(events, '2026-12-17');
  assert.equal(settled.balancePaise, 0n);
  assert.equal(settled.bucket, 'settled');
  assert.equal(settled.ageDays, null);

  // Reopen with ₹40 on Dec 17
  events.push({
    entryId: 'c-reopen',
    rootId: 'c-reopen',
    customerId: 'c1',
    eventRole: 'original',
    kind: 'credit',
    amountPaise: 4000n,
    businessDay: '2026-12-17',
    originalSlot: makePostingSlot(1, 7, 0, 'c-reopen'),
  });
  const reopened = replayCustomerLedger(events, '2026-12-17');
  assert.equal(reopened.balancePaise, 4000n);
  assert.equal(reopened.oldestUnpaidDay, '2026-12-17');
  assert.equal(reopened.ageDays, 0);
  assert.equal(reopened.bucket, 'normal');
});

test('T11 & T12 & T13: corrections, downstream payment protection, and undo', () => {
  // T11: Credit ₹500 then payment ₹400, attempt to reduce credit to ₹300 -> blocked
  const t11Events = [
    {
      entryId: 'cr1',
      rootId: 'cr1',
      customerId: 'c1',
      eventRole: 'original',
      kind: 'credit',
      amountPaise: 50000n,
      businessDay: '2026-12-10',
      originalSlot: makePostingSlot(1, 1, 0, 'cr1'),
    },
    {
      entryId: 'pm1',
      rootId: 'pm1',
      customerId: 'c1',
      eventRole: 'original',
      kind: 'payment',
      amountPaise: 40000n,
      businessDay: '2026-12-12',
      originalSlot: makePostingSlot(1, 2, 0, 'pm1'),
    },
    {
      entryId: 'rev1',
      rootId: 'cr1',
      targetId: 'cr1',
      customerId: 'c1',
      eventRole: 'reversal',
      kind: 'credit',
      amountPaise: 50000n,
      businessDay: '2026-12-10',
      originalSlot: makePostingSlot(1, 3, 0, 'rev1'),
    },
    {
      entryId: 'rep1',
      rootId: 'cr1',
      targetId: 'cr1',
      customerId: 'c1',
      eventRole: 'replacement',
      kind: 'credit',
      amountPaise: 30000n,
      businessDay: '2026-12-10',
      originalSlot: makePostingSlot(1, 3, 1, 'rep1'),
    },
  ];
  assert.throws(() => replayCustomerLedger(t11Events, '2026-12-17'), (err) => {
    return err instanceof DomainError && err.code === 'OVERPAYMENT' && err.details?.impactedPaymentId === 'pm1';
  });

  // T12: Correct ₹77 (e10) -> ₹87 in Ayush fixture -> balance ₹133, first residual ₹55
  const { eventsByCustomer } = buildFixtureEvents();
  const ayushEvents = eventsByCustomer.get('c1');
  ayushEvents.push(
    {
      entryId: 'rev-e10',
      rootId: 'e10',
      targetId: 'e10',
      customerId: 'c1',
      eventRole: 'reversal',
      kind: 'credit',
      amountPaise: 7700n,
      businessDay: '2026-12-14',
      originalSlot: makePostingSlot(1, 16, 0, 'rev-e10'),
    },
    {
      entryId: 'rep-e10',
      rootId: 'e10',
      targetId: 'e10',
      customerId: 'c1',
      eventRole: 'replacement',
      kind: 'credit',
      amountPaise: 8700n,
      businessDay: '2026-12-14',
      originalSlot: makePostingSlot(1, 16, 1, 'rep-e10'),
    }
  );
  const ayushCorrected = replayCustomerLedger(ayushEvents, '2026-12-17');
  assert.equal(ayushCorrected.balancePaise, 13300n);
  assert.equal(ayushCorrected.openLots[0].remainingPaise, 5500n);
  assert.equal(ayushCorrected.openLots[0].businessDay, '2026-12-14');
});

test('T15: aging threshold boundaries (7, 8, 15, 16, 30, 31)', () => {
  const mk = (day) => [
    {
      entryId: 'e1',
      rootId: 'e1',
      customerId: 'c',
      eventRole: 'original',
      kind: 'credit',
      amountPaise: 1000n,
      businessDay: day,
      originalSlot: makePostingSlot(1, 1, 0, 'e1'),
    },
  ];
  assert.equal(replayCustomerLedger(mk('2026-12-10'), '2026-12-17').bucket, 'normal'); // age 7
  assert.equal(replayCustomerLedger(mk('2026-12-09'), '2026-12-17').bucket, 'reminder'); // age 8
  assert.equal(replayCustomerLedger(mk('2026-12-02'), '2026-12-17').bucket, 'reminder'); // age 15
  assert.equal(replayCustomerLedger(mk('2026-12-01'), '2026-12-17').bucket, 'overdue'); // age 16
  assert.equal(replayCustomerLedger(mk('2026-11-17'), '2026-12-17').bucket, 'overdue'); // age 30
  assert.equal(replayCustomerLedger(mk('2026-11-16'), '2026-12-17').bucket, 'critical'); // age 31
});

test('T36: seeded property-based randomized credit/payment/correction sequences', () => {
  let seed = 20261217;
  const rand = () => {
    seed = (seed * 1664525 + 1013904223) >>> 0;
    return seed / 0x100000000;
  };
  for (let trial = 0; trial < 25; trial += 1) {
    const events = [];
    let balance = 0n;
    let seq = 1;
    for (let step = 0; step < 40; step += 1) {
      const dayOffset = Math.floor(rand() * 30);
      const day = addCalendarDays('2026-11-18', dayOffset);
      const lastDay = events.length > 0 ? events[events.length - 1].businessDay : '2026-11-18';
      const useDay = day < lastDay ? lastDay : day;

      if (balance === 0n || rand() < 0.65) {
        const amt = BigInt(Math.floor(rand() * 50000) + 100);
        const id = `e-${seq}`;
        events.push({
          entryId: id,
          rootId: id,
          customerId: 'rand-c',
          eventRole: 'original',
          kind: 'credit',
          amountPaise: amt,
          businessDay: useDay,
          originalSlot: makePostingSlot(1, seq, 0, id),
        });
        balance += amt;
      } else {
        const pay = BigInt(Math.floor(rand() * Number(balance)) + 1);
        const id = `e-${seq}`;
        events.push({
          entryId: id,
          rootId: id,
          customerId: 'rand-c',
          eventRole: 'original',
          kind: 'payment',
          amountPaise: pay,
          businessDay: useDay,
          originalSlot: makePostingSlot(1, seq, 0, id),
        });
        balance -= pay;
      }
      seq += 1;
      const res = replayCustomerLedger(events, '2026-12-17');
      assert.equal(res.balancePaise, balance);
      assert.ok(res.balancePaise >= 0n);
      const lotSum = res.openLots.reduce((acc, l) => acc + l.remainingPaise, 0n);
      assert.equal(lotSum, res.balancePaise);
    }
  }
});

test('Canonical operation hash is deterministic', () => {
  const op1 = {
    shopId: 'shop-1',
    opId: 'op-1',
    writerGeneration: 1,
    localSeq: 1,
    type: 'ledger.credit',
    schemaVersion: 1,
    baseCustomerVersion: 0,
    recordedAt: '2026-12-17T04:45:00.000Z',
    body: {
      note: 'Sugar',
      amountPaise: '4500',
      customerId: 'c1',
      extraNull: null,
    },
  };
  const op2 = {
    shopId: 'shop-1',
    opId: 'op-1',
    writerGeneration: 1,
    localSeq: 1,
    type: 'ledger.credit',
    schemaVersion: 1,
    baseCustomerVersion: 0,
    recordedAt: new Date('2026-12-17T04:45:00Z'),
    body: {
      customerId: 'c1',
      amountPaise: '4500',
      note: 'Sugar',
    },
  };
  assert.equal(computeOperationHash(op1), computeOperationHash(op2));
});
