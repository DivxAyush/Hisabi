import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/phone.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class QuickPickerScreen extends ConsumerStatefulWidget {
  const QuickPickerScreen({super.key, this.mode = 'credit', this.focusSearch = false});

  final String mode; // 'credit' | 'payment'
  final bool focusSearch;

  @override
  ConsumerState<QuickPickerScreen> createState() => _QuickPickerScreenState();
}

class _QuickPickerScreenState extends ConsumerState<QuickPickerScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final hidden = ref.watch(hideBalancesProvider);
    final snapAsync = ref.watch(liveSnapshotProvider);
    final isPayment = widget.mode == 'payment';

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.close),
          tooltip: 'Close',
        ),
        title: Text(isPayment ? strings.whoPaid : strings.whoGaveCredit),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: TextField(
                controller: _searchCtrl,
                autofocus: widget.focusSearch,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(HisabiIcons.search, size: 20),
                  hintText: strings.searchNameHint,
                  suffixIcon: _query.isNotEmpty
                      ? IconButton(
                          onPressed: () {
                            _searchCtrl.clear();
                            setState(() => _query = '');
                          },
                          icon: const Icon(HisabiIcons.close, size: 18),
                        )
                      : null,
                ),
              ),
            ),
            Expanded(
              child: snapAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => const EmptyState(icon: HisabiIcons.warning, title: 'Search unavailable'),
                data: (snap) {
                  if (snap == null) return const SizedBox.shrink();
                  final normQ = normalizeSearchText(_query);
                  final digitsQ = _query.replaceAll(RegExp(r'\D'), '');

                  final sorted = [...snap.customerSummaries]
                    ..sort((a, b) => b.customer.lastRecordedUtc.compareTo(a.customer.lastRecordedUtc));

                  final filtered = sorted.where((s) {
                    if (isPayment && normQ.isEmpty && s.balancePaise <= 0) return false;
                    if (normQ.isEmpty) return true;
                    final c = s.customer;
                    final nameMatch = c.normalizedName.contains(normQ);
                    final hintMatch = (c.hint?.toLowerCase().contains(normQ) ?? false);
                    final phoneMatch = digitsQ.isNotEmpty && (c.phone?.contains(digitsQ) ?? false);
                    return nameMatch || hintMatch || phoneMatch;
                  }).toList(growable: false);

                  final trimmedQuery = _query.trim();
                  final showAddNamed = !isPayment && trimmedQuery.isNotEmpty;

                  if (filtered.isEmpty && !showAddNamed) {
                    return EmptyState(
                      icon: HisabiIcons.customers,
                      title: isPayment ? strings.allClearPrompt : strings.newCustomer,
                      actionLabel: isPayment ? null : strings.newCustomer,
                      onAction: isPayment ? null : () => context.push('/customers/form?flow=credit'),
                    );
                  }

                  return ListView(
                    children: [
                      if (showAddNamed)
                        ListTile(
                          leading: const CircleAvatar(
                            backgroundColor: HisabiColors.paidFill,
                            child: Icon(HisabiIcons.addCustomer, color: HisabiColors.brand, size: 20),
                          ),
                          title: Text(
                            strings.addNamedPerson(trimmedQuery),
                            style: HisabiType.rowName.copyWith(color: HisabiColors.brand),
                          ),
                          onTap: () {
                            final encoded = Uri.encodeComponent(trimmedQuery);
                            context.pushReplacement('/customers/form?flow=credit&name=$encoded');
                          },
                        ),
                      for (final s in filtered) ...[
                        if (isPayment && s.balancePaise == 0)
                          ListTile(
                            enabled: false,
                            title: Text(s.customer.name, style: HisabiType.rowName.copyWith(color: HisabiColors.muted)),
                            subtitle: Text(strings.settledLabel, style: HisabiType.label),
                            trailing: const Icon(HisabiIcons.settled, color: HisabiColors.paidInk, size: 18),
                          )
                        else
                          CustomerRow(
                            summary: s,
                            strings: strings,
                            hidden: hidden,
                            onTap: () {
                              final route = isPayment
                                  ? '/entry/payment?customerId=${s.customer.customerId}'
                                  : '/entry/credit?customerId=${s.customer.customerId}';
                              context.pushReplacement(route);
                            },
                          ),
                        const Divider(),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
