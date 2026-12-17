import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/canonical.dart';
import 'package:hisabi/core/dates.dart';
import 'package:hisabi/core/errors.dart';
import 'package:hisabi/core/money.dart';
import 'package:hisabi/domain/ledger_engine.dart';
import 'package:hisabi/domain/models.dart';

Map<String, dynamic> _loadFixture() {
  final file = File('assets/qa/hisabi_cases.json');
  return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
}

void main() {
  test('T09: strict money parser and edge amounts (0.10 + 0.20 = 30 paise)', () {
    expect(parseRupeesStrict('0.10') + parseRupeesStrict('0.20'), 30);
    expect(parseRupeesStrict('0.01'), 1);
    expect(parseRupeesStrict('२३.५'), 2350);
    expect(parseRupeesStrict('1,23,456.50'), 12345650);
    expect(parseRupeesStrict('123,456.50'), 12345650);
    expect(formatPaiseInr(12345650), '₹1,23,456.50');
    expect(formatPaiseInr(12300), '₹123');
    expect(formatPaiseInr(30), '₹0.30');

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
    for (final bad in invalid) {
      expect(() => parseRupeesStrict(bad), throwsA(isA<DomainException>()), reason: bad);
    }
  });

  test('T17: Asia/Kolkata calendar day, leap day, and timezone invariance', () {
    expect(toShopDay(DateTime.parse('2026-12-17T18:29:59Z')), '2026-12-17');
    expect(toShopDay(DateTime.parse('2026-12-17T18:30:00Z')), '2026-12-18');
    expect(validateBusinessDay('2024-02-29', maxShopDayStr: '2026-12-17'), '2024-02-29');
    expect(
      () => validateBusinessDay('2026-02-29', maxShopDayStr: '2026-12-17'),
      throwsA(isA<DomainException>()),
    );
    expect(
      () => validateBusinessDay('2026-12-18', maxShopDayStr: '2026-12-17'),
      throwsA(isA<DomainException>()),
    );
    expect(daysBetween('2026-12-09', '2026-12-17'), 8);
    expect(addCalendarDays('2026-12-30', 3), '2027-01-02');
  });

  test('T18: qa/hisabi_cases.json full 15-event acceptance suite in Dart', () {
    final fixture = _loadFixture();
    final now = DateTime.parse('2026-12-17T04:00:00Z');

    final customers = (fixture['customers'] as List).map((raw) {
      final c = raw as Map<String, dynamic>;
      return CustomerModel(
        shopId: 'shop-test',
        customerId: c['id'] as String,
        name: c['name'] as String,
        normalizedName: (c['name'] as String).toLowerCase(),
        hint: c['hint'] as String?,
        localRef: '#${c['id']}',
        version: 1,
        createdUtc: now,
        lastRecordedUtc: now,
      );
    }).toList();

    final eventsByCustomer = <String, List<LedgerEventModel>>{
      for (final c in customers) c.customerId: [],
    };

    final rawEvents = fixture['eventsInPostingOrder'] as List;
    for (var i = 0; i < rawEvents.length; i++) {
      final ev = rawEvents[i] as Map<String, dynamic>;
      final custId = ev['customer'] as String;
      final kindStr = ev['kind'] as String;
      final kind = kindStr == 'opening'
          ? LedgerKind.opening
          : (kindStr == 'payment' ? LedgerKind.payment : LedgerKind.credit);
      PaymentMode? mode;
      if (ev['mode'] == 'cash') mode = PaymentMode.cash;
      if (ev['mode'] == 'upi') mode = PaymentMode.upi;

      eventsByCustomer[custId]!.add(
        LedgerEventModel(
          shopId: 'shop-test',
          entryId: ev['id'] as String,
          opId: 'op-${ev['id']}',
          customerId: custId,
          rootId: ev['id'] as String,
          eventRole: EventRole.original,
          kind: kind,
          amountPaise: parsePaiseWire(ev['paise']),
          businessDay: ev['day'] as String,
          originalSlot: makePostingSlot(1, i + 1, 0, ev['id'] as String),
          note: ev['remark'] as String?,
          mode: mode,
          createdUtc: now,
        ),
      );
    }

    final snapshot = computeShopLiveSnapshot(
      customers: customers,
      eventsByCustomer: eventsByCustomer,
      asOfDay: '2026-12-17',
    );

    final expByCust = fixture['expectedByCustomer'] as Map<String, dynamic>;
    for (final s in snapshot.customerSummaries) {
      final exp = expByCust[s.customer.customerId] as Map<String, dynamic>;
      expect(s.balancePaise, exp['balance']);
      expect(s.oldestUnpaidDay, exp['oldestDay']);
      expect(s.ageDays, exp['age']);
      expect(s.bucket.name, exp['bucket']);
      expect(
        s.openLots.map((l) => [l.sourceEntryId, l.remainingPaise]).toList(),
        exp['remaining'],
      );
    }

    final expNow = fixture['expectedNow'] as Map<String, dynamic>;
    expect(snapshot.outstandingPaise, expNow['outstanding']);
    expect(snapshot.pendingCustomers, expNow['pendingCustomers']);
    expect(snapshot.settledCustomers, expNow['settledCustomers']);
    expect(snapshot.eligibleIdsInOrder, expNow['eligibleIdsInOrder']);
    expect(snapshot.eligibleCustomerBalancesPaise, expNow['eligibleCustomerBalances']);
    expect(snapshot.overdueAndCriticalCount, expNow['overdueAndCriticalCount']);
    expect(snapshot.overdueCustomerBalancesPaise, expNow['overdueCustomerBalances']);
    expect(
      snapshot.overduePrincipalAtOverdueThresholdPaise,
      expNow['overduePrincipalAt16Days'],
    );

    for (final rawP in fixture['expectedPeriods'] as List) {
      final p = rawP as Map<String, dynamic>;
      final actual = computeShopPeriodSummary(
        eventsByCustomer,
        p['from'] as String,
        p['through'] as String,
      );
      expect(actual.openingPaise, p['opening']);
      expect(actual.introducedOpeningPaise, p['introducedOpening']);
      expect(actual.creditsPaise, p['credits']);
      expect(actual.paymentsPaise, p['payments']);
      expect(actual.closingPaise, p['closing']);
      expect(actual.creditsCount, p['creditsCount']);
      expect(actual.paymentsCount, p['paymentsCount']);
    }
  });

  test('T11, T12, T15, T36: corrections, thresholds & seeded property test', () {
    final now = DateTime.parse('2026-12-17T04:00:00Z');
    // T11: Credit 500, payment 400, reduce credit to 300 -> blocked
    final t11 = [
      LedgerEventModel(
        shopId: 's',
        entryId: 'cr1',
        opId: 'op1',
        customerId: 'c1',
        rootId: 'cr1',
        eventRole: EventRole.original,
        kind: LedgerKind.credit,
        amountPaise: 50000,
        businessDay: '2026-12-10',
        originalSlot: makePostingSlot(1, 1, 0, 'cr1'),
        createdUtc: now,
      ),
      LedgerEventModel(
        shopId: 's',
        entryId: 'pm1',
        opId: 'op2',
        customerId: 'c1',
        rootId: 'pm1',
        eventRole: EventRole.original,
        kind: LedgerKind.payment,
        amountPaise: 40000,
        businessDay: '2026-12-12',
        originalSlot: makePostingSlot(1, 2, 0, 'pm1'),
        createdUtc: now,
      ),
      LedgerEventModel(
        shopId: 's',
        entryId: 'rev1',
        opId: 'op3',
        customerId: 'c1',
        rootId: 'cr1',
        targetId: 'cr1',
        eventRole: EventRole.reversal,
        kind: LedgerKind.credit,
        amountPaise: 50000,
        businessDay: '2026-12-10',
        originalSlot: makePostingSlot(1, 3, 0, 'rev1'),
        createdUtc: now,
      ),
      LedgerEventModel(
        shopId: 's',
        entryId: 'rep1',
        opId: 'op3',
        customerId: 'c1',
        rootId: 'cr1',
        targetId: 'cr1',
        eventRole: EventRole.replacement,
        kind: LedgerKind.credit,
        amountPaise: 30000,
        businessDay: '2026-12-10',
        originalSlot: makePostingSlot(1, 3, 1, 'rep1'),
        createdUtc: now,
      ),
    ];
    expect(
      () => replayCustomerLedger(t11, '2026-12-17'),
      throwsA(predicate((e) => e is DomainException && e.code == 'OVERPAYMENT')),
    );

    // T36 seeded randomized
    final rng = Random(20261217);
    for (var trial = 0; trial < 25; trial++) {
      final events = <LedgerEventModel>[];
      var balance = 0;
      var seq = 1;
      for (var step = 0; step < 40; step++) {
        final dayOffset = rng.nextInt(30);
        final day = addCalendarDays('2026-11-18', dayOffset);
        final lastDay = events.isNotEmpty ? events.last.businessDay : '2026-11-18';
        final useDay = day.compareTo(lastDay) < 0 ? lastDay : day;

        if (balance == 0 || rng.nextDouble() < 0.65) {
          final amt = rng.nextInt(50000) + 100;
          final id = 'e-$seq';
          events.add(
            LedgerEventModel(
              shopId: 's',
              entryId: id,
              opId: 'op-$seq',
              customerId: 'rand-c',
              rootId: id,
              eventRole: EventRole.original,
              kind: LedgerKind.credit,
              amountPaise: amt,
              businessDay: useDay,
              originalSlot: makePostingSlot(1, seq, 0, id),
              createdUtc: now,
            ),
          );
          balance += amt;
        } else {
          final pay = rng.nextInt(balance) + 1;
          final id = 'e-$seq';
          events.add(
            LedgerEventModel(
              shopId: 's',
              entryId: id,
              opId: 'op-$seq',
              customerId: 'rand-c',
              rootId: id,
              eventRole: EventRole.original,
              kind: LedgerKind.payment,
              amountPaise: pay,
              businessDay: useDay,
              originalSlot: makePostingSlot(1, seq, 0, id),
              createdUtc: now,
            ),
          );
          balance -= pay;
        }
        seq++;
        final res = replayCustomerLedger(events, '2026-12-17');
        expect(res.balancePaise, balance);
        final lotSum = res.openLots.fold<int>(0, (acc, l) => acc + l.remainingPaise);
        expect(lotSum, res.balancePaise);
      }
    }
  });
}
