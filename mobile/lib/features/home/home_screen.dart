import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dates.dart';
import '../../core/money.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';

enum HomePeriod { today, month, allTime }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key, this.justCreated = false});

  final bool justCreated;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  HomePeriod _period = HomePeriod.today;
  bool _dismissedLocalBanner = false;

  (String from, String through) _periodRange(String today, DateTime createdUtc) {
    switch (_period) {
      case HomePeriod.today:
        return (today, today);
      case HomePeriod.month:
        return (monthStartForDay(today), today);
      case HomePeriod.allTime:
        final start = toShopDay(createdUtc);
        return (start.compareTo(today) <= 0 ? start : today, today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final hideBalances = ref.watch(hideBalancesProvider);
    final shopAsync = ref.watch(activeShopProvider);
    final snapshotAsync = ref.watch(liveSnapshotProvider);
    final syncSummaryAsync = ref.watch(syncStatusSummaryProvider);
    final today = ref.watch(clockProvider).todayShopDay();

    return Scaffold(
      backgroundColor: HisabiColors.canvas,
      body: SafeArea(
        child: shopAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => EmptyState(
            icon: HisabiIcons.warning,
            title: 'Hisaab load nahi ho paya',
            actionLabel: 'Retry',
            onAction: () => ref.read(dataRevisionProvider.notifier).bump(),
          ),
          data: (shop) {
            if (shop == null) {
              return EmptyState(
                icon: HisabiIcons.shop,
                title: strings.createShopCta,
                actionLabel: strings.createShopCta,
                onAction: () => context.go('/welcome'),
              );
            }

            final syncSummary = syncSummaryAsync.value;
            final syncState = syncSummary?.state ??
                (shop.isBound ? SyncLabelState.synced : SyncLabelState.phoneOnly);
            final syncText = strings.syncLabel(syncState, pendingCount: syncSummary?.pending ?? 0);

            return snapshotAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => EmptyState(
                icon: HisabiIcons.warning,
                title: 'Ledger read failed',
                actionLabel: 'Retry',
                onAction: () => ref.read(dataRevisionProvider.notifier).bump(),
              ),
              data: (snapshot) {
                if (snapshot == null) return const SizedBox.shrink();
                final (fromDay, throughDay) = _periodRange(today, shop.createdUtc);
                final recent = [...snapshot.customerSummaries]
                  ..sort((a, b) => b.customer.lastRecordedUtc.compareTo(a.customer.lastRecordedUtc));
                final topRecent = recent.take(5).toList(growable: false);

                return RefreshIndicator(
                  onRefresh: () async {
                    if (shop.isBound) {
                      await triggerBestEffortSync(ref, shop.shopId);
                    } else {
                      ref.read(dataRevisionProvider.notifier).bump();
                    }
                  },
                  child: ListView(
                    padding: EdgeInsets.symmetric(
                      horizontal: HisabiSpacing.outerGutter(MediaQuery.sizeOf(context).width),
                      vertical: 12,
                    ),
                    children: [
                      ShopBar(
                        shopName: shop.displayName,
                        syncLabel: syncText,
                        syncState: syncState,
                        eligibleReminderCount: snapshot.eligibleCustomers.length,
                        onSyncTap: () => context.push('/settings/protection'),
                        onBellTap: () => context.push('/recovery'),
                      ),
                      if (!shop.isBound && !_dismissedLocalBanner) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: HisabiColors.amberFill,
                            borderRadius: BorderRadius.circular(HisabiRadii.control),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () => context.push('/account/verify?mode=protect'),
                                  child: Text(
                                    strings.onlyOnPhoneBanner,
                                    style: HisabiType.label.copyWith(
                                      color: HisabiColors.amberInk,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: () => setState(() => _dismissedLocalBanner = true),
                                icon: const Icon(HisabiIcons.close, size: 16, color: HisabiColors.amberInk),
                                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                padding: EdgeInsets.zero,
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),
                      BalanceHero(
                        title: strings.outstandingNow,
                        outstandingPaise: snapshot.outstandingPaise,
                        summaryText: strings.summaryCounts(
                          snapshot.pendingCustomers,
                          snapshot.overdueAndCriticalCount,
                        ),
                        hidden: hideBalances,
                        onToggleHidden: () => ref.read(hideBalancesProvider.notifier).toggle(),
                        onBalanceTap: () => context.go('/customers'),
                        onOverdueTap: () => context.push('/recovery?filter=overdue'),
                      ),
                      const SizedBox(height: 12),
                      _HomePeriodStrip(
                        shopId: shop.shopId,
                        period: _period,
                        fromDay: fromDay,
                        throughDay: throughDay,
                        hidden: hideBalances,
                        onPeriodChanged: (p) => setState(() => _period = p),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: HisabiColors.creditInk,
                                foregroundColor: HisabiColors.surface,
                              ),
                              onPressed: () => context.push('/pick-customer?mode=credit'),
                              icon: const Icon(HisabiIcons.creditPlus, size: 20),
                              label: Text(strings.gaveCredit),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: HisabiColors.brand,
                                foregroundColor: HisabiColors.surface,
                              ),
                              onPressed: snapshot.outstandingPaise > 0
                                  ? () => context.push('/pick-customer?mode=payment')
                                  : null,
                              icon: const Icon(HisabiIcons.paymentMinus, size: 20),
                              label: Text(strings.receivedPayment),
                            ),
                          ),
                        ],
                      ),
                      if (snapshot.outstandingPaise == 0 && snapshot.customerSummaries.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          strings.allClearPrompt,
                          textAlign: TextAlign.center,
                          style: HisabiType.label.copyWith(color: HisabiColors.paidInk),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 4,
                          children: [
                            Text(strings.recentCustomers, style: HisabiType.sectionTitle),
                            TextButton(
                              onPressed: () => context.push('/customers/form?flow=credit'),
                              child: Text('+ ${strings.newCustomer}'),
                            ),
                            TextButton(
                              onPressed: () => context.go('/customers'),
                              child: Text(strings.seeAll),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      if (topRecent.isEmpty)
                        Card(
                          child: EmptyState(
                            icon: HisabiIcons.notebook,
                            title: strings.firstCreditPrompt,
                            subtitle: strings.welcomeSubtitle,
                            actionLabel: strings.firstCreditPrompt,
                            onAction: () => context.push('/customers/form?flow=credit'),
                          ),
                        )
                      else
                        Card(
                          child: Column(
                            children: [
                              for (var i = 0; i < topRecent.length; i++) ...[
                                if (i > 0) const Divider(),
                                CustomerRow(
                                  summary: topRecent[i],
                                  strings: strings,
                                  hidden: hideBalances,
                                  onTap: () => context.push('/customers/${topRecent[i].customer.customerId}'),
                                  onQuickCredit: () => context.push(
                                    '/entry/credit?customerId=${topRecent[i].customer.customerId}',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _HomePeriodStrip extends ConsumerWidget {
  const _HomePeriodStrip({
    required this.shopId,
    required this.period,
    required this.fromDay,
    required this.throughDay,
    required this.hidden,
    required this.onPeriodChanged,
  });

  final String shopId;
  final HomePeriod period;
  final String fromDay;
  final String throughDay;
  final bool hidden;
  final void Function(HomePeriod) onPeriodChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    ref.watch(dataRevisionProvider);

    return FutureBuilder<PeriodSummaryModel>(
      future: ref.read(ledgerRepositoryProvider).getPeriodSummary(shopId, fromDay, throughDay),
      builder: (context, snap) {
        final summary = snap.data;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: SegmentedButton<HomePeriod>(
                        showSelectedIcon: false,
                        style: ButtonStyle(
                          visualDensity: VisualDensity.compact,
                          textStyle: WidgetStatePropertyAll(HisabiType.label),
                        ),
                        segments: [
                          ButtonSegment(value: HomePeriod.today, label: Text(strings.periodToday)),
                          ButtonSegment(value: HomePeriod.month, label: Text(strings.periodMonth)),
                          ButtonSegment(value: HomePeriod.allTime, label: Text(strings.periodAll)),
                        ],
                        selected: {period},
                        onSelectionChanged: (s) => onPeriodChanged(s.first),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  fromDay == throughDay
                      ? formatDayShort(throughDay)
                      : '${formatDayCompact(fromDay)} – ${formatDayShort(throughDay)}',
                  style: HisabiType.label,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () => context.push('/reports/entries?from=$fromDay&through=$throughDay&kind=credit'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: HisabiColors.creditFill,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '+ ${strings.gaveCredit}',
                                style: HisabiType.label.copyWith(color: HisabiColors.creditInk, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hidden
                                    ? '₹••••'
                                    : (summary != null ? formatPaiseInr(summary.creditsPaise) : '—'),
                                style: HisabiType.rowAmount.copyWith(color: HisabiColors.creditInk),
                              ),
                              if (summary != null)
                                Text('${summary.creditsCount} entries', style: HisabiType.label),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: InkWell(
                        onTap: () => context.push('/reports/entries?from=$fromDay&through=$throughDay&kind=payment'),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: HisabiColors.paidFill,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '− ${strings.receivedPayment}',
                                style: HisabiType.label.copyWith(color: HisabiColors.paidInk, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                hidden
                                    ? '₹••••'
                                    : (summary != null ? formatPaiseInr(summary.paymentsPaise) : '—'),
                                style: HisabiType.rowAmount.copyWith(color: HisabiColors.paidInk),
                              ),
                              if (summary != null)
                                Text('${summary.paymentsCount} entries', style: HisabiType.label),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => context.go('/reports'),
                    child: Text(strings.seeFullReport),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
