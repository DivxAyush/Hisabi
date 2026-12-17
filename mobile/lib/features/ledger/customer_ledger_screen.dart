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

enum LedgerFilterKind { all, credit, payment }

class CustomerLedgerScreen extends ConsumerStatefulWidget {
  const CustomerLedgerScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CustomerLedgerScreen> createState() => _CustomerLedgerScreenState();
}

class _CustomerLedgerScreenState extends ConsumerState<CustomerLedgerScreen> {
  LedgerFilterKind _filter = LedgerFilterKind.all;
  bool _notebookExpanded = false;
  bool _showAllHistory = false;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final hidden = ref.watch(hideBalancesProvider);
    final shopAsync = ref.watch(activeShopProvider);
    ref.watch(dataRevisionProvider);

    final shop = shopAsync.value;
    if (shop == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return FutureBuilder<(List<CustomerSummaryView>, List<EffectiveEntryModel>)>(
      future: () async {
        final repo = ref.read(ledgerRepositoryProvider);
        final summaries = await repo.getCustomerSummaries(shop.shopId);
        final entries = await repo.getCustomerEffectiveEntries(shop.shopId, widget.customerId);
        return (summaries, entries);
      }(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final (summaries, entries) = snap.data!;
        final summary = summaries.where((s) => s.customer.customerId == widget.customerId).firstOrNull;
        if (summary == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Customer')),
            body: EmptyState(
              icon: HisabiIcons.warning,
              title: 'Customer is dukaan mein nahi mila',
              actionLabel: 'Back',
              onAction: () => context.pop(),
            ),
          );
        }

        final cust = summary.customer;
        // Chronological for active cycle notebook equation
        final chronological = [...entries].reversed.toList();
        final activeCycleId = chronological.isNotEmpty && summary.balancePaise > 0
            ? chronological.last.cycleId
            : null;
        final visibleCycleEntries = _showAllHistory || activeCycleId == null
            ? chronological
            : chronological.where((e) => e.cycleId == activeCycleId).toList();

        final filteredDesc = entries.where((e) {
          if (_filter == LedgerFilterKind.credit) {
            return e.kind == LedgerKind.credit || e.kind == LedgerKind.opening;
          }
          if (_filter == LedgerFilterKind.payment) {
            return e.kind == LedgerKind.payment;
          }
          return true;
        }).toList();

        final filteredSubtotal = filteredDesc.fold<int>(0, (acc, e) => acc + e.amountPaise);

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(HisabiIcons.back),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cust.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: HisabiType.sectionTitle),
                Text(
                  [
                    if (cust.hint != null && cust.hint!.isNotEmpty) cust.hint!,
                    cust.localRef,
                  ].join(' · '),
                  style: HisabiType.label,
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                icon: const Icon(HisabiIcons.more),
                onSelected: (v) async {
                  if (v == 'edit') {
                    await context.push('/customers/form?customerId=${cust.customerId}');
                  } else if (v == 'export') {
                    await context.push('/export?customerId=${cust.customerId}');
                  } else if (v == 'mute') {
                    await ref.read(ledgerRepositoryProvider).updateCustomerReminderRule(
                          shopId: shop.shopId,
                          customerId: cust.customerId,
                          muted: !summary.muted,
                          snoozeUntilDay: summary.snoozeUntilDay,
                        );
                    ref.read(dataRevisionProvider.notifier).bump();
                  }
                },
                itemBuilder: (_) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit customer')),
                  const PopupMenuItem(value: 'export', child: Text('Statement (PDF / Excel)')),
                  PopupMenuItem(
                    value: 'mute',
                    child: Text(summary.muted ? 'Unmute reminders' : 'Mute reminders'),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    // Hero balance card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: summary.balancePaise > 0 ? HisabiColors.surface : HisabiColors.paidFill,
                        borderRadius: BorderRadius.circular(HisabiRadii.card),
                        border: Border.all(
                          color: summary.balancePaise > 0 ? HisabiColors.divider : HisabiColors.paidInk.withAlpha(70),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  summary.balancePaise > 0
                                      ? strings.customerReceivableTitle(cust.name)
                                      : strings.settledLabel,
                                  style: HisabiType.label.copyWith(
                                    color: summary.balancePaise > 0 ? HisabiColors.muted : HisabiColors.paidInk,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              if (summary.balancePaise > 0)
                                AgeBadge(bucket: summary.bucket, strings: strings, ageDays: summary.ageDays),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              if (summary.balancePaise == 0 && summary.hasAnyHistory)
                                const Padding(
                                  padding: EdgeInsets.only(right: 8),
                                  child: Icon(HisabiIcons.settled, color: HisabiColors.paidInk, size: 28),
                                ),
                              MoneyText(
                                paise: summary.balancePaise,
                                hidden: hidden,
                                style: HisabiType.amountHero.copyWith(
                                  color: summary.balancePaise > 0 ? HisabiColors.creditInk : HisabiColors.paidInk,
                                ),
                              ),
                            ],
                          ),
                          if (summary.oldestUnpaidDay != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Sabse purana baaki: ${formatDayShort(summary.oldestUnpaidDay!)}',
                              style: HisabiType.label,
                            ),
                          ],
                        ],
                      ),
                    ),

                    // "Copy jaisa hisaab" notebook strip
                    if (visibleCycleEntries.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () => setState(() => _notebookExpanded = !_notebookExpanded),
                        borderRadius: BorderRadius.circular(HisabiRadii.control),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: HisabiColors.surface,
                            borderRadius: BorderRadius.circular(HisabiRadii.control),
                            border: Border.all(color: HisabiColors.divider),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(HisabiIcons.notebook, size: 16, color: HisabiColors.brand),
                                  const SizedBox(width: 6),
                                  Text(strings.copyStyleLedger, style: HisabiType.label.copyWith(color: HisabiColors.brand, fontWeight: FontWeight.w600)),
                                  const Spacer(),
                                  Icon(
                                    _notebookExpanded ? Icons.keyboard_arrow_up : HisabiIcons.expand,
                                    size: 18,
                                    color: HisabiColors.muted,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                _buildCopyFormula(visibleCycleEntries, summary.balancePaise, hidden),
                                style: HisabiType.body.copyWith(
                                  fontFeatures: HisabiType.tabular,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              if (_notebookExpanded) ...[
                                const Divider(height: 16),
                                for (final item in visibleCycleEntries)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${formatDayCompact(item.businessDay)} · ${item.note ?? (item.kind == LedgerKind.payment ? "Paisa mila" : "Udhar")}',
                                            style: HisabiType.label,
                                          ),
                                        ),
                                        Text(
                                          '${item.kind == LedgerKind.payment ? "−" : "+"} ${hidden ? "₹••" : formatPaiseInr(item.amountPaise)}',
                                          style: HisabiType.label.copyWith(
                                            color: item.kind == LedgerKind.payment
                                                ? HisabiColors.paidInk
                                                : HisabiColors.creditInk,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],

                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: SegmentedButton<LedgerFilterKind>(
                            showSelectedIcon: false,
                            segments: const [
                              ButtonSegment(value: LedgerFilterKind.all, label: Text('All')),
                              ButtonSegment(value: LedgerFilterKind.credit, label: Text('Udhar')),
                              ButtonSegment(value: LedgerFilterKind.payment, label: Text('Payment')),
                            ],
                            selected: {_filter},
                            onSelectionChanged: (s) => setState(() => _filter = s.first),
                          ),
                        ),
                      ],
                    ),
                    if (_filter != LedgerFilterKind.all) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Filtered subtotal (${filteredDesc.length}): ${hidden ? "₹••••" : formatPaiseInr(filteredSubtotal)}',
                        style: HisabiType.label,
                      ),
                    ],
                    if (entries.length > visibleCycleEntries.length)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => setState(() => _showAllHistory = !_showAllHistory),
                          child: Text(_showAllHistory ? 'Sirf abhi ka cycle dikhayein' : 'Poori history dekhein'),
                        ),
                      ),
                    const SizedBox(height: 8),

                    if (filteredDesc.isEmpty)
                      Card(
                        child: EmptyState(
                          icon: HisabiIcons.notebook,
                          title: strings.noEntriesYet,
                          actionLabel: strings.gaveCredit,
                          onAction: () => context.push('/entry/credit?customerId=${cust.customerId}'),
                        ),
                      )
                    else
                      ..._buildGroupedEntryCards(context, filteredDesc, hidden),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                decoration: const BoxDecoration(
                  color: HisabiColors.surface,
                  border: Border(top: BorderSide(color: HisabiColors.divider)),
                ),
                child: SafeArea(
                  top: false,
                  child: Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: HisabiColors.creditInk,
                            foregroundColor: HisabiColors.surface,
                          ),
                          onPressed: () => context.push('/entry/credit?customerId=${cust.customerId}'),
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
                          onPressed: summary.balancePaise > 0
                              ? () => context.push('/entry/payment?customerId=${cust.customerId}')
                              : null,
                          icon: const Icon(HisabiIcons.paymentMinus, size: 20),
                          label: Text(strings.receivedPayment),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _buildCopyFormula(List<EffectiveEntryModel> cycleEntries, int balancePaise, bool hidden) {
    if (hidden) return '₹•• + ₹•• = ₹••';
    final displayList = cycleEntries.length > 8
        ? cycleEntries.sublist(cycleEntries.length - 8)
        : cycleEntries;
    final parts = <String>[];
    if (cycleEntries.length > 8) {
      final prior = cycleEntries[cycleEntries.length - 9].runningAfterPaise;
      parts.add('${formatPaiseInr(prior)} (pehle)');
    }
    for (var i = 0; i < displayList.length; i++) {
      final e = displayList[i];
      final amt = formatPaiseInr(e.amountPaise);
      if (i == 0 && parts.isEmpty) {
        parts.add(e.kind == LedgerKind.payment ? '− $amt' : amt);
      } else {
        parts.add(e.kind == LedgerKind.payment ? '− $amt' : '+ $amt');
      }
    }
    return '${parts.join(' ')} = ${formatPaiseInr(balancePaise)}';
  }

  List<Widget> _buildGroupedEntryCards(
    BuildContext context,
    List<EffectiveEntryModel> entriesDesc,
    bool hidden,
  ) {
    final groups = <String, List<EffectiveEntryModel>>{};
    for (final e in entriesDesc) {
      groups.putIfAbsent(e.businessDay, () => []).add(e);
    }

    final widgets = <Widget>[];
    for (final day in groups.keys) {
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: Text(formatDayShort(day), style: HisabiType.label.copyWith(fontWeight: FontWeight.w700)),
        ),
      );
      final dayEntries = groups[day]!;
      widgets.add(
        Card(
          child: Column(
            children: [
              for (var i = 0; i < dayEntries.length; i++) ...[
                if (i > 0) const Divider(),
                _EntryListTile(
                  entry: dayEntries[i],
                  hidden: hidden,
                  onTap: () => context.push('/entries/${dayEntries[i].entryId}?customerId=${widget.customerId}'),
                ),
              ],
            ],
          ),
        ),
      );
    }
    return widgets;
  }
}

