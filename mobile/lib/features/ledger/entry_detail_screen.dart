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

class EntryDetailScreen extends ConsumerStatefulWidget {
  const EntryDetailScreen({
    super.key,
    required this.entryId,
    required this.customerId,
  });

  final String entryId;
  final String customerId;

  @override
  ConsumerState<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends ConsumerState<EntryDetailScreen> {
  bool _showAllocations = false;
  bool _showAudit = false;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final shop = ref.watch(activeShopProvider).value;
    ref.watch(dataRevisionProvider);

    if (shop == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return FutureBuilder<(List<EffectiveEntryModel>, List<LedgerEventModel>, List<AllocationModel>)>(
      future: () async {
        final repo = ref.read(ledgerRepositoryProvider);
        final effs = await repo.getCustomerEffectiveEntries(shop.shopId, widget.customerId);
        final chain = await repo.getEntryAuditChain(shop.shopId, widget.entryId);
        final allocs = await repo.getPaymentAllocations(shop.shopId, widget.entryId);
        return (effs, chain, allocs);
      }(),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final (effs, chain, allocs) = snap.data!;
        final eff = effs.where((e) => e.entryId == widget.entryId).firstOrNull;
        if (eff == null && chain.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Entry')),
            body: EmptyState(
              icon: HisabiIcons.warning,
              title: 'Entry nahi mili',
              actionLabel: 'Back',
              onAction: () => context.pop(),
            ),
          );
        }

        final isPayment = (eff?.kind ?? chain.first.kind) == LedgerKind.payment;
        final amount = eff?.amountPaise ?? chain.last.amountPaise;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () => context.pop(),
              icon: const Icon(HisabiIcons.back),
            ),
            title: Text(isPayment ? strings.receivedPayment : strings.gaveCredit),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              isPayment ? HisabiIcons.paymentMinus : HisabiIcons.creditPlus,
                              color: isPayment ? HisabiColors.paidInk : HisabiColors.creditInk,
                              size: 26,
                            ),
                            const SizedBox(width: 10),
                            MoneyText(
                              paise: amount,
                              style: HisabiType.amountHero.copyWith(
                                color: isPayment ? HisabiColors.paidInk : HisabiColors.creditInk,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (eff != null) ...[
                          _kv('Business day', formatDayShort(eff.businessDay)),
                          _kv('Recorded', '${toShopDay(eff.createdUtc)} ${formatIstTime(eff.createdUtc)}'),
                          if (eff.mode != null) _kv('Mode', eff.mode!.name.toUpperCase()),
                          if (eff.note != null && eff.note!.isNotEmpty) _kv('Note', eff.note!),
                          _kv('Balance after', formatPaiseInr(eff.runningAfterPaise)),
                          _kv('Sync state', eff.syncState),
                          _kv('Entry ID', eff.entryId),
                        ],
                      ],
                    ),
                  ),
                ),
                if (isPayment && allocs.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: ExpansionTile(
                      initiallyExpanded: _showAllocations,
                      onExpansionChanged: (v) => setState(() => _showAllocations = v),
                      leading: const Icon(HisabiIcons.notebook, color: HisabiColors.brand),
                      title: const Text('Kis udhar par jama hua (FIFO)'),
                      children: [
                        for (final a in allocs)
                          ListTile(
                            dense: true,
                            title: Text('Entry ${a.sourceEntryId}'),
                            trailing: Text(
                              formatPaiseInr(a.appliedPaise),
                              style: HisabiType.rowAmount.copyWith(color: HisabiColors.paidInk),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (chain.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: ExpansionTile(
                      initiallyExpanded: _showAudit,
                      onExpansionChanged: (v) => setState(() => _showAudit = v),
                      leading: const Icon(HisabiIcons.history, color: HisabiColors.brand),
                      title: Text('Audit history (${chain.length})'),
                      children: [
                        for (final ev in chain)
                          ListTile(
                            dense: true,
                            title: Text('${ev.eventRole.name.toUpperCase()} · ${formatPaiseInr(ev.amountPaise)}'),
                            subtitle: Text(
                              [
                                '${toShopDay(ev.createdUtc)} ${formatIstTime(ev.createdUtc)}',
                                if (ev.reason != null) ev.reason!,
                                if (ev.note != null) ev.note!,
                              ].join(' · '),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
                if (eff != null) ...[
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.push(
                            '/entries/${eff.entryId}/correct?customerId=${widget.customerId}&mode=edit',
                          ),
                          icon: const Icon(HisabiIcons.edit, size: 18),
                          label: Text(strings.correctEntry),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: HisabiColors.criticalInk,
                            side: const BorderSide(color: HisabiColors.criticalInk),
                          ),
                          onPressed: () => context.push(
                            '/entries/${eff.entryId}/correct?customerId=${widget.customerId}&mode=reverse',
                          ),
                          icon: const Icon(HisabiIcons.undo, size: 18),
                          label: Text(strings.reverseEntry),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k, style: HisabiType.label),
            const SizedBox(width: 12),
            Flexible(
              child: Text(v, textAlign: TextAlign.right, style: HisabiType.body),
            ),
          ],
        ),
      );
}
