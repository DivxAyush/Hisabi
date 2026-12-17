import 'package:drift/drift.dart';

class Shops extends Table {
  TextColumn get shopId => text()();
  TextColumn get displayName => text()();
  TextColumn get ownerName => text().nullable()();
  TextColumn get bindingState => text().withDefault(const Constant('local_only'))();
  TextColumn get zone => text().withDefault(const Constant('Asia/Kolkata'))();
  TextColumn get currency => text().withDefault(const Constant('INR'))();
  IntColumn get profileVersion => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {shopId};
}

class Customers extends Table {
  TextColumn get shopId => text().references(Shops, #shopId, onDelete: KeyAction.restrict)();
  TextColumn get customerId => text()();
  TextColumn get name => text()();
  TextColumn get normalizedName => text()();
  TextColumn get phone => text().nullable()();
  TextColumn get hint => text().nullable()();
  IntColumn get limitPaise => integer().nullable()();
  TextColumn get localRef => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  DateTimeColumn get createdUtc => dateTime()();
  DateTimeColumn get lastRecordedUtc => dateTime()();

  @override
  Set<Column> get primaryKey => {shopId, customerId};
}

class Operations extends Table {
  TextColumn get shopId => text().references(Shops, #shopId, onDelete: KeyAction.restrict)();
  TextColumn get opId => text()();
  TextColumn get deviceId => text()();
  IntColumn get generation => integer()();
  IntColumn get localSeq => integer()();
  TextColumn get type => text()();
  IntColumn get schemaVersion => integer().withDefault(const Constant(1))();
  TextColumn get payloadHash => text()();
  DateTimeColumn get recordedUtc => dateTime()();
  IntColumn get serverRevision => integer().nullable()();
  TextColumn get state => text()(); // 'pending' | 'accepted' | 'blocked' | 'resolved'

  @override
  Set<Column> get primaryKey => {shopId, opId};
}

class LedgerEvents extends Table {
  TextColumn get shopId => text().references(Shops, #shopId, onDelete: KeyAction.restrict)();
  TextColumn get entryId => text()();
  TextColumn get opId => text()();
  TextColumn get customerId => text()();
  TextColumn get rootId => text()();
  TextColumn get targetId => text().nullable()();
  TextColumn get eventRole => text()(); // 'original' | 'reversal' | 'replacement'
  TextColumn get kind => text()(); // 'opening' | 'credit' | 'payment'
  IntColumn get amountPaise => integer()();
  TextColumn get businessDay => text()();
  TextColumn get originalSlot => text()();
  TextColumn get note => text().nullable()();
  TextColumn get mode => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get actorId => text().nullable()();
  DateTimeColumn get createdUtc => dateTime()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {shopId, entryId};
}

class EffectiveEntries extends Table {
  TextColumn get shopId => text()();
  TextColumn get rootId => text()();
  TextColumn get activeEntryId => text()();
  TextColumn get customerId => text()();
  TextColumn get businessDay => text()();
  TextColumn get originalSlot => text()();
  TextColumn get currentKind => text()();
  IntColumn get amountPaise => integer()();
  IntColumn get runningAfterPaise => integer()();
  TextColumn get cycleId => text().nullable()();
  TextColumn get note => text().nullable()();
  TextColumn get mode => text().nullable()();
  DateTimeColumn get createdUtc => dateTime()();
  TextColumn get opId => text()();
  TextColumn get syncState => text().withDefault(const Constant('pending'))();

  @override
  Set<Column> get primaryKey => {shopId, rootId};
}

class OpenLots extends Table {
  TextColumn get shopId => text()();
  TextColumn get sourceEntryId => text()();
  TextColumn get customerId => text()();
  TextColumn get rootId => text()();
  TextColumn get businessDay => text()();
  TextColumn get originalSlot => text()();
  IntColumn get originalPaise => integer()();
  IntColumn get remainingPaise => integer()();

  @override
  Set<Column> get primaryKey => {shopId, sourceEntryId};
}

class Allocations extends Table {
  TextColumn get shopId => text()();
  TextColumn get paymentId => text()();
  TextColumn get sourceEntryId => text()();
  TextColumn get customerId => text()();
  IntColumn get appliedPaise => integer()();
  IntColumn get projectionRevision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {shopId, paymentId, sourceEntryId};
}

class CustomerBalances extends Table {
  TextColumn get shopId => text()();
  TextColumn get customerId => text()();
  IntColumn get balancePaise => integer()();
  TextColumn get oldestDay => text().nullable()();
  TextColumn get status => text()(); // 'new' | 'open' | 'settled'
  TextColumn get cycleId => text().nullable()();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastActivity => dateTime()();

