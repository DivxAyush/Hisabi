import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabi/core/dates.dart';
import 'package:hisabi/core/errors.dart';
import 'package:hisabi/data/local/database.dart';
import 'package:hisabi/data/repositories/ledger_repository.dart';
import 'package:hisabi/domain/models.dart';
import 'package:hisabi/services/export/export_service.dart';
import 'package:hisabi/services/notifications/notification_service.dart';
import 'package:hisabi/services/restore/portable_backup_service.dart';
import 'package:hisabi/services/secure_storage/security_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late HisabiDatabase db;
  late FixedShopClock clock;
  late LedgerRepository repo;

  setUp(() {
    db = HisabiDatabase.inMemory();
    clock = FixedShopClock(DateTime.parse('2026-12-17T06:00:00Z'));
    repo = LedgerRepository(db, clock);
  });

  tearDown(() async {
    await db.close();
  });

  test('T01, T02, T03, T04, T05, T13, T14: full offline Ayush lifecycle & DB persistence', () async {
    // T01: Offline shop creation & idempotent re-call
    final shop = await repo.createShopOffline(displayName: 'Gupta General Store');
    final shop2 = await repo.createShopOffline(displayName: 'Ignored Second');
    expect(shop.shopId, shop2.shopId);
    expect(shop.isBound, false);

    // T14: Two customers named Ayush Gupta sharing phone -> distinct records & localRefs
    final ayush1 = await repo.createCustomer(
      shopId: shop.shopId,
      name: 'Ayush Gupta',
      hint: 'Gali 2',
      phone: '9876543210',
    );
    final ayush2 = await repo.createCustomer(
      shopId: shop.shopId,
      name: 'Ayush Gupta',
      hint: 'Station Road',
      phone: '9876543210',
    );
    expect(ayush1.customerId, isNot(ayush2.customerId));
    expect(ayush1.localRef, '#001');
    expect(ayush2.localRef, '#002');

    // T02: Five credits (23, 45, 77, 33, 45) with deliberate repeated 45 & T05 same-opId guard
    final c1 = await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.credit,
      amountPaise: 2300,
      businessDay: '2026-12-12',
      note: 'Biscuit',
      opId: 'op_1',
    );
    // T05: Duplicate press with identical op_1 must NOT create a second row
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.credit,
      amountPaise: 2300,
      businessDay: '2026-12-12',
      note: 'Biscuit',
      opId: 'op_1',
    );

    final c2 = await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.credit,
      amountPaise: 4500,
      businessDay: '2026-12-13',
      note: 'Milk',
      opId: 'op_2',
    );
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.credit,
      amountPaise: 7700,
      businessDay: '2026-12-14',
      opId: 'op_3',
    );
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.credit,
      amountPaise: 3300,
      businessDay: '2026-12-15',
      opId: 'op_4',
    );
    final c5 = await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.credit,
      amountPaise: 4500,
      businessDay: '2026-12-16',
      note: 'Sugar',
      opId: 'op_5',
    );
    expect(c2.entry.entryId, isNot(c5.entry.entryId));
    expect(c5.newBalancePaise, 22300);

    // T03: Receive ₹100 -> ₹123, FIFO allocations 23, 45, 32
    final p1 = await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.payment,
      amountPaise: 10000,
      businessDay: '2026-12-17',
      mode: PaymentMode.cash,
      opId: 'op_6',
    );
    expect(p1.newBalancePaise, 12300);
    final allocs = await repo.getPaymentAllocations(shop.shopId, p1.entry.entryId);
    expect(allocs.map((a) => a.appliedPaise).toList(), [2300, 4500, 3200]);

    // T08 / T10: Attempt overpayment -> rolls back cleanly, balance stays 12300
    await expectLater(
      repo.addLedgerEntry(
        shopId: shop.shopId,
        customerId: ayush1.customerId,
        kind: LedgerKind.payment,
        amountPaise: 12301,
        businessDay: '2026-12-17',
        opId: 'op_over',
      ),
      throwsA(predicate((e) => e is DomainException && e.code == 'OVERPAYMENT')),
    );
    var snap = await repo.getLiveSnapshot(shop.shopId);
    expect(snap.outstandingPaise, 12300);

    // T04: Pay remaining ₹123 -> settled; then ₹40 -> reopened
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.payment,
      amountPaise: 12300,
      businessDay: '2026-12-17',
      opId: 'op_7',
    );
    snap = await repo.getLiveSnapshot(shop.shopId);
    expect(snap.outstandingPaise, 0);
    expect(snap.settledCustomers, 1);

    final reopen = await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      kind: LedgerKind.credit,
      amountPaise: 4000,
      businessDay: '2026-12-17',
      opId: 'op_8',
    );
    expect(reopen.newBalancePaise, 4000);

    // T13: Offline Undo (reversal) preserves both entries in audit chain & restores ₹0
    final afterUndo = await repo.reverseOrCorrectEntry(
      shopId: shop.shopId,
      customerId: ayush1.customerId,
      targetEntryId: reopen.entry.entryId,
      reason: 'Quick undo',
      opId: 'op_9',
    );
    expect(afterUndo, 0);
    final chain = await repo.getEntryAuditChain(shop.shopId, c1.entry.entryId);
    expect(chain.length, 1);
    final undoChain = await repo.getEntryAuditChain(shop.shopId, reopen.entry.entryId);
    expect(undoChain.length, 2); // original + reversal
  });

  test('T21 & T24: .hisabi encrypted backup/restore & derived mismatch repair', () async {
    final shop = await repo.createShopOffline(displayName: 'Backup Kirana');
    final cust = await repo.createCustomer(shopId: shop.shopId, name: 'Sita');
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: cust.customerId,
      kind: LedgerKind.credit,
      amountPaise: 8000,
      businessDay: '2026-12-09',
      note: 'Dal',
      opId: 'op_bk_1',
    );

    // T24: Corrupt derived balance artificially -> repair restores ₹80 from immutable events
    await (db.update(db.customerBalances)
          ..where((t) => t.shopId.equals(shop.shopId) & t.customerId.equals(cust.customerId)))
        .write(const CustomerBalancesCompanion(balancePaise: Value(999999)));
    final repaired = await repo.repairDerivedProjectionsIfNeeded(shop.shopId);
    expect(repaired, true);
    final live = await repo.getLiveSnapshot(shop.shopId);
    expect(live.outstandingPaise, 8000);

    // T21: Export encrypted .hisabi portable copy
    final backupSvc = PortableBackupService(db, repo, clock);
    final bytes = await backupSvc.exportEncryptedPortableBackup(
      shopId: shop.shopId,
      recoveryPassphrase: 'my-secret-passphrase',
    );

    // Wrong passphrase rejected without touching live DB
    await expectLater(
      backupSvc.verifyAndRestorePortableBackup(
        fileBytes: bytes,
        recoveryPassphrase: 'wrong-passphrase',
      ),
      throwsA(predicate((e) => e is DomainException && e.code == 'RESTORE_MISMATCH')),
    );

    // Truncated archive rejected
    await expectLater(
      backupSvc.verifyAndRestorePortableBackup(
        fileBytes: Uint8List.fromList(bytes.sublist(0, bytes.length ~/ 2)),
        recoveryPassphrase: 'my-secret-passphrase',
      ),
      throwsA(predicate((e) => e is DomainException && e.code == 'RESTORE_MISMATCH')),
    );

    // Valid restore on clean DB
    final cleanDb = HisabiDatabase.inMemory();
    final cleanRepo = LedgerRepository(cleanDb, clock);
    final cleanBackupSvc = PortableBackupService(cleanDb, cleanRepo, clock);
    final restored = await cleanBackupSvc.verifyAndRestorePortableBackup(
      fileBytes: bytes,
      recoveryPassphrase: 'my-secret-passphrase',
    );
    expect(restored.shopName, 'Backup Kirana');
    expect(restored.customers, 1);
    expect(restored.outstandingPaise, 8000);
    await cleanDb.close();
  });

  test('T16, T26, T27, T28: snooze/notifications, PDF/XLSX formula guard, PIN lockout & 5k search', () async {
    final shop = await repo.createShopOffline(displayName: 'Gupta Store');
    final c = await repo.createCustomer(shopId: shop.shopId, name: 'Sita', phone: '9876543210');
    await repo.addLedgerEntry(
      shopId: shop.shopId,
      customerId: c.customerId,
      kind: LedgerKind.credit,
      amountPaise: 8000,
      businessDay: '2026-12-09',
      note: ' =SUM(A1) चीनी',
      opId: 'op_s1',
    );

    // T16: Notification rolling schedule & snooze
    final notif = HisabiNotificationService(db);
    var live = await repo.getLiveSnapshot(shop.shopId);
    expect(live.eligibleIdsInOrder, [c.customerId]);

    final sched = await notif.syncSchedule(
      shopId: shop.shopId,
      settings: const ShopReminderSettingsModel(enabled: true, timeMinutes: 900),
      snapshot: live,
      clock: clock,
      skipOsCallsInTest: true,
    );
    expect(sched.scheduledDays, 7);

    // Snooze for 3 days removes from today's eligible digest
    await repo.updateCustomerReminderRule(
      shopId: shop.shopId,
      customerId: c.customerId,
      muted: false,
      snoozeUntilDay: addCalendarDays('2026-12-17', 3),
    );
    live = await repo.getLiveSnapshot(shop.shopId);
    expect(live.eligibleIdsInOrder, isEmpty);

    // T26: XLSX formula injection guard & PDF generation
    final exportSvc = ExportService();
    final entries = await repo.getShopEffectiveEntries(shop.shopId);
    final summary = await repo.getPeriodSummary(shop.shopId, '2026-12-01', '2026-12-17');
    final desc = ExportDescriptor(
      shopName: shop.displayName,
      fromDay: '2026-12-01',
      throughDay: '2026-12-17',
      periodSummary: summary,
      entries: entries,
      customerSummaries: live.customerSummaries,
      customerNameMap: {c.customerId: c.name},
      includeNotes: true,
      includePhone: false,
      pendingSyncCount: 1,
      generatedAtUtc: clock.nowUtc(),
    );

    final xlsxBytes = exportSvc.generateXlsx(desc);
    expect(xlsxBytes.isNotEmpty, true);
    final parsedExcel = Excel.decodeBytes(xlsxBytes);
    final noteCell = parsedExcel['Entries'].rows[1][7]?.value.toString();
    expect(noteCell, "'=SUM(A1) चीनी");
    expect(ExportService.sanitizeSpreadsheetText('  =SUM(A1)'), "'  =SUM(A1)");

    final pdfBytes = await exportSvc.generatePdf(desc);
    expect(ascii.decode(pdfBytes.sublist(0, 4)), '%PDF');

    // T27/T34: PIN PBKDF2 verification & cooldown
    final sec = SecurityService(MemoryKeyValueSecretStore());
    await sec.setAppPin('246810');
    expect((await sec.verifyAppPin('246810', now: clock.nowUtc())).ok, true);
    expect((await sec.verifyAppPin('111111', now: clock.nowUtc())).ok, false);
    expect((await sec.verifyAppPin('111111', now: clock.nowUtc())).ok, false);
    final third = await sec.verifyAppPin('111111', now: clock.nowUtc());
    expect(third.ok, false);
    expect(third.cooldownSeconds, greaterThan(0));

    // T28: 5,000 synthetic customers indexed query benchmark
    await db.batch((batch) {
      batch.insertAll(
        db.customers,
        List.generate(5000, (i) {
          final name = i == 4999 ? 'Zuber Kirana' : 'Customer $i';
          return CustomersCompanion.insert(
            shopId: shop.shopId,
            customerId: 'bench_$i',
            name: name,
            normalizedName: name.toLowerCase(),
            localRef: '#B${i + 10}',
            createdUtc: clock.nowUtc(),
            lastRecordedUtc: clock.nowUtc(),
          );
        }),
      );
    });
    final sw = Stopwatch()..start();
    final hits = await (db.select(db.customers)
          ..where((t) => t.shopId.equals(shop.shopId) & t.normalizedName.like('zuber%')))
        .get();
    sw.stop();
    expect(hits.length, 1);
    expect(sw.elapsedMilliseconds, lessThan(150));
  });
}
