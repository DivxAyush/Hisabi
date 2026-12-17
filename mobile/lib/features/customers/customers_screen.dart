import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/phone.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';

enum CustomerTabFilter { pending, settled, all }

enum CustomerSortMode { recent, highest, oldest, name }

class CustomersScreen extends ConsumerStatefulWidget {
  const CustomersScreen({super.key});

  @override
  ConsumerState<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends ConsumerState<CustomersScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  CustomerTabFilter _tab = CustomerTabFilter.pending;
  CustomerSortMode _sort = CustomerSortMode.recent;
  bool _overdueOnly = false;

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

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.tabCustomers),
        actions: [
          IconButton(
            onPressed: () => _showSortFilterSheet(context),
            tooltip: 'Sort & Filter',
            icon: Badge(
              isLabelVisible: _overdueOnly || _sort != CustomerSortMode.recent,
              child: const Icon(HisabiIcons.filters),
            ),
          ),
          IconButton(
            onPressed: () => context.push('/customers/form?flow=customers'),
            tooltip: strings.newCustomer,
            icon: const Icon(HisabiIcons.addCustomer, color: HisabiColors.brand),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: TextField(
                controller: _searchCtrl,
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
                error: (_, _) => EmptyState(
                  icon: HisabiIcons.warning,
                  title: 'Customers load nahi ho paye',
                  actionLabel: 'Retry',
                  onAction: () => ref.read(dataRevisionProvider.notifier).bump(),
                ),
                data: (snap) {
                  if (snap == null) return const SizedBox.shrink();
                  final all = snap.customerSummaries;

                  // Detect duplicate normalized names in shop for automatic localRef disambiguation
                  final nameCounts = <String, int>{};
                  for (final s in all) {
                    nameCounts[s.customer.normalizedName] =
                        (nameCounts[s.customer.normalizedName] ?? 0) + 1;
                  }

                  final pendingList = all.where((s) => s.balancePaise > 0).toList();
                  final settledList = all.where((s) => s.balancePaise == 0 && s.hasAnyHistory).toList();

                  final base = switch (_tab) {
                    CustomerTabFilter.pending => pendingList,
                    CustomerTabFilter.settled => settledList,
                    CustomerTabFilter.all => all,
                  };

                  final normQ = normalizeSearchText(_query);
                  final digitsQ = _query.replaceAll(RegExp(r'\D'), '');

                  final filtered = base.where((s) {
                    if (_overdueOnly &&
                        s.bucket != AgingBucket.overdue &&
                        s.bucket != AgingBucket.critical) {
                      return false;
                    }
                    if (normQ.isEmpty) return true;
                    final c = s.customer;
                    return c.normalizedName.contains(normQ) ||
                        (c.hint?.toLowerCase().contains(normQ) ?? false) ||
                        (digitsQ.isNotEmpty && (c.phone?.contains(digitsQ) ?? false));
                  }).toList();

                  filtered.sort((a, b) {
                    switch (_sort) {
                      case CustomerSortMode.recent:
                        return b.customer.lastRecordedUtc.compareTo(a.customer.lastRecordedUtc);
                      case CustomerSortMode.highest:
                        final cmp = b.balancePaise.compareTo(a.balancePaise);
                        return cmp != 0 ? cmp : a.customer.customerId.compareTo(b.customer.customerId);
                      case CustomerSortMode.oldest:
                        final dA = a.oldestUnpaidDay ?? '9999-12-31';
                        final dB = b.oldestUnpaidDay ?? '9999-12-31';
                        final cmp = dA.compareTo(dB);
                        return cmp != 0 ? cmp : a.customer.customerId.compareTo(b.customer.customerId);
                      case CustomerSortMode.name:
                        final cmp = a.customer.normalizedName.compareTo(b.customer.normalizedName);
                        return cmp != 0 ? cmp : a.customer.customerId.compareTo(b.customer.customerId);
                    }
                  });

                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: SegmentedButton<CustomerTabFilter>(
                                showSelectedIcon: false,
                                segments: [
                                  ButtonSegment(
                                    value: CustomerTabFilter.pending,
                                    label: Text('${strings.filterPending} (${pendingList.length})'),
                                  ),
                                  ButtonSegment(
                                    value: CustomerTabFilter.settled,
                                    label: Text('${strings.filterSettled} (${settledList.length})'),
                                  ),
                                  ButtonSegment(
                                    value: CustomerTabFilter.all,
                                    label: Text('${strings.filterAll} (${all.length})'),
                                  ),
                                ],
                                selected: {_tab},
                                onSelectionChanged: (s) => setState(() => _tab = s.first),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (_overdueOnly)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                          child: Row(
                            children: [
                              InputChip(
                                label: const Text('Overdue only'),
                                onDeleted: () => setState(() => _overdueOnly = false),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: filtered.isEmpty
                            ? EmptyState(
                                icon: HisabiIcons.customers,
                                title: all.isEmpty
                                    ? strings.newCustomer
                                    : (_query.isNotEmpty ? 'Koi customer nahi mila' : strings.allClearPrompt),
                                actionLabel: all.isEmpty ? strings.newCustomer : null,
                                onAction: all.isEmpty
                                    ? () => context.push('/customers/form?flow=customers')
                                    : null,
                              )
                            : ListView.separated(
                                itemCount: filtered.length,
                                separatorBuilder: (_, _) => const Divider(),
                                itemBuilder: (context, idx) {
                                  final s = filtered[idx];
                                  final isDup = (nameCounts[s.customer.normalizedName] ?? 0) > 1;
                                  return CustomerRow(
                                    key: ValueKey(s.customer.customerId),
                                    summary: s,
                                    strings: strings,
                                    hidden: hidden,
                                    showDuplicateRef: isDup,
                                    onTap: () => context.push('/customers/${s.customer.customerId}'),
                                  );
                                },
                              ),
                      ),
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

  void _showSortFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Sort & Filter', style: HisabiType.sectionTitle),
              const SizedBox(height: 12),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Overdue / Critical only'),
                value: _overdueOnly,
                onChanged: (v) {
                  setState(() => _overdueOnly = v);
                  setSheetState(() {});
                },
              ),
              const Divider(),
              for (final mode in CustomerSortMode.values)
                RadioListTile<CustomerSortMode>(
                  contentPadding: EdgeInsets.zero,
                  title: Text(switch (mode) {
                    CustomerSortMode.recent => 'Haal ki entry (Recent)',
                    CustomerSortMode.highest => 'Sabse zyada baaki',
                    CustomerSortMode.oldest => 'Sabse purana baaki',
                    CustomerSortMode.name => 'Naam (A–Z)',
                  }),
                  value: mode,
                  groupValue: _sort,
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _sort = v);
                      Navigator.pop(ctx);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
