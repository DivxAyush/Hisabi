enum EventRole { original, reversal, replacement }

enum LedgerKind { opening, credit, payment }

enum PaymentMode { cash, upi, bank, other }

enum AgingBucket { normal, reminder, overdue, critical, settled, newCustomer }

enum AppLocale { romanHindi, hindi, english }

enum SyncLabelState {
  phoneOnly,
  waitingInternet,
  pendingChanges,
  syncing,
  synced,
  reauthRequired,
  needsAttention,
}

class ThresholdsConfig {
  const ThresholdsConfig({
    this.first = 8,
    this.overdue = 16,
    this.critical = 31,
  });

  final int first;
  final int overdue;
  final int critical;

  static const ThresholdsConfig defaults = ThresholdsConfig();
}

class ShopModel {
  const ShopModel({
    required this.shopId,
    required this.displayName,
    this.ownerName,
    required this.bindingState,
    required this.zone,
    required this.currency,
    required this.profileVersion,
    required this.createdUtc,
  });

  final String shopId;
  final String displayName;
  final String? ownerName;
  final String bindingState; // 'local_only' | 'bound'
  final String zone;
  final String currency;
  final int profileVersion;
  final DateTime createdUtc;

  bool get isBound => bindingState == 'bound';
}

class CustomerModel {
  const CustomerModel({
    required this.shopId,
    required this.customerId,
    required this.name,
    required this.normalizedName,
    this.phone,
    this.hint,
    this.limitPaise,
    required this.localRef,
    required this.version,
    required this.createdUtc,
    required this.lastRecordedUtc,
  });

  final String shopId;
  final String customerId;
  final String name;
  final String normalizedName;
  final String? phone;
  final String? hint;
  final int? limitPaise;
  final String localRef;
  final int version;
  final DateTime createdUtc;
  final DateTime lastRecordedUtc;
}

class LedgerEventModel {
  const LedgerEventModel({
    required this.shopId,
    required this.entryId,
    required this.opId,
    required this.customerId,
    required this.rootId,
    this.targetId,
    required this.eventRole,
    required this.kind,
    required this.amountPaise,
    required this.businessDay,
    required this.originalSlot,
    this.note,
    this.mode,
    this.reason,
    this.actorId,
    required this.createdUtc,
    this.syncState = 'pending',
  });

  final String shopId;
  final String entryId;
  final String opId;
  final String customerId;
  final String rootId;
  final String? targetId;
  final EventRole eventRole;
  final LedgerKind kind;
  final int amountPaise;
  final String businessDay;
  final String originalSlot;
  final String? note;
  final PaymentMode? mode;
  final String? reason;
  final String? actorId;
  final DateTime createdUtc;
  final String syncState; // 'pending' | 'synced' | 'blocked'
}

class EffectiveEntryModel {
  const EffectiveEntryModel({
    required this.entryId,
    required this.rootId,
    required this.customerId,
    required this.kind,
    required this.amountPaise,
    required this.businessDay,
    required this.originalSlot,
    this.note,
    this.mode,
    required this.createdUtc,
    required this.opId,
    required this.runningAfterPaise,
    this.cycleId,
    this.syncState = 'pending',
  });

  final String entryId;
  final String rootId;
  final String customerId;
  final LedgerKind kind;
  final int amountPaise;
  final String businessDay;
  final String originalSlot;
  final String? note;
  final PaymentMode? mode;
  final DateTime createdUtc;
  final String opId;
  final int runningAfterPaise;
  final String? cycleId;
  final String syncState;
}

class OpenLotModel {
  const OpenLotModel({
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
  final int remainingPaise;
}

class AllocationModel {
  const AllocationModel({
    required this.paymentId,
    required this.sourceEntryId,
    required this.appliedPaise,
  });

  final String paymentId;
  final String sourceEntryId;
  final int appliedPaise;
}

class CustomerReplayResult {
  const CustomerReplayResult({
    required this.hasAnyHistory,
    required this.balancePaise,
    required this.oldestUnpaidDay,
    required this.ageDays,
    required this.bucket,
    required this.currentCycleId,
    required this.openLots,
    required this.allocations,
    required this.effectiveEntries,
  });

  final bool hasAnyHistory;
  final int balancePaise;
  final String? oldestUnpaidDay;
  final int? ageDays;
  final AgingBucket bucket;
  final String? currentCycleId;
  final List<OpenLotModel> openLots;
  final List<AllocationModel> allocations;
  final List<EffectiveEntryModel> effectiveEntries;
}

class CustomerSummaryView {
  const CustomerSummaryView({
    required this.customer,
    required this.balancePaise,
    required this.oldestUnpaidDay,
    required this.ageDays,
    required this.bucket,
    required this.hasAnyHistory,
    required this.openLots,
    required this.muted,
    this.snoozeUntilDay,
    required this.isDueToday,
  });

  final CustomerModel customer;
  final int balancePaise;
  final String? oldestUnpaidDay;
  final int? ageDays;
  final AgingBucket bucket;
  final bool hasAnyHistory;
  final List<OpenLotModel> openLots;
  final bool muted;
  final String? snoozeUntilDay;
  final bool isDueToday;
}

class PeriodSummaryModel {
  const PeriodSummaryModel({
    required this.fromDay,
    required this.throughDay,
    required this.openingPaise,
    required this.introducedOpeningPaise,
    required this.creditsPaise,
    required this.paymentsPaise,
    required this.closingPaise,
    required this.creditsCount,
    required this.paymentsCount,
  });

  final String fromDay;
  final String throughDay;
  final int openingPaise;
  final int introducedOpeningPaise;
  final int creditsPaise;
  final int paymentsPaise;
  final int closingPaise;
  final int creditsCount;
  final int paymentsCount;
}

class LiveSnapshotModel {
  const LiveSnapshotModel({
    required this.asOfDay,
    required this.outstandingPaise,
    required this.pendingCustomers,
    required this.settledCustomers,
    required this.eligibleIdsInOrder,
    required this.eligibleCustomers,
    required this.eligibleCustomerBalancesPaise,
    required this.overdueAndCriticalCount,
    required this.overdueCustomerBalancesPaise,
    required this.overduePrincipalAtOverdueThresholdPaise,
    required this.customerSummaries,
  });

  final String asOfDay;
  final int outstandingPaise;
  final int pendingCustomers;
  final int settledCustomers;
  final List<String> eligibleIdsInOrder;
  final List<CustomerSummaryView> eligibleCustomers;
  final int eligibleCustomerBalancesPaise;
  final int overdueAndCriticalCount;
  final int overdueCustomerBalancesPaise;
  final int overduePrincipalAtOverdueThresholdPaise;
  final List<CustomerSummaryView> customerSummaries;
}

class ShopReminderSettingsModel {
  const ShopReminderSettingsModel({
    this.enabled = false,
    this.timeMinutes = 540, // 9:00 AM
    this.firstDays = 8,
    this.overdueDays = 16,
    this.criticalDays = 31,
    this.privateNotification = true,
    this.version = 1,
  });

  final bool enabled;
  final int timeMinutes;
  final int firstDays;
  final int overdueDays;
  final int criticalDays;
  final bool privateNotification;
  final int version;

  ThresholdsConfig get thresholds => ThresholdsConfig(
        first: firstDays,
        overdue: overdueDays,
        critical: criticalDays,
      );
}