class _EntryListTile extends StatelessWidget {
  const _EntryListTile({required this.entry, required this.hidden, required this.onTap});

  final EffectiveEntryModel entry;
  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isPayment = entry.kind == LedgerKind.payment;
    final color = isPayment ? HisabiColors.paidInk : HisabiColors.creditInk;
    final kindTitle = switch (entry.kind) {
      LedgerKind.opening => 'Purana baaki',
      LedgerKind.credit => 'Udhar diya',
      LedgerKind.payment => 'Paisa mila${entry.mode != null ? " (${entry.mode!.name.toUpperCase()})" : ""}',
    };

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(
              isPayment ? HisabiIcons.paymentMinus : HisabiIcons.creditPlus,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          kindTitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HisabiType.rowName,
                        ),
                      ),
                      if (entry.syncState == 'pending') ...[
                        const SizedBox(width: 6),
                        const Icon(HisabiIcons.cloudOff, size: 13, color: HisabiColors.amberInk),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    [
                      formatIstTime(entry.createdUtc),
                      if (entry.note != null && entry.note!.isNotEmpty) entry.note!,
                    ].join(' · '),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: HisabiType.label,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${isPayment ? "−" : "+"} ${hidden ? "₹••" : formatPaiseInr(entry.amountPaise)}',
                  style: HisabiType.rowAmount.copyWith(color: color),
                ),
                Text(
                  'Baaki ${hidden ? "₹••" : formatPaiseInr(entry.runningAfterPaise)}',
                  style: HisabiType.label,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
