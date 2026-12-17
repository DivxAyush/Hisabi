import 'dart:math';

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

enum ReportRangeKind { today, month, allTime, custom }

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  ReportRangeKind _range = ReportRangeKind.month;
  String? _customFrom;
  String? _customThrough;
  bool _explainExpanded = false;
  bool _tableInsteadOfChart = false;

  (String from, String through) _resolveBounds(String today, DateTime createdUtc) {
    switch (_range) {
      case ReportRangeKind.today:
        return (today, today);
      case ReportRangeKind.month:
        return (monthStartForDay(today), today);
      case ReportRangeKind.allTime:
        final start = toShopDay(createdUtc);
        return (start.compareTo(today) <= 0 ? start : today, today);
      case ReportRangeKind.custom:
        return (_customFrom ?? monthStartForDay(today), _customThrough ?? today);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final hidden = ref.watch(hideBalancesProvider);
    final shop = ref.watch(activeShopProvider).value;
    final today = ref.watch(clockProvider).todayShopDay();
    ref.watch(dataRevisionProvider);

    if (shop == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final (fromDay, throughDay) = _resolveBounds(today, shop.createdUtc);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.tabReports),
        actions: [
          IconButton(
            onPressed: () => context.push('/export?from=$fromDay&through=$throughDay'),
            tooltip: 'Export PDF / Excel',
            icon: const Icon(HisabiIcons.pdf),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<(PeriodSummaryModel, List<EffectiveEntryModel>, LiveSnapshotModel)>(
          future: () async {
            final repo = ref.read(ledgerRepositoryProvider);
            final sum = await repo.getPeriodSummary(shop.shopId, fromDay, throughDay);
            final entries = await repo.getShopEffectiveEntries(
              shop.shopId,
              fromDay: fromDay,
              throughDay: throughDay,
              limit: 500,
            );
            final live = await repo.getLiveSnapshot(shop.shopId);
            return (sum, entries, live);
          }(),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final (summary, entries, live) = snap.data!;

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<ReportRangeKind>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: ReportRangeKind.today, label: Text(strings.periodToday)),
                    ButtonSegment(value: ReportRangeKind.month, label: Text(strings.periodMonth)),
                    ButtonSegment(value: ReportRangeKind.allTime, label: Text(strings.periodAll)),
                    const ButtonSegment(value: ReportRangeKind.custom, label: Text('Custom')),
                  ],
                  selected: {_range},
                  onSelectionChanged: (s) async {
                    final next = s.first;
                    if (next == ReportRangeKind.custom) {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime(2000),
                        lastDate: parseBusinessDayUtcMidnight(today),
                        initialDateRange: DateTimeRange(
                          start: parseBusinessDayUtcMidnight(fromDay),
                          end: parseBusinessDayUtcMidnight(throughDay),
                        ),
                      );
                      if (picked != null && mounted) {
                        String fmt(DateTime d) =>
                            '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
                        setState(() {
                          _range = ReportRangeKind.custom;
                          _customFrom = fmt(picked.start);
                          _customThrough = fmt(picked.end);
                        });
                      }
                    } else {
                      setState(() => _range = next);
                    }
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  '${formatDayShort(fromDay)} – ${formatDayShort(throughDay)} (Asia/Kolkata)',
                  style: HisabiType.label,
                ),
                const SizedBox(height: 12),

                // Statement summary card
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _row('Shuruat ka baaki (Opening)', summary.openingPaise, hidden),
                        if (summary.introducedOpeningPaise > 0)
                          _row('Purani copy se joda', summary.introducedOpeningPaise, hidden),
                        _row('+ ${strings.gaveCredit} (${summary.creditsCount})', summary.creditsPaise, hidden,
                            color: HisabiColors.creditInk),
                        _row('− ${strings.receivedPayment} (${summary.paymentsCount})', summary.paymentsPaise, hidden,
                            color: HisabiColors.paidInk),
                        const Divider(height: 18),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              '${formatDayCompact(throughDay)} ko baaki',
                              style: HisabiType.sectionTitle,
                            ),
                            MoneyText(
                              paise: summary.closingPaise,
                              hidden: hidden,
                              style: HisabiType.pageTitle.copyWith(color: HisabiColors.brand),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        InkWell(
                          onTap: () => setState(() => _explainExpanded = !_explainExpanded),
                          child: Text(
                            _explainExpanded ? 'Ye kaise nikla? ▲' : 'Ye kaise nikla? ▼',
                            style: HisabiType.label.copyWith(color: HisabiColors.brand, fontWeight: FontWeight.w600),
                          ),
                        ),
                        if (_explainExpanded) ...[
                          const SizedBox(height: 6),
                          const Text(
                            'Closing = Opening + Purani copy + Naya udhar − Mila paisa. Sudhari gayi entries apni asli date mein ginti hoti hain.',
                            style: HisabiType.label,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Drill-down shortcuts
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push('/reports/entries?from=$fromDay&through=$throughDay&kind=credit'),
                        child: Text('Udhar (${summary.creditsCount})'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => context.push('/reports/entries?from=$fromDay&through=$throughDay&kind=payment'),
                        child: Text('Payment (${summary.paymentsCount})'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Grouped bar chart (suppressed for single day or no activity)
                if (fromDay != throughDay && (summary.creditsPaise > 0 || summary.paymentsPaise > 0)) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Udhar vs Paisa mila', style: HisabiType.sectionTitle),
                              TextButton(
                                onPressed: () => setState(() => _tableInsteadOfChart = !_tableInsteadOfChart),
                                child: Text(_tableInsteadOfChart ? 'Chart' : 'Table'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          _PeriodBarComparison(
                            entries: entries,
                            asTable: _tableInsteadOfChart,
                            hidden: hidden,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Live aging link clearly labeled as current
                Card(
                  child: ListTile(
                    leading: const Icon(HisabiIcons.bell, color: HisabiColors.overdueInk),
                    title: const Text('Abhi ki recovery', style: HisabiType.rowName),
                    subtitle: Text(
                      '${live.overdueAndCriticalCount} overdue · Overdue principal ${hidden ? "₹••" : formatPaiseInr(live.overduePrincipalAtOverdueThresholdPaise)}',
                      style: HisabiType.label,
                    ),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/recovery'),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _row(String label, int paise, bool hidden, {Color? color}) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: HisabiType.body),
            MoneyText(
              paise: paise,
              hidden: hidden,
              style: HisabiType.rowAmount.copyWith(color: color ?? HisabiColors.ink),
            ),
          ],
        ),
      );
}

class _PeriodBarComparison extends StatelessWidget {
  const _PeriodBarComparison({
    required this.entries,
    required this.asTable,
    required this.hidden,
  });

  final List<EffectiveEntryModel> entries;
  final bool asTable;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final byDay = <String, ({int cr, int pm})>{};
    for (final e in entries) {
      if (e.kind == LedgerKind.opening) continue;
      final prev = byDay[e.businessDay] ?? (cr: 0, pm: 0);
      if (e.kind == LedgerKind.credit) {
        byDay[e.businessDay] = (cr: prev.cr + e.amountPaise, pm: prev.pm);
      } else if (e.kind == LedgerKind.payment) {
        byDay[e.businessDay] = (cr: prev.cr, pm: prev.pm + e.amountPaise);
      }
    }
    final days = byDay.keys.toList()..sort();
    final recentDays = days.length > 10 ? days.sublist(days.length - 10) : days;
    if (recentDays.isEmpty) return const SizedBox.shrink();

    if (asTable) {
      return Column(
        children: [
          for (final d in recentDays)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  SizedBox(width: 72, child: Text(formatDayCompact(d), style: HisabiType.label)),
                  Expanded(
                    child: Text(
                      '+ ${hidden ? "₹••" : formatPaiseInr(byDay[d]!.cr)}',
                      style: HisabiType.label.copyWith(color: HisabiColors.creditInk),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      '− ${hidden ? "₹••" : formatPaiseInr(byDay[d]!.pm)}',
                      textAlign: TextAlign.right,
                      style: HisabiType.label.copyWith(color: HisabiColors.paidInk),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    var maxVal = 1;
    for (final d in recentDays) {
      maxVal = max(maxVal, max(byDay[d]!.cr, byDay[d]!.pm));
    }

    return SizedBox(
      height: 120,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final d in recentDays)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Container(
                            width: 8,
                            height: max(2, 84 * (byDay[d]!.cr / maxVal)),
                            decoration: BoxDecoration(
                              color: HisabiColors.creditInk,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 2),
                          Container(
                            width: 8,
                            height: max(2, 84 * (byDay[d]!.pm / maxVal)),
                            decoration: BoxDecoration(
                              color: HisabiColors.brand,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(d.substring(8), style: HisabiType.label.copyWith(fontSize: 10)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
