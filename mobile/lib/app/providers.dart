import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/app_env.dart';
import '../core/dates.dart';
import '../data/local/database.dart';
import '../data/remote/api_client.dart';
import '../data/repositories/ledger_repository.dart';
import '../data/sync/sync_engine.dart';
import '../domain/models.dart';
import '../services/export/export_service.dart';
import '../services/notifications/notification_service.dart';
import '../services/restore/portable_backup_service.dart';
import '../services/secure_storage/security_service.dart';
import 'l10n.dart';

final appEnvProvider = Provider<AppEnv>(
  (ref) => const AppEnv(
    apiBaseUrl: 'http://10.0.2.2:4000/api/v1',
    appEnv: 'development',
    apiTimeoutMs: 15000,
  ),
);

final clockProvider = Provider<ShopClock>((ref) => SystemShopClock());

final databaseProvider = Provider<HisabiDatabase>((ref) {
  throw UnimplementedError('databaseProvider must be overridden at app startup');
});

final securityServiceProvider = Provider<SecurityService>((ref) {
  return SecurityService(FlutterKeyValueSecretStore());
});

final ledgerRepositoryProvider = Provider<LedgerRepository>((ref) {
  return LedgerRepository(ref.watch(databaseProvider), ref.watch(clockProvider));
});

final apiClientProvider = Provider<HisabiApiClient>((ref) {
  final env = ref.watch(appEnvProvider);
  final sec = ref.watch(securityServiceProvider);
  return HisabiApiClient(
    baseUrl: env.apiBaseUrl,
    timeoutMs: env.apiTimeoutMs,
    tokenStore: SecureTokenStore(sec.store),
  );
});

final syncEngineProvider = Provider<SyncEngine>((ref) {
  return SyncEngine(
    db: ref.watch(databaseProvider),
    repo: ref.watch(ledgerRepositoryProvider),
    api: ref.watch(apiClientProvider),
    clock: ref.watch(clockProvider),
  );
});

final portableBackupServiceProvider = Provider<PortableBackupService>((ref) {
  return PortableBackupService(
    ref.watch(databaseProvider),
    ref.watch(ledgerRepositoryProvider),
    ref.watch(clockProvider),
  );
});

final exportServiceProvider = Provider<ExportService>((ref) => ExportService());

final notificationServiceProvider = Provider<HisabiNotificationService>((ref) {
  return HisabiNotificationService(ref.watch(databaseProvider));
});

/// Incremented after local mutations / sync / restore to trigger clean UI refreshes.
class DataRevisionNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state += 1;
}

final dataRevisionProvider = NotifierProvider<DataRevisionNotifier, int>(
  DataRevisionNotifier.new,
);

class LocaleNotifier extends Notifier<AppLocale> {
  @override
  AppLocale build() {
    _loadSaved();
    return AppLocale.romanHindi;
  }

  Future<void> _loadSaved() async {
    try {
      final db = ref.read(databaseProvider);
      final row = await (db.select(db.localPreferences)
            ..where((t) => t.prefKey.equals('locale')))
          .getSingleOrNull();
      if (row != null) {
        final match = AppLocale.values.where((l) => l.name == row.prefValue).firstOrNull;
        if (match != null) state = match;
      }
    } catch (_) {}
  }

  Future<void> setLocale(AppLocale locale) async {
    state = locale;
    try {
      final db = ref.read(databaseProvider);
      await db.into(db.localPreferences).insertOnConflictUpdate(
            LocalPreferencesCompanion.insert(prefKey: 'locale', prefValue: locale.name),
          );
    } catch (_) {}
  }
}

final localeProvider = NotifierProvider<LocaleNotifier, AppLocale>(LocaleNotifier.new);

final stringsProvider = Provider<HisabiStrings>((ref) {
  return HisabiStrings(ref.watch(localeProvider));
});

class HideBalancesNotifier extends Notifier<bool> {
  @override
  bool build() {
    _loadSaved();
    return false;
  }

  Future<void> _loadSaved() async {
    try {
      final db = ref.read(databaseProvider);
      final row = await (db.select(db.localPreferences)
            ..where((t) => t.prefKey.equals('hide_balances')))
          .getSingleOrNull();
      if (row != null) state = row.prefValue == 'true';
    } catch (_) {}
  }

