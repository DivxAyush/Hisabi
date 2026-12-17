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

class ReportDrilldownScreen extends ConsumerStatefulWidget {
  const ReportDrilldownScreen({
    super.key,
    required this.fromDay,
    required this.throughDay,
    this.initialKind,
  });

  final String fromDay;
  final String throughDay;
  final String? initialKind;

  @override
  ConsumerState<ReportDrilldownScreen> createState() => _ReportDrilldownScreenState();
}

class _ReportDrilldownScreenState extends ConsumerState<ReportDrilldownScreen> {
  LedgerKind? _kind;

  @override
  void initState() {
    super.initState();
    if (widget.initialKind == 'credit') _kind = LedgerKind.credit;
    if (widget.initialKind == 'payment') _kind = LedgerKind.payment;
    if (widget.initialKind == 'opening') _kind = LedgerKind.opening;
  }

  @override
  Widget build(BuildContext context) {
    final hidden = ref.watch(hideBalancesProvider);
    final shop = ref.watch(activeShopProvider).value;
    ref.watch(dataRevisionProvider);

    if (shop == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.back),
        ),
        title: Text('${formatDayCompact(widget.fromDay)} – ${formatDayCompact(widget.throughDay)}'),
        actions: [
          IconButton(
            onPressed: () => context.push(
              '/export?from=${widget.fromDay}&through=${widget.throughDay}${_kind != null ? "&kind=${_kind!.name}" : ""}',
            ),
            icon: const Icon(HisabiIcons.pdf),
          ),
        ],
      ),
      body: SafeArea(
        child: FutureBuilder<(List<EffectiveEntryModel>, Map<String, String>)>(
          future: () async {
            final repo = ref.read(ledgerRepositoryProvider);
            final entries = await repo.getShopEffectiveEntries(
              shop.shopId,
              fromDay: widget.fromDay,
              throughDay: widget.throughDay,
              kind: _kind,
              limit: 500,
            );
            final custs = await repo.getCustomerSummaries(shop.shopId);
            final nameMap = {for (final c in custs) c.customer.customerId: c.customer.name};
            return (entries, nameMap);
          }(),
          builder: (context, snap) {
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final (entries, nameMap) = snap.data!;
            final filteredTotal = entries.fold<int>(0, (acc, e) => acc + e.amountPaise);

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: const Text('All'),
                          selected: _kind == null,
                          onSelected: (_) => setState(() => _kind = null),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: const Text('Udhar'),
                          selected: _kind == LedgerKind.credit,
                          onSelected: (_) => setState(() => _kind = LedgerKind.credit),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: const Text('Received'),
                          selected: _kind == LedgerKind.payment,
                          onSelected: (_) => setState(() => _kind = LedgerKind.payment),
                        ),
                        const SizedBox(width: 6),
                        ChoiceChip(
                          label: const Text('Old dues'),
                          selected: _kind == LedgerKind.opening,
                          onSelected: (_) => setState(() => _kind = LedgerKind.opening),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  color: HisabiColors.surface,
                  child: Text(
                    'Filtered activity · ${entries.length} entries · Subtotal: ${hidden ? "₹••" : formatPaiseInr(filteredTotal)}',
                    style: HisabiType.label.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Expanded(
                  child: entries.isEmpty
                      ? const EmptyState(icon: HisabiIcons.notebook, title: 'Koi entry nahi mili')
                      : ListView.separated(
                          itemCount: entries.length,
                          separatorBuilder: (_, _) => const Divider(),
                          itemBuilder: (ctx, i) {
                            final e = entries[i];
                            final isPay = e.kind == LedgerKind.payment;
                            return ListTile(
                              onTap: () => context.push('/entries/${e.entryId}?customerId=${e.customerId}'),
                              leading: Icon(
                                isPay ? HisabiIcons.paymentMinus : HisabiIcons.creditPlus,
                                color: isPay ? HisabiColors.paidInk : HisabiColors.creditInk,
                              ),
                              title: Text(nameMap[e.customerId] ?? e.customerId, style: HisabiType.rowName),
                              subtitle: Text(
                                '${formatDayShort(e.businessDay)}${e.note != null ? " · ${e.note}" : ""}',
                                style: HisabiType.label,
                              ),
                              trailing: Text(
                                '${isPay ? "−" : "+"} ${hidden ? "₹••" : formatPaiseInr(e.amountPaise)}',
                                style: HisabiType.rowAmount.copyWith(
                                  color: isPay ? HisabiColors.paidInk : HisabiColors.creditInk,
                                ),
                              ),
                            );
                          },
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
