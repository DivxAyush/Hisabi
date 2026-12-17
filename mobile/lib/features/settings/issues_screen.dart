import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class IssuesScreen extends ConsumerStatefulWidget {
  const IssuesScreen({super.key, this.reason});

  final String? reason;

  @override
  ConsumerState<IssuesScreen> createState() => _IssuesScreenState();
}

class _IssuesScreenState extends ConsumerState<IssuesScreen> {
  String? _status;

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(activeShopProvider).value;
    final db = ref.watch(databaseProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.go('/home'), icon: const Icon(HisabiIcons.back)),
        title: const Text('Data needs attention'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InlineNotice(
              isError: true,
              message: switch (widget.reason) {
                'missing_shop_db' =>
                  'Purane hisaab ka database file missing ya unlock nahi ho paya. Naya khali shop nahi banaya gaya hai.',
                'duplicate_account_shop' =>
                  'Is mobile number par pehle se ek alag dukaan judi hai. Dono ko merge nahi kiya gaya.',
                _ => 'Sync ya writer state mein review zaruri hai.',
              },
            ),
            const SizedBox(height: 16),
            if (shop != null)
              FutureBuilder(
                future: (db.select(db.outbox)
                      ..where((t) => t.shopId.equals(shop.shopId) & t.status.equals('blocked')))
                    .get(),
                builder: (context, snap) {
                  final blocked = snap.data ?? const [];
                  if (blocked.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Card(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(14),
                          child: Text('Blocked operations', style: HisabiType.sectionTitle),
                        ),
                        for (final op in blocked) ...[
                          const Divider(),
                          ListTile(
                            title: Text('Op #${op.localSeq} (${op.opId})'),
                            subtitle: Text('Reason: ${op.safeErrorCode ?? "CONFLICT"}'),
                          ),
                        ],
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () async {
                if (shop != null) {
                  final repaired = await ref
                      .read(ledgerRepositoryProvider)
                      .repairDerivedProjectionsIfNeeded(shop.shopId);
                  ref.read(dataRevisionProvider.notifier).bump();
                  setState(() {
                    _status = repaired
                        ? 'Derived balances immutable entries se dubara verify aur repair kiye gaye.'
                        : 'Local ledger calculations bilkul sahi hain.';
                  });
                } else {
                  context.go('/boot');
                }
              },
              icon: const Icon(HisabiIcons.shieldCheck),
              label: const Text('Verify & Repair Local Totals'),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => context.push('/restore'),
              icon: const Icon(HisabiIcons.history),
              label: const Text('Protected .hisabi Copy / Cloud Restore'),
            ),
            if (_status != null) ...[
              const SizedBox(height: 12),
              InlineNotice(message: _status!),
            ],
          ],
        ),
      ),
    );
  }
}
