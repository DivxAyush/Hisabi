import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dates.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class ProtectionScreen extends ConsumerStatefulWidget {
  const ProtectionScreen({super.key});

  @override
  ConsumerState<ProtectionScreen> createState() => _ProtectionScreenState();
}

class _ProtectionScreenState extends ConsumerState<ProtectionScreen> {
  bool _syncing = false;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final shop = ref.watch(activeShopProvider).value;
    final syncSummary = ref.watch(syncStatusSummaryProvider).value;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(HisabiIcons.back)),
        title: const Text('Sync aur backup status'),
      ),
      body: SafeArea(
        child: shop == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  InlineNotice(message: strings.syncWarningBeforeLoss),
                  const SizedBox(height: 14),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(HisabiIcons.phone, color: HisabiColors.brand),
                          title: const Text('Phone (Local commit)', style: HisabiType.rowName),
                          subtitle: Text(
                            syncSummary?.lastCommit != null
                                ? 'Saved ${toShopDay(syncSummary!.lastCommit!)} ${formatIstTime(syncSummary.lastCommit!)}'
                                : 'No commits yet',
                            style: HisabiType.label,
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: Icon(
                            shop.isBound ? HisabiIcons.cloudCheck : HisabiIcons.cloudOff,
                            color: shop.isBound ? HisabiColors.paidInk : HisabiColors.amberInk,
                          ),
                          title: const Text('Cloud sync', style: HisabiType.rowName),
                          subtitle: Text(
                            [
                              if (syncSummary != null)
                                strings.syncLabel(syncSummary.state, pendingCount: syncSummary.pending),
                              if (syncSummary?.lastAck != null)
                                'Last ack ${toShopDay(syncSummary!.lastAck!)} ${formatIstTime(syncSummary.lastAck!)}',
                            ].join(' · '),
                            style: HisabiType.label,
                          ),
                          trailing: shop.isBound
                              ? TextButton(
                                  onPressed: _syncing
                                      ? null
                                      : () async {
                                          setState(() => _syncing = true);
                                          await triggerBestEffortSync(ref, shop.shopId);
                                          if (mounted) setState(() => _syncing = false);
                                        },
                                  child: Text(_syncing ? '...' : 'Sync now'),
                                )
                              : TextButton(
                                  onPressed: () => context.push('/account/verify?mode=protect'),
                                  child: const Text('Recovery on karein'),
                                ),
                        ),
                        const Divider(),
                        ListTile(
                          leading: Icon(
                            HisabiIcons.shieldCheck,
                            color: syncSummary?.lastBackup != null
                                ? HisabiColors.paidInk
                                : HisabiColors.muted,
                          ),
                          title: const Text('Independent server backup', style: HisabiType.rowName),
                          subtitle: Text(
                            syncSummary?.lastBackup != null
                                ? 'Restore-tested ${toShopDay(syncSummary!.lastBackup!)}'
                                : 'Abhi koi verified restore-tested backup nahi hai (local sync se backup alag hota hai)',
                            style: HisabiType.label,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: () => context.push('/restore'),
                    icon: const Icon(HisabiIcons.history),
                    label: const Text('Protected local copy (.hisabi) & Restore'),
                  ),
                ],
              ),
      ),
    );
  }
}
