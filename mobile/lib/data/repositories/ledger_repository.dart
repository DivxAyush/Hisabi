import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../core/canonical.dart';
import '../../core/dates.dart';
import '../../core/errors.dart';
import '../../core/money.dart';
import '../../core/phone.dart';
import '../../domain/ledger_engine.dart';
import '../../domain/models.dart';
import '../local/database.dart';

class LedgerRepository {
  LedgerRepository(this.db, this.clock);

  final HisabiDatabase db;
  final ShopClock clock;
  static const Uuid _uuid = Uuid();

  Future<String> getOrCreateInstallationId() async {
    final row = await (db.select(db.localPreferences)
          ..where((t) => t.prefKey.equals('installation_id')))
        .getSingleOrNull();
    if (row != null) return row.prefValue;
    final id = 'inst_${_uuid.v4().replaceAll('-', '')}';
    await db.into(db.localPreferences).insertOnConflictUpdate(
          LocalPreferencesCompanion.insert(prefKey: 'installation_id', prefValue: id),
        );
    return id;
  }

  Future<String> getOrCreateDeviceId() async {
    final row = await (db.select(db.localPreferences)
          ..where((t) => t.prefKey.equals('device_id')))
        .getSingleOrNull();
    if (row != null) return row.prefValue;
    final id = 'dev_${_uuid.v4().replaceAll('-', '')}';
    await db.into(db.localPreferences).insertOnConflictUpdate(
          LocalPreferencesCompanion.insert(prefKey: 'device_id', prefValue: id),
        );
    return id;
  }

  Future<ShopModel?> getActiveShop() async {
    final rows = await db.select(db.shops).get();
    if (rows.isEmpty) return null;
    return _mapShop(rows.first);
  }

  Stream<ShopModel?> watchActiveShop() {
    return db.select(db.shops).watch().map((rows) => rows.isEmpty ? null : _mapShop(rows.first));
  }

  ShopModel _mapShop(Shop s) => ShopModel(
        shopId: s.shopId,
        displayName: s.displayName,
        ownerName: s.ownerName,
        bindingState: s.bindingState,
        zone: s.zone,
        currency: s.currency,
        profileVersion: s.profileVersion,
        createdUtc: s.createdUtc,
      );

  Future<ShopModel> createShopOffline({
    required String displayName,
    String? ownerName,
    String? explicitShopId,
  }) async {
    final cleanName = validateSafeText(displayName, 80, 'Shop name');
    final cleanOwner =
        (ownerName != null && ownerName.trim().isNotEmpty) ? validateSafeText(ownerName, 60, 'Owner name') : null;

    final deviceId = await getOrCreateDeviceId();
    await getOrCreateInstallationId();

    return db.transaction(() async {
      final existing = await db.select(db.shops).get();
      if (existing.isNotEmpty) {
        return _mapShop(existing.first);
      }

      final now = clock.nowUtc();
      final shopId = explicitShopId ?? 'shop_${_uuid.v4().replaceAll('-', '').substring(0, 16)}';

      await db.into(db.shops).insert(
            ShopsCompanion.insert(
              shopId: shopId,
              displayName: cleanName,
              ownerName: Value(cleanOwner),
              bindingState: const Value('local_only'),
              zone: const Value(kShopTimezone),
              currency: const Value('INR'),
              profileVersion: const Value(1),
              createdUtc: now,
            ),
          );

      await db.into(db.syncStates).insert(
            SyncStatesCompanion.insert(
              shopId: shopId,
              deviceId: deviceId,
              generation: const Value(1),
              nextLocalSeq: const Value(1),
              cursor: const Value(0),
              serverHeadRevision: const Value(0),
              lastLocalCommitUtc: Value(now),
            ),
          );

      await db.into(db.reminderRules).insert(
            ReminderRulesCompanion.insert(
              shopId: shopId,
              scopeKey: 'shop',
              enabled: const Value(false),
              timeMinutes: const Value(540),
              firstDays: const Value(8),
              overdueDays: const Value(16),
              criticalDays: const Value(31),
              privateNotification: const Value(true),
            ),
          );

      await db.into(db.localPreferences).insertOnConflictUpdate(
            LocalPreferencesCompanion.insert(
              prefKey: 'shop_created_marker',
              prefValue: shopId,
            ),
          );

      return ShopModel(
        shopId: shopId,
        displayName: cleanName,
        ownerName: cleanOwner,
        bindingState: 'local_only',
        zone: kShopTimezone,
        currency: 'INR',
        profileVersion: 1,
        createdUtc: now,
      );
    });
  }