  @override
  Set<Column> get primaryKey => {shopId, customerId};
}

class DailyTotals extends Table {
  TextColumn get shopId => text()();
  TextColumn get day => text()();
  IntColumn get introducedOpeningPaise => integer().withDefault(const Constant(0))();
  IntColumn get creditPaise => integer().withDefault(const Constant(0))();
  IntColumn get paidPaise => integer().withDefault(const Constant(0))();
  IntColumn get creditCount => integer().withDefault(const Constant(0))();
  IntColumn get paidCount => integer().withDefault(const Constant(0))();
  IntColumn get projectionRevision => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {shopId, day};
}

class Outbox extends Table {
  TextColumn get shopId => text()();
  TextColumn get opId => text()();
  IntColumn get localSeq => integer()();
  IntColumn get generation => integer()();
  TextColumn get payloadJson => text()();
  TextColumn get dependencyOpId => text().nullable()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextRetryUtc => dateTime().nullable()();
  DateTimeColumn get leaseUntilUtc => dateTime().nullable()();
  TextColumn get status => text().withDefault(const Constant('pending'))(); // 'pending' | 'blocked' | 'acked' | 'resolved'
  TextColumn get safeErrorCode => text().nullable()();

  @override
  Set<Column> get primaryKey => {shopId, opId};
}

class SyncStates extends Table {
  TextColumn get shopId => text()();
  TextColumn get ownerId => text().nullable()();
  TextColumn get deviceId => text()();
  IntColumn get generation => integer().withDefault(const Constant(1))();
  IntColumn get nextLocalSeq => integer().withDefault(const Constant(1))();
  IntColumn get cursor => integer().withDefault(const Constant(0))();
  IntColumn get serverHeadRevision => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastAckUtc => dateTime().nullable()();
  DateTimeColumn get lastLocalCommitUtc => dateTime().nullable()();
  DateTimeColumn get lastVerifiedBackupUtc => dateTime().nullable()();
  TextColumn get reconciliationState => text().withDefault(const Constant('clean'))(); // 'clean' | 'needs_review' | 'writer_revoked'

  @override
  Set<Column> get primaryKey => {shopId};
}

class ReminderRules extends Table {
  TextColumn get shopId => text()();
  TextColumn get scopeKey => text()(); // 'shop' | 'customer:<id>'
  BoolColumn get enabled => boolean().withDefault(const Constant(false))();
  IntColumn get timeMinutes => integer().withDefault(const Constant(540))();
  IntColumn get firstDays => integer().withDefault(const Constant(8))();
  IntColumn get overdueDays => integer().withDefault(const Constant(16))();
  IntColumn get criticalDays => integer().withDefault(const Constant(31))();
  BoolColumn get privateNotification => boolean().withDefault(const Constant(true))();
  TextColumn get customerId => text().nullable()();
  BoolColumn get muted => boolean().withDefault(const Constant(false))();
  TextColumn get snoozeUntilDay => text().nullable()();
  IntColumn get preferenceVersion => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {shopId, scopeKey};
}

class NotificationSchedules extends Table {
  TextColumn get shopId => text()();
  TextColumn get localDay => text()();
  IntColumn get osNotificationId => integer()();
  DateTimeColumn get scheduledForUtc => dateTime()();
  IntColumn get scheduleVersion => integer().withDefault(const Constant(1))();
  TextColumn get deliveryState => text().withDefault(const Constant('scheduled'))(); // 'scheduled' | 'delivered' | 'dismissed' | 'opened'

  @override
  Set<Column> get primaryKey => {shopId, localDay};
}

class LocalPreferences extends Table {
  TextColumn get prefKey => text()();
  TextColumn get prefValue => text()();

  @override
  Set<Column> get primaryKey => {prefKey};
}

class RestoreJournals extends Table {
  TextColumn get restoreId => text()();
  TextColumn get source => text()(); // 'cloud' | 'portable_file'
  IntColumn get revision => integer().withDefault(const Constant(0))();
  TextColumn get stage => text()(); // 'staging' | 'verifying' | 'activating' | 'completed' | 'failed'
  IntColumn get chunkCursor => integer().withDefault(const Constant(0))();
  TextColumn get manifestHash => text().nullable()();
  TextColumn get activationMarker => text().nullable()();
  DateTimeColumn get completedUtc => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {restoreId};
}
