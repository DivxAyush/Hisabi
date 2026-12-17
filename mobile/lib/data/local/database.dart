import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';

import 'tables.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [
    Shops,
    Customers,
    Operations,
    LedgerEvents,
    EffectiveEntries,
    OpenLots,
    Allocations,
    CustomerBalances,
    DailyTotals,
    Outbox,
    SyncStates,
    ReminderRules,
    NotificationSchedules,
    LocalPreferences,
    RestoreJournals,
  ],
)
class HisabiDatabase extends _$HisabiDatabase {
  HisabiDatabase(super.e);

  factory HisabiDatabase.inMemory() {
    return HisabiDatabase(
      NativeDatabase.memory(
        setup: (db) {
          db.execute('PRAGMA foreign_keys = ON;');
        },
      ),
    );
  }

  static Future<HisabiDatabase> openEncrypted(File file, String hexKey) async {
    final executor = NativeDatabase.createInBackground(
      file,
      setup: (db) {
        db.execute("PRAGMA key = \"x'$hexKey'\";");
        db.execute('PRAGMA cipher_compatibility = 4;');
        db.execute('PRAGMA foreign_keys = ON;');
        db.execute('PRAGMA journal_mode = WAL;');
        db.execute('PRAGMA synchronous = FULL;');
      },
    );

    final database = HisabiDatabase(executor);
    // Probe readable schema immediately to detect wrong key / corruption early (S01 / S27)
    await database.customSelect('SELECT count(*) AS c FROM sqlite_master;').get();
    return database;
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexes();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          // Incremental, non-destructive version-by-version migrations go here.
          await _createIndexes();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createIndexes() async {
    const statements = [
      'CREATE INDEX IF NOT EXISTS idx_customers_name ON customers(shop_id, normalized_name);',
      'CREATE INDEX IF NOT EXISTS idx_customers_phone ON customers(shop_id, phone);',
      'CREATE INDEX IF NOT EXISTS idx_customers_activity ON customers(shop_id, last_recorded_utc DESC);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_customers_ref ON customers(shop_id, local_ref);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_ops_seq ON operations(shop_id, generation, local_seq);',
      'CREATE INDEX IF NOT EXISTS idx_events_cust_day ON ledger_events(shop_id, customer_id, business_day, original_slot);',
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_events_single_rev ON ledger_events(shop_id, target_id) WHERE event_role = \'reversal\';',
      'CREATE INDEX IF NOT EXISTS idx_eff_cust_day ON effective_entries(shop_id, customer_id, business_day, original_slot);',
      'CREATE INDEX IF NOT EXISTS idx_eff_day_kind ON effective_entries(shop_id, business_day, current_kind);',
      'CREATE INDEX IF NOT EXISTS idx_bal_status ON customer_balances(shop_id, status, oldest_day);',
      'CREATE INDEX IF NOT EXISTS idx_outbox_status ON outbox(shop_id, status, local_seq);',
    ];
    for (final sql in statements) {
      await customStatement(sql);
    }
  }
}
