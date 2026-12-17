import 'dart:convert';

import 'package:drift/drift.dart';

import '../../core/dates.dart';
import '../../core/errors.dart';
import '../../core/money.dart';
import '../../domain/models.dart';
import '../local/database.dart';
import '../remote/api_client.dart';
import '../repositories/ledger_repository.dart';

class SyncRunResult {
  const SyncRunResult({
    required this.state,
    this.pushedCount = 0,
    this.pulledCount = 0,
    this.blockedOpId,
    this.blockedCode,
  });

  final SyncLabelState state;
  final int pushedCount;
  final int pulledCount;
  final String? blockedOpId;
  final String? blockedCode;
}

class SyncEngine {
  SyncEngine({
    required this.db,
    required this.repo,
    required this.api,
    required this.clock,
  });

  final HisabiDatabase db;
  final LedgerRepository repo;
  final HisabiApiClient api;
  final ShopClock clock;

  bool _inFlight = false;

  Future<SyncRunResult> syncShop(String shopId) async {
    if (_inFlight) {
      return const SyncRunResult(state: SyncLabelState.syncing);
    }
    _inFlight = true;
    try {
      final shop = await (db.select(db.shops)..where((t) => t.shopId.equals(shopId))).getSingleOrNull();
      if (shop == null) {
        return const SyncRunResult(state: SyncLabelState.phoneOnly);
      }
      if (shop.bindingState != 'bound') {
        return const SyncRunResult(state: SyncLabelState.phoneOnly);
      }

      final syncState = await (db.select(db.syncStates)..where((t) => t.shopId.equals(shopId))).getSingle();
      if (syncState.reconciliationState == 'writer_revoked') {
        return const SyncRunResult(state: SyncLabelState.needsAttention, blockedCode: 'WRITER_REVOKED');
      }

      // 1. Push pending outbox in batches of 25
      var pushed = 0;
      while (true) {
        final pending = await (db.select(db.outbox)
              ..where((t) => t.shopId.equals(shopId) & t.status.equals('pending'))
              ..orderBy([(t) => OrderingTerm.asc(t.localSeq)])
              ..limit(25))
            .get();
        if (pending.isEmpty) break;

        final opsPayload = pending
            .map((o) => jsonDecode(o.payloadJson) as Map<String, dynamic>)
            .toList(growable: false);

        final res = await api.pushOperations(
          shopId: shopId,
          writerGeneration: syncState.generation,
          operations: opsPayload,
        );

        final receipts = (res['receipts'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
        final blocked = res['blocked'] as Map<String, dynamic>?;
        final headRev = int.tryParse(res['headRevision']?.toString() ?? '') ?? syncState.serverHeadRevision;

        await db.transaction(() async {
          for (final r in receipts) {
            final opId = r['opId'] as String;
            final rev = int.tryParse(r['revision']?.toString() ?? '');
            await (db.update(db.outbox)..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
                .write(const OutboxCompanion(status: Value('acked')));
            await (db.update(db.operations)..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
                .write(OperationsCompanion(state: const Value('accepted'), serverRevision: Value(rev)));
            await (db.update(db.ledgerEvents)..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
                .write(const LedgerEventsCompanion(syncState: Value('synced')));
            await (db.update(db.effectiveEntries)..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
                .write(const EffectiveEntriesCompanion(syncState: Value('synced')));
            pushed += 1;
          }

          if (blocked != null) {
            final blockedOpId = blocked['opId'] as String;
            final code = blocked['code'] as String? ?? 'CONFLICT';
            await (db.update(db.outbox)..where((t) => t.shopId.equals(shopId) & t.opId.equals(blockedOpId)))
                .write(OutboxCompanion(status: const Value('blocked'), safeErrorCode: Value(code)));
            await (db.update(db.operations)..where((t) => t.shopId.equals(shopId) & t.opId.equals(blockedOpId)))
                .write(const OperationsCompanion(state: Value('blocked')));
            await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
              SyncStatesCompanion(
                reconciliationState: Value(code == 'WRITER_REVOKED' ? 'writer_revoked' : 'needs_review'),
                serverHeadRevision: Value(headRev),
              ),
            );
          } else {
            await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
              SyncStatesCompanion(
                serverHeadRevision: Value(headRev),
                lastAckUtc: Value(clock.nowUtc()),
              ),
            );
          }
        });

        if (blocked != null) {
          return SyncRunResult(
            state: SyncLabelState.needsAttention,
            pushedCount: pushed,
            blockedOpId: blocked['opId'] as String?,
            blockedCode: blocked['code'] as String?,
          );
        }
      }

      // 2. Pull any unseen server changes in ascending revision order
      var pulled = 0;
      var cursor = (await (db.select(db.syncStates)..where((t) => t.shopId.equals(shopId))).getSingle()).cursor;
      int? targetHead;

      while (true) {
        final pullRes = await api.pullChanges(shopId: shopId, after: cursor, through: targetHead, limit: 50);
        targetHead ??= int.tryParse(pullRes['throughRevision']?.toString() ?? '');
        final changes = (pullRes['changes'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
        final hasMore = pullRes['hasMore'] as bool? ?? false;
        final nextCursor = int.tryParse(pullRes['nextCursor']?.toString() ?? '') ?? cursor;

        if (changes.isNotEmpty) {
          await db.transaction(() async {
            for (final ch in changes) {
              final opId = ch['opId'] as String;
              final existingOp = await (db.select(db.operations)
                    ..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
                  .getSingleOrNull();
              if (existingOp != null) {
                // Echo confirmation of own op — never double apply
                final rev = int.tryParse(ch['revision']?.toString() ?? '');
                await (db.update(db.operations)..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
                    .write(OperationsCompanion(state: const Value('accepted'), serverRevision: Value(rev)));
              } else {
                await _applyPulledChangeInTx(shopId, ch);
                pulled += 1;
              }
            }
            await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
              SyncStatesCompanion(
                cursor: Value(nextCursor),
                serverHeadRevision: Value(targetHead ?? nextCursor),
                lastAckUtc: Value(clock.nowUtc()),
              ),
            );
          });
        } else {
          await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
            SyncStatesCompanion(
              cursor: Value(nextCursor),
              serverHeadRevision: Value(targetHead ?? nextCursor),
              lastAckUtc: Value(clock.nowUtc()),
            ),
          );
        }

        cursor = nextCursor;
        if (!hasMore) break;
      }

      // Check backup protection status silently
      try {
        final prot = await api.getProtection(shopId);
        final backup = prot['backup'] as Map<String, dynamic>?;
        final drillAt = backup?['restoreDrillVerifiedAt'] as String?;
        if (drillAt != null) {
          await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
            SyncStatesCompanion(lastVerifiedBackupUtc: Value(DateTime.tryParse(drillAt))),
          );
        }
      } catch (_) {}

      return SyncRunResult(state: SyncLabelState.synced, pushedCount: pushed, pulledCount: pulled);
    } on ApiException catch (e) {
      if (e.httpStatus == 401 || e.code == 'REAUTH_REQUIRED') {
        return const SyncRunResult(state: SyncLabelState.reauthRequired, blockedCode: 'REAUTH_REQUIRED');
      }
      if (e.httpStatus == 403 || e.code == 'WRITER_REVOKED') {
        await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
          const SyncStatesCompanion(reconciliationState: Value('writer_revoked')),
        );
        return const SyncRunResult(state: SyncLabelState.needsAttention, blockedCode: 'WRITER_REVOKED');
      }
      if (e.code == 'NETWORK_ERROR') {
        return const SyncRunResult(state: SyncLabelState.waitingInternet);
      }
      return SyncRunResult(state: SyncLabelState.needsAttention, blockedCode: e.code);
    } finally {
      _inFlight = false;
    }
  }

  Future<void> bindShopAndSync(String shopId, String ownerId) async {
    final shop = await (db.select(db.shops)..where((t) => t.shopId.equals(shopId))).getSingle();
    await api.bindShop(
      shopId: shop.shopId,
      displayName: shop.displayName,
      ownerName: shop.ownerName,
      createdUtc: shop.createdUtc,
    );
    await db.transaction(() async {
      await (db.update(db.shops)..where((t) => t.shopId.equals(shopId))).write(
        const ShopsCompanion(bindingState: Value('bound')),
      );
      await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
        SyncStatesCompanion(ownerId: Value(ownerId)),
      );
    });
    await syncShop(shopId);
  }

  Future<({int customers, int events, int outstandingPaise, String revision})> restoreFromCloud({
    required String shopId,
    required String ownerId,
    required String newDeviceId,
  }) async {
    final start = await api.startRestore(shopId);
    final jobId = start['jobId'] as String;
    final shopJson = (start['shop'] as Map).cast<String, dynamic>();
    final manifest = (start['manifest'] as Map).cast<String, dynamic>();

    final customers = <Map<String, dynamic>>[];
    var offset = 0;
    while (true) {
      final chunk = await api.fetchRestoreChunk(
        shopId: shopId,
        jobId: jobId,
        kind: 'customers',
        offset: offset,
      );
      customers.addAll((chunk['items'] as List).cast<Map<String, dynamic>>());
      if (chunk['hasMore'] != true) break;
      offset = chunk['nextOffset'] as int;
    }

    final events = <Map<String, dynamic>>[];
    offset = 0;
    while (true) {
      final chunk = await api.fetchRestoreChunk(
        shopId: shopId,
        jobId: jobId,
        kind: 'ledgerEvents',
        offset: offset,
      );
      events.addAll((chunk['items'] as List).cast<Map<String, dynamic>>());
      if (chunk['hasMore'] != true) break;
      offset = chunk['nextOffset'] as int;
    }

    final rulesRes = await api.fetchRestoreChunk(
      shopId: shopId,
      jobId: jobId,
      kind: 'reminderRules',
      offset: 0,
    );
    final rules = (rulesRes['items'] as List).cast<Map<String, dynamic>>();

    // Verify counts before activation
    final expectedCust = manifest['customerCount'] as int;
    if (customers.length != expectedCust) {
      throw const DomainException('RESTORE_MISMATCH', 'Customer count mismatch during restore.');
    }

    final rev = int.parse(manifest['fixedRevision'].toString());
    final expectedOutstanding = parsePaiseWire(manifest['totalOutstandingPaise'], allowZero: true);

    await db.transaction(() async {
      // Clear any previous shop records cleanly before activating verified cloud snapshot
      await db.delete(db.allocations).go();
      await db.delete(db.openLots).go();
      await db.delete(db.effectiveEntries).go();
      await db.delete(db.customerBalances).go();
      await db.delete(db.dailyTotals).go();
      await db.delete(db.ledgerEvents).go();
      await db.delete(db.outbox).go();
      await db.delete(db.operations).go();
      await db.delete(db.reminderRules).go();
      await db.delete(db.customers).go();
      await db.delete(db.syncStates).go();
      await db.delete(db.shops).go();

      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              shopId: shopId,
              displayName: shopJson['displayName'] as String,
              ownerName: Value(shopJson['ownerName'] as String?),
              bindingState: const Value('bound'),
              zone: Value(shopJson['zone'] as String? ?? kShopTimezone),
              currency: Value(shopJson['currency'] as String? ?? 'INR'),
              createdUtc: clock.nowUtc(),
            ),
          );

      await db.into(db.syncStates).insert(
            SyncStatesCompanion.insert(
              shopId: shopId,
              ownerId: Value(ownerId),
              deviceId: newDeviceId,
              generation: Value(shopJson['writerGeneration'] as int? ?? 1),
              nextLocalSeq: Value(shopJson['expectedWriterSeq'] as int? ?? 1),
              cursor: Value(rev),
              serverHeadRevision: Value(rev),
              lastAckUtc: Value(clock.nowUtc()),
            ),
          );

      for (final c in customers) {
        await db.into(db.customers).insert(
              CustomersCompanion.insert(
                shopId: shopId,
                customerId: c['customerId'] as String,
                name: c['name'] as String,
                normalizedName: c['normalizedName'] as String,
                phone: Value(c['phone'] as String?),
                hint: Value(c['hint'] as String?),
                limitPaise: Value(c['limitPaise'] != null ? parsePaiseWire(c['limitPaise']) : null),
                localRef: c['localRef'] as String? ?? '#001',
                version: Value(c['version'] as int? ?? 1),
                createdUtc: DateTime.parse(c['createdUtc'] as String),
                lastRecordedUtc: DateTime.parse(c['lastRecordedUtc'] as String),
              ),
            );
      }

      for (final e in events) {
        await db.into(db.ledgerEvents).insert(
              LedgerEventsCompanion.insert(
                shopId: shopId,
                entryId: e['entryId'] as String,
                opId: e['opId'] as String,
                customerId: e['customerId'] as String,
                rootId: e['rootId'] as String,
                targetId: Value(e['targetId'] as String?),
                eventRole: e['eventRole'] as String,
                kind: e['kind'] as String,
                amountPaise: parsePaiseWire(e['amountPaise']),
                businessDay: e['businessDay'] as String,
                originalSlot: e['originalSlot'] as String,
                note: Value(e['note'] as String?),
                mode: Value(e['mode'] as String?),
                reason: Value(e['reason'] as String?),
                createdUtc: DateTime.parse(e['createdUtc'] as String),
                syncState: const Value('synced'),
              ),
            );
      }

      for (final r in rules) {
        await db.into(db.reminderRules).insert(
              ReminderRulesCompanion.insert(
                shopId: shopId,
                scopeKey: r['scopeKey'] as String,
                enabled: Value(r['enabled'] as bool? ?? false),
                timeMinutes: Value(r['timeMinutes'] as int? ?? 540),
                firstDays: Value(r['firstDays'] as int? ?? 8),
                overdueDays: Value(r['overdueDays'] as int? ?? 16),
                criticalDays: Value(r['criticalDays'] as int? ?? 31),
                privateNotification: Value(r['privateNotification'] as bool? ?? true),
                customerId: Value(r['customerId'] as String?),
                muted: Value(r['muted'] as bool? ?? false),
                snoozeUntilDay: Value(r['snoozeUntilDay'] as String?),
              ),
            );
      }
    });

    await repo.repairDerivedProjectionsIfNeeded(shopId);
    final live = await repo.getLiveSnapshot(shopId);
    if (live.outstandingPaise != expectedOutstanding) {
      throw const DomainException('RESTORE_MISMATCH', 'Rebuilt outstanding total does not match manifest.');
    }

    return (
      customers: customers.length,
      events: events.length,
      outstandingPaise: live.outstandingPaise,
      revision: rev.toString(),
    );
  }

  Future<void> _applyPulledChangeInTx(String shopId, Map<String, dynamic> ch) async {
    final events = (ch['events'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
    for (final e in events) {
      await db.into(db.ledgerEvents).insertOnConflictUpdate(
            LedgerEventsCompanion.insert(
              shopId: shopId,
              entryId: e['entryId'] as String,
              opId: e['opId'] as String,
              customerId: e['customerId'] as String,
              rootId: e['rootId'] as String,
              targetId: Value(e['targetId'] as String?),
              eventRole: e['eventRole'] as String,
              kind: e['kind'] as String,
              amountPaise: parsePaiseWire(e['amountPaise']),
              businessDay: e['businessDay'] as String,
              originalSlot: e['originalSlot'] as String,
              note: Value(e['note'] as String?),
              mode: Value(e['mode'] as String?),
              reason: Value(e['reason'] as String?),
              createdUtc: DateTime.parse(e['createdUtc'] as String),
              syncState: const Value('synced'),
            ),
          );
    }
    await repo.repairDerivedProjectionsIfNeeded(shopId);
  }
}