  Future<void> updateShopProfile({
    required String shopId,
    required String displayName,
    String? ownerName,
    String? opId,
  }) async {
    final cleanName = validateSafeText(displayName, 80, 'Shop name');
    final cleanOwner =
        (ownerName != null && ownerName.trim().isNotEmpty) ? validateSafeText(ownerName, 60, 'Owner name') : null;
    final resolvedOpId = opId ?? 'op_${_uuid.v4().replaceAll('-', '')}';

    await db.transaction(() async {
      final shop = await (db.select(db.shops)..where((t) => t.shopId.equals(shopId))).getSingle();
      final now = clock.nowUtc();
      await (db.update(db.shops)..where((t) => t.shopId.equals(shopId))).write(
        ShopsCompanion(
          displayName: Value(cleanName),
          ownerName: Value(cleanOwner),
          profileVersion: Value(shop.profileVersion + 1),
        ),
      );
      await _enqueueOperationInTx(
        shopId: shopId,
        opId: resolvedOpId,
        type: 'shop.profile.update',
        baseCustomerVersion: 0,
        recordedAt: now,
        body: {
          'displayName': cleanName,
          if (cleanOwner != null) 'ownerName': cleanOwner,
        },
      );
    });
  }

  Future<List<CustomerSummaryView>> findDuplicateCandidates({
    required String shopId,
    required String name,
    String? phone,
  }) async {
    final normName = normalizeSearchText(name);
    final normPhone = normalizeOptionalPhone(phone);
    final all = await getCustomerSummaries(shopId);
    return all.where((s) {
      final nameMatch = normName.isNotEmpty && s.customer.normalizedName == normName;
      final phoneMatch = normPhone != null && s.customer.phone == normPhone;
      return nameMatch || phoneMatch;
    }).toList(growable: false);
  }