  Future<void> toggle() async {
    state = !state;
    try {
      final db = ref.read(databaseProvider);
      await db.into(db.localPreferences).insertOnConflictUpdate(
            LocalPreferencesCompanion.insert(
              prefKey: 'hide_balances',
              prefValue: state ? 'true' : 'false',
            ),
          );
    } catch (_) {}
  }
}

final hideBalancesProvider = NotifierProvider<HideBalancesNotifier, bool>(
  HideBalancesNotifier.new,
);

class HapticsNotifier extends Notifier<bool> {
  @override
  bool build() => true;
  void setEnabled(bool v) => state = v;
}

final hapticsEnabledProvider = NotifierProvider<HapticsNotifier, bool>(HapticsNotifier.new);

class SyncUiNotifier extends Notifier<SyncLabelState> {
  @override
  SyncLabelState build() => SyncLabelState.phoneOnly;
  void setState(SyncLabelState s) => state = s;
}

final syncUiOverrideProvider = NotifierProvider<SyncUiNotifier, SyncLabelState>(SyncUiNotifier.new);

class LockController extends Notifier<bool> {
  @override
  bool build() => false;

  void lock() => state = true;
  void unlock() => state = false;
}

final appLockedProvider = NotifierProvider<LockController, bool>(LockController.new);

final activeShopProvider = StreamProvider<ShopModel?>((ref) {
  ref.watch(dataRevisionProvider);
  return ref.watch(ledgerRepositoryProvider).watchActiveShop();
});

final liveSnapshotProvider = FutureProvider<LiveSnapshotModel?>((ref) async {
  ref.watch(dataRevisionProvider);
  final shop = await ref.watch(activeShopProvider.future);
  if (shop == null) return null;
  return ref.watch(ledgerRepositoryProvider).getLiveSnapshot(shop.shopId);
});

final pendingOutboxCountProvider = FutureProvider<int>((ref) async {
  ref.watch(dataRevisionProvider);
  final shop = await ref.watch(activeShopProvider.future);
  if (shop == null) return 0;
  final db = ref.watch(databaseProvider);
  final rows = await (db.select(db.outbox)
        ..where((t) => t.shopId.equals(shop.shopId) & t.status.equals('pending')))
      .get();
  return rows.length;
});

final syncStatusSummaryProvider = FutureProvider<({SyncLabelState state, int pending, DateTime? lastAck, DateTime? lastCommit, DateTime? lastBackup, String reconciliation})>((ref) async {
  ref.watch(dataRevisionProvider);
  final shop = await ref.watch(activeShopProvider.future);
  if (shop == null) {
    return (
      state: SyncLabelState.phoneOnly,
      pending: 0,
      lastAck: null,
      lastCommit: null,
      lastBackup: null,
      reconciliation: 'clean',
    );
  }
  final db = ref.watch(databaseProvider);
  final sync = await (db.select(db.syncStates)..where((t) => t.shopId.equals(shop.shopId))).getSingleOrNull();
  final pending = await (db.select(db.outbox)
        ..where((t) => t.shopId.equals(shop.shopId) & t.status.equals('pending')))
      .get();
  final blocked = await (db.select(db.outbox)
        ..where((t) => t.shopId.equals(shop.shopId) & t.status.equals('blocked')))
      .get();

  SyncLabelState label;
  if (!shop.isBound) {
    label = SyncLabelState.phoneOnly;
  } else if (blocked.isNotEmpty || (sync?.reconciliationState ?? 'clean') != 'clean') {
    label = SyncLabelState.needsAttention;
  } else if (pending.isNotEmpty) {
    label = SyncLabelState.pendingChanges;
  } else {
    label = SyncLabelState.synced;
  }

  return (
    state: label,
    pending: pending.length,
    lastAck: sync?.lastAckUtc,
    lastCommit: sync?.lastLocalCommitUtc,
    lastBackup: sync?.lastVerifiedBackupUtc,
    reconciliation: sync?.reconciliationState ?? 'clean',
  );
});

Future<void> triggerBestEffortSync(WidgetRef ref, String shopId) async {
  final shop = await ref.read(ledgerRepositoryProvider).getActiveShop();
  if (shop == null || !shop.isBound) return;
  ref.read(syncUiOverrideProvider.notifier).setState(SyncLabelState.syncing);
  final res = await ref.read(syncEngineProvider).syncShop(shopId);
  ref.read(syncUiOverrideProvider.notifier).setState(res.state);
  ref.read(dataRevisionProvider.notifier).bump();
}
