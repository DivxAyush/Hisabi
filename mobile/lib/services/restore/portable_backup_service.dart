import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';
import 'package:drift/drift.dart';

import '../../core/dates.dart';
import '../../core/errors.dart';
import '../../core/money.dart';
import '../../data/local/database.dart';
import '../../data/repositories/ledger_repository.dart';
import '../../domain/ledger_engine.dart';
import '../../domain/models.dart';

class PortableBackupService {
  PortableBackupService(this.db, this.repo, this.clock);

  final HisabiDatabase db;
  final LedgerRepository repo;
  final ShopClock clock;

  static final AesGcm _aesGcm = AesGcm.with256bits();
  static final Pbkdf2 _pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 25000,
    bits: 256,
  );

  /// Exports a consistent encrypted `.hisabi` portable copy (excluding PIN, OTP, tokens, DB key).
  Future<Uint8List> exportEncryptedPortableBackup({
    required String shopId,
    required String recoveryPassphrase,
  }) async {
    if (recoveryPassphrase.trim().length < 6) {
      throw const DomainException('VALIDATION_ERROR', 'Recovery passphrase must be at least 6 characters.');
    }

    final shop = await (db.select(db.shops)..where((t) => t.shopId.equals(shopId))).getSingle();
    final sync = await (db.select(db.syncStates)..where((t) => t.shopId.equals(shopId))).getSingle();
    final customers = await (db.select(db.customers)..where((t) => t.shopId.equals(shopId))).get();
    final events = await (db.select(db.ledgerEvents)..where((t) => t.shopId.equals(shopId))).get();
    final outbox = await (db.select(db.outbox)
          ..where((t) => t.shopId.equals(shopId) & t.status.equals('pending')))
        .get();
    final rules = await (db.select(db.reminderRules)..where((t) => t.shopId.equals(shopId))).get();
    final live = await repo.getLiveSnapshot(shopId);

    final inner = {
      'format': 'hisabi-portable-v1',
      'exportedUtc': clock.nowUtc().toIso8601String(),
      'shop': {
        'shopId': shop.shopId,
        'displayName': shop.displayName,
        'ownerName': shop.ownerName,
        'bindingState': shop.bindingState,
        'zone': shop.zone,
        'currency': shop.currency,
        'profileVersion': shop.profileVersion,
        'createdUtc': shop.createdUtc.toIso8601String(),
      },
      'syncMeta': {
        'baseRevision': sync.serverHeadRevision,
        'cursor': sync.cursor,
        'generation': sync.generation,
        'nextLocalSeq': sync.nextLocalSeq,
      },
      'counts': {
        'customers': customers.length,
        'events': events.length,
        'pendingOutbox': outbox.length,
        'outstandingPaise': live.outstandingPaise.toString(),
      },
      'customers': customers
          .map((c) => {
                'customerId': c.customerId,
                'name': c.name,
                'normalizedName': c.normalizedName,
                'phone': c.phone,
                'hint': c.hint,
                'limitPaise': c.limitPaise?.toString(),
                'localRef': c.localRef,
                'version': c.version,
                'createdUtc': c.createdUtc.toIso8601String(),
                'lastRecordedUtc': c.lastRecordedUtc.toIso8601String(),
              })
          .toList(),
      'ledgerEvents': events
          .map((e) => {
                'entryId': e.entryId,
                'opId': e.opId,
                'customerId': e.customerId,
                'rootId': e.rootId,
                'targetId': e.targetId,
                'eventRole': e.eventRole,
                'kind': e.kind,
                'amountPaise': e.amountPaise.toString(),
                'businessDay': e.businessDay,
                'originalSlot': e.originalSlot,
                'note': e.note,
                'mode': e.mode,
                'reason': e.reason,
                'createdUtc': e.createdUtc.toIso8601String(),
                'syncState': e.syncState,
              })
          .toList(),
      'pendingOutbox': outbox
          .map((o) => {
                'opId': o.opId,
                'localSeq': o.localSeq,
                'generation': o.generation,
                'payloadJson': o.payloadJson,
                'status': o.status,
              })
          .toList(),
      'reminderRules': rules
          .map((r) => {
                'scopeKey': r.scopeKey,
                'enabled': r.enabled,
                'timeMinutes': r.timeMinutes,
                'firstDays': r.firstDays,
                'overdueDays': r.overdueDays,
                'criticalDays': r.criticalDays,
                'privateNotification': r.privateNotification,
                'customerId': r.customerId,
                'muted': r.muted,
                'snoozeUntilDay': r.snoozeUntilDay,
              })
          .toList(),
    };

    final innerBytes = utf8.encode(jsonEncode(inner));
    final innerSha = crypto.sha256.convert(innerBytes).toString();

    final rng = Random.secure();
    final salt = List<int>.generate(16, (_) => rng.nextInt(256));
    final nonce = List<int>.generate(12, (_) => rng.nextInt(256));
    final key = await _pbkdf2.deriveKeyFromPassword(password: recoveryPassphrase, nonce: salt);
    final secretBox = await _aesGcm.encrypt(innerBytes, secretKey: key, nonce: nonce);

    final envelope = {
      'magic': 'HISABI_BACKUP_V1',
      'salt': base64Encode(salt),
      'nonce': base64Encode(nonce),
      'mac': base64Encode(secretBox.mac.bytes),
      'ciphertext': base64Encode(secretBox.cipherText),
      'payloadSha256': innerSha,
    };

    return Uint8List.fromList(utf8.encode(jsonEncode(envelope)));
  }

  /// Decrypts, validates checksum & ledger invariants in isolation before modifying live DB (T21).
  Future<({String shopId, String shopName, int customers, int events, int outstandingPaise})>
      verifyAndRestorePortableBackup({
    required Uint8List fileBytes,
    required String recoveryPassphrase,
  }) async {
    if (fileBytes.length > 50 * 1024 * 1024) {
      throw const DomainException('RESTORE_MISMATCH', 'Backup archive exceeds maximum size.');
    }

    Map<String, dynamic> envelope;
    try {
      envelope = jsonDecode(utf8.decode(fileBytes)) as Map<String, dynamic>;
    } catch (_) {
      throw const DomainException('RESTORE_MISMATCH', 'Corrupted or truncated .hisabi archive.');
    }

    if (envelope['magic'] != 'HISABI_BACKUP_V1') {
      throw const DomainException('RESTORE_MISMATCH', 'Unsupported .hisabi backup format.');
    }

    List<int> clearBytes;
    try {
      final salt = base64Decode(envelope['salt'] as String);
      final nonce = base64Decode(envelope['nonce'] as String);
      final mac = Mac(base64Decode(envelope['mac'] as String));
      final cipherText = base64Decode(envelope['ciphertext'] as String);
      final key = await _pbkdf2.deriveKeyFromPassword(password: recoveryPassphrase, nonce: salt);
      clearBytes = await _aesGcm.decrypt(
        SecretBox(cipherText, nonce: nonce, mac: mac),
        secretKey: key,
      );
    } catch (_) {
      throw const DomainException('RESTORE_MISMATCH', 'Incorrect recovery passphrase or tampered file.');
    }

    final actualSha = crypto.sha256.convert(clearBytes).toString();
    if (actualSha != envelope['payloadSha256']) {
      throw const DomainException('RESTORE_MISMATCH', 'Archive integrity checksum mismatch.');
    }

    final payload = jsonDecode(utf8.decode(clearBytes)) as Map<String, dynamic>;
    if (payload['format'] != 'hisabi-portable-v1') {
      throw const DomainException('RESTORE_MISMATCH', 'Incompatible backup schema.');
    }

    final shopMap = (payload['shop'] as Map).cast<String, dynamic>();
    final syncMeta = (payload['syncMeta'] as Map).cast<String, dynamic>();
    final counts = (payload['counts'] as Map).cast<String, dynamic>();
    final custList = (payload['customers'] as List).cast<Map<String, dynamic>>();
    final evList = (payload['ledgerEvents'] as List).cast<Map<String, dynamic>>();
    final outboxList = (payload['pendingOutbox'] as List).cast<Map<String, dynamic>>();
    final rulesList = (payload['reminderRules'] as List).cast<Map<String, dynamic>>();

    if (custList.length != counts['customers'] || evList.length != counts['events']) {
      throw const DomainException('RESTORE_MISMATCH', 'Backup counts mismatch.');
    }

    final shopId = shopMap['shopId'] as String;
    final today = clock.todayShopDay();
    final eventsByCust = <String, List<LedgerEventModel>>{};
    for (final e in evList) {
      final cid = e['customerId'] as String;
      eventsByCust.putIfAbsent(cid, () => []).add(
            LedgerEventModel(
              shopId: shopId,
              entryId: e['entryId'] as String,
              opId: e['opId'] as String,
              customerId: cid,
              rootId: e['rootId'] as String,
              targetId: e['targetId'] as String?,
              eventRole: EventRole.values.byName(e['eventRole'] as String),
              kind: LedgerKind.values.byName(e['kind'] as String),
              amountPaise: parsePaiseWire(e['amountPaise']),
              businessDay: e['businessDay'] as String,
              originalSlot: e['originalSlot'] as String,
              note: e['note'] as String?,
              mode: e['mode'] != null ? PaymentMode.values.byName(e['mode'] as String) : null,
              reason: e['reason'] as String?,
              createdUtc: DateTime.parse(e['createdUtc'] as String),
            ),
          );
    }

    var stagedOutstanding = 0;
    for (final c in custList) {
      final replay = replayCustomerLedger(eventsByCust[c['customerId']] ?? const [], today);
      stagedOutstanding = addCheckedPaise(stagedOutstanding, replay.balancePaise);
    }
    if (stagedOutstanding != parsePaiseWire(counts['outstandingPaise'], allowZero: true)) {
      throw const DomainException('RESTORE_MISMATCH', 'Restored balance verification failed.');
    }

    final deviceId = await repo.getOrCreateDeviceId();

    await db.transaction(() async {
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
              displayName: shopMap['displayName'] as String,
              ownerName: Value(shopMap['ownerName'] as String?),
              bindingState: Value(shopMap['bindingState'] as String? ?? 'local_only'),
              zone: Value(shopMap['zone'] as String? ?? kShopTimezone),
              currency: Value(shopMap['currency'] as String? ?? 'INR'),
              profileVersion: Value(shopMap['profileVersion'] as int? ?? 1),
              createdUtc: DateTime.parse(shopMap['createdUtc'] as String),
            ),
          );

      await db.into(db.syncStates).insert(
            SyncStatesCompanion.insert(
              shopId: shopId,
              deviceId: deviceId,
              generation: Value(syncMeta['generation'] as int? ?? 1),
              nextLocalSeq: Value(syncMeta['nextLocalSeq'] as int? ?? 1),
              cursor: Value(syncMeta['cursor'] as int? ?? 0),
              serverHeadRevision: Value(syncMeta['baseRevision'] as int? ?? 0),
              reconciliationState: Value(
                (shopMap['bindingState'] == 'bound') ? 'needs_review' : 'clean',
              ),
            ),
          );

      for (final c in custList) {
        await db.into(db.customers).insert(
              CustomersCompanion.insert(
                shopId: shopId,
                customerId: c['customerId'] as String,
                name: c['name'] as String,
                normalizedName: c['normalizedName'] as String,
                phone: Value(c['phone'] as String?),
                hint: Value(c['hint'] as String?),
                limitPaise: Value(c['limitPaise'] != null ? parsePaiseWire(c['limitPaise']) : null),
                localRef: c['localRef'] as String,
                version: Value(c['version'] as int? ?? 1),
                createdUtc: DateTime.parse(c['createdUtc'] as String),
                lastRecordedUtc: DateTime.parse(c['lastRecordedUtc'] as String),
              ),
            );
      }

      for (final e in evList) {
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
                syncState: Value(e['syncState'] as String? ?? 'pending'),
              ),
            );
      }

      for (final o in outboxList) {
        await db.into(db.outbox).insert(
              OutboxCompanion.insert(
                shopId: shopId,
                opId: o['opId'] as String,
                localSeq: o['localSeq'] as int,
                generation: o['generation'] as int,
                payloadJson: o['payloadJson'] as String,
                status: Value(o['status'] as String? ?? 'pending'),
              ),
            );
      }

      for (final r in rulesList) {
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

    return (
      shopId: shopId,
      shopName: shopMap['displayName'] as String,
      customers: custList.length,
      events: evList.length,
      outstandingPaise: stagedOutstanding,
    );
  }
}
