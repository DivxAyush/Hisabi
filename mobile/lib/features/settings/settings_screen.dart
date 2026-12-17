import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dates.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final shop = ref.watch(activeShopProvider).value;
    final syncSummary = ref.watch(syncStatusSummaryProvider).value;

    final syncLabel = syncSummary != null
        ? strings.syncLabel(syncSummary.state, pendingCount: syncSummary.pending)
        : strings.syncLabel(SyncLabelState.phoneOnly);

    final backupSubtitle = syncSummary?.lastBackup != null
        ? 'Verified ${toShopDay(syncSummary!.lastBackup!)}'
        : 'Koi verified server backup abhi nahi';

    return Scaffold(
      appBar: AppBar(title: Text(strings.tabSettings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (shop != null)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: HisabiColors.paidFill,
                    child: Icon(HisabiIcons.shop, color: HisabiColors.brand),
                  ),
                  title: Text(shop.displayName, style: HisabiType.sectionTitle),
                  subtitle: Text(
                    syncSummary?.lastAck != null
                        ? '$syncLabel · Last sync ${formatIstTime(syncSummary!.lastAck!)}'
                        : syncLabel,
                    style: HisabiType.label,
                  ),
                  trailing: const Icon(HisabiIcons.edit),
                  onTap: () => context.push('/settings/shop'),
                ),
              ),
            const SizedBox(height: 16),
            _sectionHeader('Dukaan'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(HisabiIcons.shop),
                    title: const Text('Shop profile & bhasha'),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/settings/shop'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(HisabiIcons.language),
                    title: const Text('Bhasha (Language)'),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/settings/shop'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionHeader('Roz ka kaam'),
            Card(
              child: ListTile(
                leading: const Icon(HisabiIcons.bell),
                title: const Text('Recovery reminders'),
                trailing: const Icon(HisabiIcons.forward),
                onTap: () => context.push('/settings/reminders'),
              ),
            ),
            const SizedBox(height: 16),
            _sectionHeader('Data aur suraksha'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(HisabiIcons.cloudCheck),
                    title: const Text('Sync aur backup status'),
                    subtitle: Text('$syncLabel · $backupSubtitle', style: HisabiType.label),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/settings/protection'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(HisabiIcons.history),
                    title: const Text('Backup & Restore'),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/restore'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(HisabiIcons.lock),
                    title: const Text('App lock & PIN'),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/settings/security'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(HisabiIcons.phone),
                    title: const Text('Connected phone & sign-out'),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/settings/devices'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _sectionHeader('Madad'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(HisabiIcons.pdf),
                    title: const Text('Export PDF / Excel'),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/export'),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(HisabiIcons.help),
                    title: const Text('Help, privacy & About'),
                    trailing: const Icon(HisabiIcons.forward),
                    onTap: () => context.push('/help'),
                  ),
                ],
              ),
            ),
            if ((syncSummary?.reconciliation ?? 'clean') != 'clean') ...[
              const SizedBox(height: 16),
              InlineNotice(
                message: 'Sync ya writer state mein review zaruri hai.',
                isError: true,
                actionLabel: 'Check',
                onAction: () => context.push('/recovery/issues'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(title, style: HisabiType.label.copyWith(fontWeight: FontWeight.w700)),
      );
}
