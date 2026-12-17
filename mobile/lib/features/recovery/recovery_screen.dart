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

enum RecoveryFilter { dueToday, overdue, critical, snoozed }

class RecoveryScreen extends ConsumerStatefulWidget {
  const RecoveryScreen({super.key, this.initialFilter});

  final String? initialFilter;

  @override
  ConsumerState<RecoveryScreen> createState() => _RecoveryScreenState();
}

class _RecoveryScreenState extends ConsumerState<RecoveryScreen> {
  late RecoveryFilter _filter;

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter == 'overdue' ? RecoveryFilter.overdue : RecoveryFilter.dueToday;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final hidden = ref.watch(hideBalancesProvider);
    final shop = ref.watch(activeShopProvider).value;
    final snapAsync = ref.watch(liveSnapshotProvider);
    final today = ref.watch(clockProvider).todayShopDay();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.back),
        ),
        title: Text(strings.recoveryTitle),
        actions: [
          IconButton(
            onPressed: () => context.push('/settings/reminders'),
            tooltip: 'Reminder settings',
            icon: const Icon(HisabiIcons.settings),
          ),
        ],
      ),
      body: SafeArea(
        child: snapAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (_, _) => const EmptyState(icon: HisabiIcons.warning, title: 'Recovery load failed'),
          data: (snap) {
            if (snap == null || shop == null) return const SizedBox.shrink();

            final list = switch (_filter) {
              RecoveryFilter.dueToday => snap.eligibleCustomers,
              RecoveryFilter.overdue => snap.customerSummaries
                  .where((c) => c.bucket == AgingBucket.overdue || c.bucket == AgingBucket.critical)
                  .toList(),
              RecoveryFilter.critical =>
                snap.customerSummaries.where((c) => c.bucket == AgingBucket.critical).toList(),
              RecoveryFilter.snoozed => snap.customerSummaries
                  .where((c) =>
                      c.balancePaise > 0 &&
                      (c.muted || (c.snoozeUntilDay != null && c.snoozeUntilDay!.compareTo(today) > 0)))
                  .toList(),
            };

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  color: HisabiColors.amberFill,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(strings.recoveryTotalLabel, style: HisabiType.label.copyWith(color: HisabiColors.amberInk)),
                        const SizedBox(height: 4),
                        MoneyText(
                          paise: snap.eligibleCustomerBalancesPaise,
                          hidden: hidden,
                          style: HisabiType.pageTitle.copyWith(color: HisabiColors.amberInk),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${snap.eligibleCustomers.length} customers · Yeh sirf owner ke follow-up ki list hai, koi auto message nahi jaata.',
                          style: HisabiType.label.copyWith(color: HisabiColors.amberInk),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (final f in RecoveryFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(switch (f) {
                              RecoveryFilter.dueToday => 'Due today',
                              RecoveryFilter.overdue => 'Overdue',
                              RecoveryFilter.critical => 'Critical',
                              RecoveryFilter.snoozed => 'Snoozed / Muted',
                            }),
                            selected: _filter == f,
                            onSelected: (_) => setState(() => _filter = f),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (list.isEmpty)
                  Card(
                    child: EmptyState(
                      icon: HisabiIcons.settled,
                      title: snap.pendingCustomers == 0
                          ? strings.allClearPrompt
                          : 'Is filter mein koi reminder nahi hai',
                    ),
                  )
                else
                  for (final s in list)
                    Card(
                      margin: const EdgeInsets.only(bottom: 10),
                      child: ExpansionTile(
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(s.customer.name, style: HisabiType.rowName),
                            ),
                            MoneyText(
                              paise: s.balancePaise,
                              hidden: hidden,
                              style: HisabiType.rowAmount.copyWith(color: HisabiColors.creditInk),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Wrap(
                            spacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              if (s.openLots.isNotEmpty && s.ageDays != null)
                                Text(
                                  'Sabse purana ${hidden ? "₹••" : formatPaiseInr(s.openLots.first.remainingPaise)} · ${s.ageDays} din',
                                  style: HisabiType.label,
                                ),
                              AgeBadge(bucket: s.bucket, strings: strings, ageDays: s.ageDays),
                            ],
                          ),
                        ),
                        children: [
                          for (final lot in s.openLots)
                            ListTile(
                              dense: true,
                              title: Text('Bill ${formatDayShort(lot.businessDay)}'),
                              trailing: Text(
                                hidden ? '₹••' : formatPaiseInr(lot.remainingPaise),
                                style: HisabiType.body,
                              ),
                            ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                            child: Wrap(
                              spacing: 8,
                              children: [
                                FilledButton.icon(
                                  onPressed: () =>
                                      context.push('/entry/payment?customerId=${s.customer.customerId}'),
                                  icon: const Icon(HisabiIcons.paymentMinus, size: 16),
                                  label: Text(strings.receivedPayment),
                                ),
                                OutlinedButton(
                                  onPressed: () => context.push('/customers/${s.customer.customerId}'),
                                  child: const Text('Ledger'),
                                ),
                                PopupMenuButton<String>(
                                  onSelected: (act) async {
                                    final repo = ref.read(ledgerRepositoryProvider);
                                    final prevMuted = s.muted;
                                    final prevSnooze = s.snoozeUntilDay;
                                    if (act == '1d') {
                                      await repo.updateCustomerReminderRule(
                                        shopId: shop.shopId,
                                        customerId: s.customer.customerId,
                                        muted: false,
                                        snoozeUntilDay: addCalendarDays(today, 2),
                                      );
                                    } else if (act == '3d') {
                                      await repo.updateCustomerReminderRule(
                                        shopId: shop.shopId,
                                        customerId: s.customer.customerId,
                                        muted: false,
                                        snoozeUntilDay: addCalendarDays(today, 3),
                                      );
                                    } else if (act == 'mute') {
                                      await repo.updateCustomerReminderRule(
                                        shopId: shop.shopId,
                                        customerId: s.customer.customerId,
                                        muted: !s.muted,
                                        snoozeUntilDay: null,
                                      );
                                    }
                                    ref.read(dataRevisionProvider.notifier).bump();
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: const Text('Reminder updated'),
                                        action: SnackBarAction(
                                          label: strings.undo,
                                          onPressed: () async {
                                            await repo.updateCustomerReminderRule(
                                              shopId: shop.shopId,
                                              customerId: s.customer.customerId,
                                              muted: prevMuted,
                                              snoozeUntilDay: prevSnooze,
                                            );
                                            ref.read(dataRevisionProvider.notifier).bump();
                                          },
                                        ),
                                      ),
                                    );
                                  },
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(value: '1d', child: Text('Kal yaad dilayein')),
                                    const PopupMenuItem(value: '3d', child: Text('3 din baad')),
                                    PopupMenuItem(
                                      value: 'mute',
                                      child: Text(s.muted ? 'Unmute karein' : 'Is customer ko mute karein'),
                                    ),
                                  ],
                                  child: const Chip(
                                    avatar: Icon(HisabiIcons.snooze, size: 16),
                                    label: Text('Snooze'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            );
          },
        ),
      ),
    );
  }
}