  Future<CustomerModel> createCustomer({
    required String shopId,
    required String name,
    String? hint,
    String? phone,
    int? limitPaise,
    int? openingPaise,
    String? openingDay,
    String? openingNote,
    String? opId,
    String? explicitCustomerId,
  }) async {
    final cleanName = validateSafeText(name, 80, 'Customer name');
    final cleanHint = (hint != null && hint.trim().isNotEmpty) ? validateSafeText(hint, 60, 'Hint') : null;
    final cleanPhone = normalizeOptionalPhone(phone);
    final cleanNote = (openingNote != null && openingNote.trim().isNotEmpty)
        ? validateMultilineNote(openingNote)
        : null;
    final today = clock.todayShopDay();
    if (openingPaise != null) {
      if (openingPaise <= 0 || openingPaise > kMaxEntryPaise) {
        throw const DomainException('INVALID_AMOUNT', 'Invalid opening balance.');
      }
      validateBusinessDay(openingDay ?? today, maxShopDayStr: today);
    }

    final resolvedOpId = opId ?? 'op_${_uuid.v4().replaceAll('-', '')}';
    final customerId = explicitCustomerId ?? 'cust_${_uuid.v4().replaceAll('-', '').substring(0, 16)}';

    return db.transaction(() async {
      final existingOp = await (db.select(db.operations)
            ..where((t) => t.shopId.equals(shopId) & t.opId.equals(resolvedOpId)))
          .getSingleOrNull();
      if (existingOp != null) {
        final existingCust = await (db.select(db.customers)
              ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
            .getSingleOrNull();
        if (existingCust != null) return _mapCustomer(existingCust);
      }

      final countRows = await (db.select(db.customers)..where((t) => t.shopId.equals(shopId))).get();
      final localRef = '#${(countRows.length + 1).toString().padLeft(3, '0')}';
      final now = clock.nowUtc();
      final normName = normalizeSearchText(cleanName);

      await db.into(db.customers).insert(
            CustomersCompanion.insert(
              shopId: shopId,
              customerId: customerId,
              name: cleanName,
              normalizedName: normName,
              phone: Value(cleanPhone),
              hint: Value(cleanHint),
              limitPaise: Value(limitPaise),
              localRef: localRef,
              version: const Value(1),
              createdUtc: now,
              lastRecordedUtc: now,
            ),
          );

      final sync = await _getSyncStateInTx(shopId);
      final seq = sync.nextLocalSeq;
      final gen = sync.generation;

      Map<String, Object?>? openingBody;
      if (openingPaise != null) {
        final openEntryId = 'ent_${_uuid.v4().replaceAll('-', '').substring(0, 16)}';
        final effDay = openingDay ?? today;
        final slot = makePostingSlot(gen, seq, 0, openEntryId);
        await db.into(db.ledgerEvents).insert(
              LedgerEventsCompanion.insert(
                shopId: shopId,
                entryId: openEntryId,
                opId: resolvedOpId,
                customerId: customerId,
                rootId: openEntryId,
                eventRole: 'original',
                kind: 'opening',
                amountPaise: openingPaise,
                businessDay: effDay,
                originalSlot: slot,
                note: Value(cleanNote),
                createdUtc: now,
              ),
            );
        await _rebuildCustomerProjectionsInTx(shopId, customerId, now);
        await _rebuildDailyTotalsInTx(shopId);
        openingBody = {
          'entryId': openEntryId,
          'amountPaise': openingPaise.toString(),
          'businessDay': effDay,
          if (cleanNote != null) 'note': cleanNote,
        };
      } else {
        await db.into(db.customerBalances).insert(
              CustomerBalancesCompanion.insert(
                shopId: shopId,
                customerId: customerId,
                balancePaise: 0,
                status: 'new',
                lastActivity: now,
              ),
            );
      }

      await _enqueueOperationInTx(
        shopId: shopId,
        opId: resolvedOpId,
        type: 'customer.create',
        baseCustomerVersion: 0,
        recordedAt: now,
        body: {
          'customerId': customerId,
          'name': cleanName,
          'localRef': localRef,
          if (cleanHint != null) 'hint': cleanHint,
          if (cleanPhone != null) 'phone': cleanPhone,
          if (limitPaise != null) 'limitPaise': limitPaise.toString(),
          if (openingBody != null) 'openingEntry': openingBody,
        },
      );

      return CustomerModel(
        shopId: shopId,
        customerId: customerId,
        name: cleanName,
        normalizedName: normName,
        phone: cleanPhone,
        hint: cleanHint,
        limitPaise: limitPaise,
        localRef: localRef,
        version: 1,
        createdUtc: now,
        lastRecordedUtc: now,
      );
    });
  }

  Future<CustomerModel> updateCustomer({
    required String shopId,
    required String customerId,
    required String name,
    String? hint,
    String? phone,
    int? limitPaise,
    String? opId,
  }) async {
    final cleanName = validateSafeText(name, 80, 'Customer name');
    final cleanHint = (hint != null && hint.trim().isNotEmpty) ? validateSafeText(hint, 60, 'Hint') : null;
    final cleanPhone = normalizeOptionalPhone(phone);
    final resolvedOpId = opId ?? 'op_${_uuid.v4().replaceAll('-', '')}';

    return db.transaction(() async {
      final cust = await (db.select(db.customers)
            ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
          .getSingle();
      final now = clock.nowUtc();
      final nextVersion = cust.version + 1;
      final normName = normalizeSearchText(cleanName);

      await (db.update(db.customers)
            ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
          .write(
        CustomersCompanion(
          name: Value(cleanName),
          normalizedName: Value(normName),
          phone: Value(cleanPhone),
          hint: Value(cleanHint),
          limitPaise: Value(limitPaise),
          version: Value(nextVersion),
        ),
      );

      await _enqueueOperationInTx(
        shopId: shopId,
        opId: resolvedOpId,
        type: 'customer.update',
        baseCustomerVersion: cust.version,
        recordedAt: now,
        body: {
          'customerId': customerId,
          'name': cleanName,
          if (cleanHint != null) 'hint': cleanHint,
          if (cleanPhone != null) 'phone': cleanPhone,
          if (limitPaise != null) 'limitPaise': limitPaise.toString(),
        },
      );

      return CustomerModel(
        shopId: shopId,
        customerId: customerId,
        name: cleanName,
        normalizedName: normName,
        phone: cleanPhone,
        hint: cleanHint,
        limitPaise: limitPaise,
        localRef: cust.localRef,
        version: nextVersion,
        createdUtc: cust.createdUtc,
        lastRecordedUtc: cust.lastRecordedUtc,
      );
    });
  }

  Future<({EffectiveEntryModel entry, int newBalancePaise, String opId})> addLedgerEntry({
    required String shopId,
    required String customerId,
    required LedgerKind kind,
    required int amountPaise,
    required String businessDay,
    String? note,
    PaymentMode? mode,
    required String opId,
    String? explicitEntryId,
  }) async {
    if (kind == LedgerKind.opening) {
      throw const DomainException('VALIDATION_ERROR', 'Opening balance can only be added on creation.');
    }
    if (amountPaise <= 0 || amountPaise > kMaxEntryPaise) {
      throw const DomainException('INVALID_AMOUNT', 'Invalid entry amount.');
    }
    final today = clock.todayShopDay();
    validateBusinessDay(businessDay, maxShopDayStr: today);
    final cleanNote = (note != null && note.trim().isNotEmpty) ? validateMultilineNote(note) : null;

    return db.transaction(() async {
      // Idempotent guard on same opId (T05)
      final existingOp = await (db.select(db.operations)
            ..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
          .getSingleOrNull();
      if (existingOp != null) {
        final ev = await (db.select(db.effectiveEntries)
              ..where((t) => t.shopId.equals(shopId) & t.opId.equals(opId)))
            .getSingle();
        final bal = await (db.select(db.customerBalances)
              ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
            .getSingle();
        return (
          entry: _mapEffective(ev),
          newBalancePaise: bal.balancePaise,
          opId: opId,
        );
      }

      final cust = await (db.select(db.customers)
            ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
          .getSingle();
      final sync = await _getSyncStateInTx(shopId);
      final now = clock.nowUtc();
      final entryId = explicitEntryId ?? 'ent_${_uuid.v4().replaceAll('-', '').substring(0, 16)}';
      final slot = makePostingSlot(sync.generation, sync.nextLocalSeq, 0, entryId);

      // Insert tentatively inside transaction; replayCustomerLedger validates overpayment / historical negative!
      await db.into(db.ledgerEvents).insert(
            LedgerEventsCompanion.insert(
              shopId: shopId,
              entryId: entryId,
              opId: opId,
              customerId: customerId,
              rootId: entryId,
              eventRole: 'original',
              kind: kind == LedgerKind.credit ? 'credit' : 'payment',
              amountPaise: amountPaise,
              businessDay: businessDay,
              originalSlot: slot,
              note: Value(cleanNote),
              mode: Value(kind == LedgerKind.payment ? mode?.name : null),
              createdUtc: now,
            ),
          );

      final replay = await _rebuildCustomerProjectionsInTx(shopId, customerId, now);
      await _rebuildDailyTotalsInTx(shopId);

      // Clear cycle snooze if settled (Section 11)
      if (replay.balancePaise == 0) {
        await (db.update(db.reminderRules)
              ..where((t) => t.shopId.equals(shopId) & t.scopeKey.equals('customer:$customerId')))
            .write(const ReminderRulesCompanion(snoozeUntilDay: Value(null)));
      }

      await (db.update(db.customers)
            ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
          .write(
        CustomersCompanion(
          version: Value(cust.version + 1),
          lastRecordedUtc: Value(now),
        ),
      );

      await _enqueueOperationInTx(
        shopId: shopId,
        opId: opId,
        type: kind == LedgerKind.credit ? 'ledger.credit' : 'ledger.payment',
        baseCustomerVersion: cust.version,
        recordedAt: now,
        body: {
          'entryId': entryId,
          'customerId': customerId,
          'amountPaise': amountPaise.toString(),
          'businessDay': businessDay,
          if (cleanNote != null) 'note': cleanNote,
          if (kind == LedgerKind.payment && mode != null) 'mode': mode.name,
        },
      );

      final effRow = replay.effectiveEntries.firstWhere((e) => e.entryId == entryId);
      return (entry: effRow, newBalancePaise: replay.balancePaise, opId: opId);
    });
  }

  Future<int> reverseOrCorrectEntry({
    required String shopId,
    required String customerId,
    required String targetEntryId,
    required String reason,
    int? replacementAmountPaise,
    String? replacementNote,
    PaymentMode? replacementMode,
    bool isCorrection = false,
    String? opId,
  }) async {
    final cleanReason = validateSafeText(reason, 120, 'Reason');
    if (isCorrection && (replacementAmountPaise == null || replacementAmountPaise <= 0)) {
      throw const DomainException('INVALID_AMOUNT', 'Replacement amount must be positive.');
    }
    final cleanNote = (replacementNote != null && replacementNote.trim().isNotEmpty)
        ? validateMultilineNote(replacementNote)
        : null;
    final resolvedOpId = opId ?? 'op_${_uuid.v4().replaceAll('-', '')}';

    return db.transaction(() async {
      final cust = await (db.select(db.customers)
            ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
          .getSingle();
      final target = await (db.select(db.ledgerEvents)
            ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId) & t.entryId.equals(targetEntryId)))
          .getSingleOrNull();
      if (target == null) {
        throw const DomainException('NOT_FOUND', 'Target entry not found.');
      }
      if (target.eventRole == 'reversal') {
        throw const DomainException('VALIDATION_ERROR', 'Cannot reverse a reversal.');
      }
      final alreadyRev = await (db.select(db.ledgerEvents)
            ..where((t) => t.shopId.equals(shopId) & t.targetId.equals(targetEntryId) & t.eventRole.equals('reversal')))
          .getSingleOrNull();
      if (alreadyRev != null) {
        throw const DomainException('ALREADY_REVERSED', 'Entry is already reversed.');
      }

      final sync = await _getSyncStateInTx(shopId);
      final now = clock.nowUtc();
      final reversalId = 'rev_${_uuid.v4().replaceAll('-', '').substring(0, 16)}';

      await db.into(db.ledgerEvents).insert(
            LedgerEventsCompanion.insert(
              shopId: shopId,
              entryId: reversalId,
              opId: resolvedOpId,
              customerId: customerId,
              rootId: target.rootId,
              targetId: Value(target.entryId),
              eventRole: 'reversal',
              kind: target.kind,
              amountPaise: target.amountPaise,
              businessDay: target.businessDay,
              originalSlot: makePostingSlot(sync.generation, sync.nextLocalSeq, 0, reversalId),
              reason: Value(cleanReason),
              createdUtc: now,
            ),
          );

      String? replacementId;
      if (isCorrection) {
        replacementId = 'rep_${_uuid.v4().replaceAll('-', '').substring(0, 16)}';
        await db.into(db.ledgerEvents).insert(
              LedgerEventsCompanion.insert(
                shopId: shopId,
                entryId: replacementId,
                opId: resolvedOpId,
                customerId: customerId,
                rootId: target.rootId,
                targetId: Value(target.entryId),
                eventRole: 'replacement',
                kind: target.kind,
                amountPaise: replacementAmountPaise!,
                businessDay: target.businessDay,
                originalSlot: target.originalSlot,
                note: Value(cleanNote),
                mode: Value(target.kind == 'payment' ? (replacementMode?.name ?? target.mode) : null),
                reason: Value(cleanReason),
                createdUtc: now,
              ),
            );
      }

      final replay = await _rebuildCustomerProjectionsInTx(shopId, customerId, now);
      await _rebuildDailyTotalsInTx(shopId);

      await (db.update(db.customers)
            ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
          .write(
        CustomersCompanion(
          version: Value(cust.version + 1),
          lastRecordedUtc: Value(now),
        ),
      );

      await _enqueueOperationInTx(
        shopId: shopId,
        opId: resolvedOpId,
        type: isCorrection ? 'ledger.correct' : 'ledger.reverse',
        baseCustomerVersion: cust.version,
        recordedAt: now,
        body: {
          'customerId': customerId,
          'targetEntryId': targetEntryId,
          'reversalId': reversalId,
          'reason': cleanReason,
          if (isCorrection) 'replacementId': replacementId,
          if (isCorrection) 'amountPaise': replacementAmountPaise.toString(),
          if (isCorrection && cleanNote != null) 'note': cleanNote,
          if (isCorrection && target.kind == 'payment' && (replacementMode?.name ?? target.mode) != null)
            'mode': replacementMode?.name ?? target.mode,
        },
      );

      return replay.balancePaise;
    });
  }

  Future<void> updateShopReminderSettings(String shopId, ShopReminderSettingsModel settings) async {
    validateThresholds(settings.thresholds);
    await db.transaction(() async {
      final now = clock.nowUtc();
      await db.into(db.reminderRules).insertOnConflictUpdate(
            ReminderRulesCompanion.insert(
              shopId: shopId,
              scopeKey: 'shop',
              enabled: Value(settings.enabled),
              timeMinutes: Value(settings.timeMinutes),
              firstDays: Value(settings.firstDays),
              overdueDays: Value(settings.overdueDays),
              criticalDays: Value(settings.criticalDays),
              privateNotification: Value(settings.privateNotification),
              preferenceVersion: Value(settings.version + 1),
            ),
          );
      await _enqueueOperationInTx(
        shopId: shopId,
        opId: 'op_${_uuid.v4().replaceAll('-', '')}',
        type: 'shop.reminders.update',
        baseCustomerVersion: 0,
        recordedAt: now,
        body: {
          'enabled': settings.enabled,
          'timeMinutes': settings.timeMinutes,
          'firstDays': settings.firstDays,
          'overdueDays': settings.overdueDays,
          'criticalDays': settings.criticalDays,
          'privateNotification': settings.privateNotification,
        },
      );
    });
  }

  Future<void> updateCustomerReminderRule({
    required String shopId,
    required String customerId,
    required bool muted,
    String? snoozeUntilDay,
  }) async {
    await db.transaction(() async {
      final now = clock.nowUtc();
      await db.into(db.reminderRules).insertOnConflictUpdate(
            ReminderRulesCompanion.insert(
              shopId: shopId,
              scopeKey: 'customer:$customerId',
              customerId: Value(customerId),
              muted: Value(muted),
              snoozeUntilDay: Value(snoozeUntilDay),
            ),
          );
      await _enqueueOperationInTx(
        shopId: shopId,
        opId: 'op_${_uuid.v4().replaceAll('-', '')}',
        type: 'customer.reminder.update',
        baseCustomerVersion: 0,
        recordedAt: now,
        body: {
          'customerId': customerId,
          'muted': muted,
          'snoozeUntilDay': snoozeUntilDay,
        },
      );
    });
  }

  Future<ShopReminderSettingsModel> getShopReminderSettings(String shopId) async {
    final row = await (db.select(db.reminderRules)
          ..where((t) => t.shopId.equals(shopId) & t.scopeKey.equals('shop')))
        .getSingleOrNull();
    if (row == null) return const ShopReminderSettingsModel();
    return ShopReminderSettingsModel(
      enabled: row.enabled,
      timeMinutes: row.timeMinutes,
      firstDays: row.firstDays,
      overdueDays: row.overdueDays,
      criticalDays: row.criticalDays,
      privateNotification: row.privateNotification,
      version: row.preferenceVersion,
    );
  }

  Future<List<CustomerSummaryView>> getCustomerSummaries(String shopId) async {
    final today = clock.todayShopDay();
    final settings = await getShopReminderSettings(shopId);
    final custRows = await (db.select(db.customers)
          ..where((t) => t.shopId.equals(shopId))
          ..orderBy([(t) => OrderingTerm.desc(t.lastRecordedUtc)]))
        .get();
    final balRows = await (db.select(db.customerBalances)..where((t) => t.shopId.equals(shopId))).get();
    final lotRows = await (db.select(db.openLots)
          ..where((t) => t.shopId.equals(shopId))
          ..orderBy([(t) => OrderingTerm.asc(t.businessDay), (t) => OrderingTerm.asc(t.originalSlot)]))
        .get();
    final ruleRows = await (db.select(db.reminderRules)
          ..where((t) => t.shopId.equals(shopId) & t.customerId.isNotNull()))
        .get();

    final balMap = {for (final b in balRows) b.customerId: b};
    final lotsMap = <String, List<OpenLotModel>>{};
    for (final l in lotRows) {
      lotsMap.putIfAbsent(l.customerId, () => []).add(
            OpenLotModel(
              sourceEntryId: l.sourceEntryId,
              rootId: l.rootId,
              businessDay: l.businessDay,
              originalSlot: l.originalSlot,
              originalPaise: l.originalPaise,
              remainingPaise: l.remainingPaise,
            ),
          );
    }
    final ruleMap = {for (final r in ruleRows) r.customerId!: r};

    return custRows.map((c) {
      final b = balMap[c.customerId];
      final bal = b?.balancePaise ?? 0;
      final hasHist = b != null && b.status != 'new';
      final oldest = b?.oldestDay;
      final age = oldest != null ? daysBetween(oldest, today) : null;
      final bucket = classifyBucket(bal, hasHist, age, settings.thresholds);
      final r = ruleMap[c.customerId];
      final muted = r?.muted ?? false;
      final snooze = r?.snoozeUntilDay;
      final dueToday = bal > 0 &&
          age != null &&
          age >= settings.firstDays &&
          !muted &&
          (snooze == null || snooze.compareTo(today) <= 0);

      return CustomerSummaryView(
        customer: _mapCustomer(c),
        balancePaise: bal,
        oldestUnpaidDay: oldest,
        ageDays: age,
        bucket: bucket,
        hasAnyHistory: hasHist,
        openLots: lotsMap[c.customerId] ?? const [],
        muted: muted,
        snoozeUntilDay: snooze,
        isDueToday: dueToday,
      );
    }).toList(growable: false);
  }

  Future<LiveSnapshotModel> getLiveSnapshot(String shopId) async {
    final today = clock.todayShopDay();
    final settings = await getShopReminderSettings(shopId);
    final custRows = await (db.select(db.customers)..where((t) => t.shopId.equals(shopId))).get();
    final evRows = await (db.select(db.ledgerEvents)..where((t) => t.shopId.equals(shopId))).get();
    final ruleRows = await (db.select(db.reminderRules)
          ..where((t) => t.shopId.equals(shopId) & t.customerId.isNotNull()))
        .get();

    final eventsByCust = <String, List<LedgerEventModel>>{};
    for (final e in evRows) {
      eventsByCust.putIfAbsent(e.customerId, () => []).add(_mapEvent(e));
    }
    final rulesMap = {
      for (final r in ruleRows) r.customerId!: (muted: r.muted, snoozeUntilDay: r.snoozeUntilDay),
    };

    return computeShopLiveSnapshot(
      customers: custRows.map(_mapCustomer).toList(growable: false),
      eventsByCustomer: eventsByCust,
      reminderRulesByCustomer: rulesMap,
      asOfDay: today,
      thresholds: settings.thresholds,
    );
  }

  Future<PeriodSummaryModel> getPeriodSummary(String shopId, String fromDay, String throughDay) async {
    final evRows = await (db.select(db.ledgerEvents)..where((t) => t.shopId.equals(shopId))).get();
    final byCust = <String, List<LedgerEventModel>>{};
    for (final e in evRows) {
      byCust.putIfAbsent(e.customerId, () => []).add(_mapEvent(e));
    }
    return computeShopPeriodSummary(byCust, fromDay, throughDay);
  }

  Future<List<EffectiveEntryModel>> getCustomerEffectiveEntries(String shopId, String customerId) async {
    final rows = await (db.select(db.effectiveEntries)
          ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId))
          ..orderBy([(t) => OrderingTerm.desc(t.businessDay), (t) => OrderingTerm.desc(t.originalSlot)]))
        .get();
    return rows.map(_mapEffective).toList(growable: false);
  }

  Future<List<EffectiveEntryModel>> getShopEffectiveEntries(
    String shopId, {
    String? fromDay,
    String? throughDay,
    LedgerKind? kind,
    PaymentMode? mode,
    String? customerId,
    int limit = 200,
  }) async {
    final query = db.select(db.effectiveEntries)..where((t) => t.shopId.equals(shopId));
    if (fromDay != null) query.where((t) => t.businessDay.isBiggerOrEqualValue(fromDay));
    if (throughDay != null) query.where((t) => t.businessDay.isSmallerOrEqualValue(throughDay));
    if (kind != null) query.where((t) => t.currentKind.equals(kind.name));
    if (mode != null) query.where((t) => t.mode.equals(mode.name));
    if (customerId != null) query.where((t) => t.customerId.equals(customerId));
    query
      ..orderBy([(t) => OrderingTerm.desc(t.businessDay), (t) => OrderingTerm.desc(t.originalSlot)])
      ..limit(limit);
    final rows = await query.get();
    return rows.map(_mapEffective).toList(growable: false);
  }

  Future<List<LedgerEventModel>> getEntryAuditChain(String shopId, String entryId) async {
    final target = await (db.select(db.ledgerEvents)
          ..where((t) => t.shopId.equals(shopId) & t.entryId.equals(entryId)))
        .getSingleOrNull();
    if (target == null) return const [];
    final rows = await (db.select(db.ledgerEvents)
          ..where((t) => t.shopId.equals(shopId) & t.rootId.equals(target.rootId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdUtc)]))
        .get();
    return rows.map(_mapEvent).toList(growable: false);
  }

  Future<List<AllocationModel>> getPaymentAllocations(String shopId, String paymentId) async {
    final rows = await (db.select(db.allocations)
          ..where((t) => t.shopId.equals(shopId) & t.paymentId.equals(paymentId))
          ..orderBy([(t) => OrderingTerm.asc(t.rowId)]))
        .get();
    return rows
        .map((r) => AllocationModel(
              paymentId: r.paymentId,
              sourceEntryId: r.sourceEntryId,
              appliedPaise: r.appliedPaise,
            ))
        .toList(growable: false);
  }

  /// Repairs derived balance/lot/daily projections strictly from immutable ledgerEvents (T24).
  Future<bool> repairDerivedProjectionsIfNeeded(String shopId) async {
    return db.transaction(() async {
      final now = clock.nowUtc();
      final custRows = await (db.select(db.customers)..where((t) => t.shopId.equals(shopId))).get();
      var repaired = false;
      for (final c in custRows) {
        final storedBal = await (db.select(db.customerBalances)
              ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(c.customerId)))
            .getSingleOrNull();
        final events = await (db.select(db.ledgerEvents)
              ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(c.customerId)))
            .get();
        final replay = replayCustomerLedger(
          events.map(_mapEvent).toList(growable: false),
          clock.todayShopDay(),
        );
        if (storedBal == null || storedBal.balancePaise != replay.balancePaise) {
          await _rebuildCustomerProjectionsInTx(shopId, c.customerId, now);
          repaired = true;
        }
      }
      if (repaired) {
        await _rebuildDailyTotalsInTx(shopId);
      }
      return repaired;
    });
  }

  Future<SyncState> _getSyncStateInTx(String shopId) async {
    return (db.select(db.syncStates)..where((t) => t.shopId.equals(shopId))).getSingle();
  }

  Future<void> _enqueueOperationInTx({
    required String shopId,
    required String opId,
    required String type,
    required int baseCustomerVersion,
    required DateTime recordedAt,
    required Map<String, Object?> body,
  }) async {
    final sync = await _getSyncStateInTx(shopId);
    final seq = sync.nextLocalSeq;
    final gen = sync.generation;
    final hash = computeOperationHash(
      shopId: shopId,
      opId: opId,
      writerGeneration: gen,
      localSeq: seq,
      type: type,
      baseCustomerVersion: baseCustomerVersion,
      recordedAtUtc: recordedAt,
      body: body,
    );

    await db.into(db.operations).insert(
          OperationsCompanion.insert(
            shopId: shopId,
            opId: opId,
            deviceId: sync.deviceId,
            generation: gen,
            localSeq: seq,
            type: type,
            payloadHash: hash,
            recordedUtc: recordedAt,
            state: 'pending',
          ),
        );

    final payload = {
      'opId': opId,
      'localSeq': seq,
      'type': type,
      'schemaVersion': 1,
      'baseCustomerVersion': baseCustomerVersion,
      'recordedAt': recordedAt.toUtc().toIso8601String(),
      'body': body,
    };

    await db.into(db.outbox).insert(
          OutboxCompanion.insert(
            shopId: shopId,
            opId: opId,
            localSeq: seq,
            generation: gen,
            payloadJson: jsonEncode(payload),
            status: const Value('pending'),
          ),
        );

    await (db.update(db.syncStates)..where((t) => t.shopId.equals(shopId))).write(
      SyncStatesCompanion(
        nextLocalSeq: Value(seq + 1),
        lastLocalCommitUtc: Value(recordedAt),
      ),
    );
  }

  Future<CustomerReplayResult> _rebuildCustomerProjectionsInTx(
    String shopId,
    String customerId,
    DateTime now,
  ) async {
    final settings = await getShopReminderSettings(shopId);
    final evRows = await (db.select(db.ledgerEvents)
          ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
        .get();
    final replay = replayCustomerLedger(
      evRows.map(_mapEvent).toList(growable: false),
      clock.todayShopDay(),
      thresholds: settings.thresholds,
    );

    await (db.delete(db.effectiveEntries)
          ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
        .go();
    for (final e in replay.effectiveEntries) {
      await db.into(db.effectiveEntries).insert(
            EffectiveEntriesCompanion.insert(
              shopId: shopId,
              rootId: e.rootId,
              activeEntryId: e.entryId,
              customerId: customerId,
              businessDay: e.businessDay,
              originalSlot: e.originalSlot,
              currentKind: e.kind.name,
              amountPaise: e.amountPaise,
              runningAfterPaise: e.runningAfterPaise,
              cycleId: Value(e.cycleId),
              note: Value(e.note),
              mode: Value(e.mode?.name),
              createdUtc: e.createdUtc,
              opId: e.opId,
              syncState: Value(e.syncState),
            ),
          );
    }

    await (db.delete(db.openLots)
          ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
        .go();
    for (final l in replay.openLots) {
      await db.into(db.openLots).insert(
            OpenLotsCompanion.insert(
              shopId: shopId,
              sourceEntryId: l.sourceEntryId,
              customerId: customerId,
              rootId: l.rootId,
              businessDay: l.businessDay,
              originalSlot: l.originalSlot,
              originalPaise: l.originalPaise,
              remainingPaise: l.remainingPaise,
            ),
          );
    }

    await (db.delete(db.allocations)
          ..where((t) => t.shopId.equals(shopId) & t.customerId.equals(customerId)))
        .go();
    for (final a in replay.allocations) {
      await db.into(db.allocations).insert(
            AllocationsCompanion.insert(
              shopId: shopId,
              paymentId: a.paymentId,
              sourceEntryId: a.sourceEntryId,
              customerId: customerId,
              appliedPaise: a.appliedPaise,
            ),
          );
    }

    await db.into(db.customerBalances).insertOnConflictUpdate(
          CustomerBalancesCompanion.insert(
            shopId: shopId,
            customerId: customerId,
            balancePaise: replay.balancePaise,
            oldestDay: Value(replay.oldestUnpaidDay),
            status: replay.balancePaise == 0 ? (replay.hasAnyHistory ? 'settled' : 'new') : 'open',
            cycleId: Value(replay.currentCycleId),
            lastActivity: now,
          ),
        );

    return replay;
  }

  Future<void> _rebuildDailyTotalsInTx(String shopId) async {
    final effRows = await (db.select(db.effectiveEntries)..where((t) => t.shopId.equals(shopId))).get();
    final byDay = <String, ({int open, int cr, int pd, int crCnt, int pdCnt})>{};
    for (final e in effRows) {
      final prev = byDay[e.businessDay] ?? (open: 0, cr: 0, pd: 0, crCnt: 0, pdCnt: 0);
      if (e.currentKind == 'opening') {
        byDay[e.businessDay] = (
          open: prev.open + e.amountPaise,
          cr: prev.cr,
          pd: prev.pd,
          crCnt: prev.crCnt,
          pdCnt: prev.pdCnt,
        );
      } else if (e.currentKind == 'credit') {
        byDay[e.businessDay] = (
          open: prev.open,
          cr: prev.cr + e.amountPaise,
          pd: prev.pd,
          crCnt: prev.crCnt + 1,
          pdCnt: prev.pdCnt,
        );
      } else if (e.currentKind == 'payment') {
        byDay[e.businessDay] = (
          open: prev.open,
          cr: prev.cr,
          pd: prev.pd + e.amountPaise,
          crCnt: prev.crCnt,
          pdCnt: prev.pdCnt + 1,
        );
      }
    }

    await (db.delete(db.dailyTotals)..where((t) => t.shopId.equals(shopId))).go();
    for (final entry in byDay.entries) {
      await db.into(db.dailyTotals).insert(
            DailyTotalsCompanion.insert(
              shopId: shopId,
              day: entry.key,
              introducedOpeningPaise: Value(entry.value.open),
              creditPaise: Value(entry.value.cr),
              paidPaise: Value(entry.value.pd),
              creditCount: Value(entry.value.crCnt),
              paidCount: Value(entry.value.pdCnt),
            ),
          );
    }
  }

  CustomerModel _mapCustomer(Customer c) => CustomerModel(
        shopId: c.shopId,
        customerId: c.customerId,
        name: c.name,
        normalizedName: c.normalizedName,
        phone: c.phone,
        hint: c.hint,
        limitPaise: c.limitPaise,
        localRef: c.localRef,
        version: c.version,
        createdUtc: c.createdUtc,
        lastRecordedUtc: c.lastRecordedUtc,
      );

  LedgerEventModel _mapEvent(LedgerEvent e) => LedgerEventModel(
        shopId: e.shopId,
        entryId: e.entryId,
        opId: e.opId,
        customerId: e.customerId,
        rootId: e.rootId,
        targetId: e.targetId,
        eventRole: EventRole.values.byName(e.eventRole),
        kind: LedgerKind.values.byName(e.kind),
        amountPaise: e.amountPaise,
        businessDay: e.businessDay,
        originalSlot: e.originalSlot,
        note: e.note,
        mode: e.mode != null ? PaymentMode.values.byName(e.mode!) : null,
        reason: e.reason,
        actorId: e.actorId,
        createdUtc: e.createdUtc,
        syncState: e.syncState,
      );

  EffectiveEntryModel _mapEffective(EffectiveEntry e) => EffectiveEntryModel(
        entryId: e.activeEntryId,
        rootId: e.rootId,
        customerId: e.customerId,
        kind: LedgerKind.values.byName(e.currentKind),
        amountPaise: e.amountPaise,
        businessDay: e.businessDay,
        originalSlot: e.originalSlot,
        note: e.note,
        mode: e.mode != null ? PaymentMode.values.byName(e.mode!) : null,
        createdUtc: e.createdUtc,
        opId: e.opId,
        runningAfterPaise: e.runningAfterPaise,
        cycleId: e.cycleId,
        syncState: e.syncState,
      );
}
