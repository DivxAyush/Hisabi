import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class DevicesScreen extends ConsumerStatefulWidget {
  const DevicesScreen({super.key});

  @override
  ConsumerState<DevicesScreen> createState() => _DevicesScreenState();
}

class _DevicesScreenState extends ConsumerState<DevicesScreen> {
  List<Map<String, dynamic>> _devices = const [];
  String? _activeWriter;
  int _generation = 1;
  bool _loading = false;
  String? _msg;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final shop = ref.read(activeShopProvider).value;
    if (shop == null || !shop.isBound) return;
    setState(() => _loading = true);
    try {
      final res = await ref.read(apiClientProvider).listDevices(shop.shopId);
      if (mounted) {
        setState(() {
          _activeWriter = res['activeWriterDeviceId'] as String?;
          _generation = (res['writerGeneration'] as int?) ?? 1;
          _devices = (res['devices'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _safeSignOut() async {
    final pending = await ref.read(pendingOutboxCountProvider.future);
    final shop = ref.read(activeShopProvider).value;
    if (!mounted) return;
    if (pending > 0 || (shop != null && !shop.isBound)) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Pending data surakshit rahega'),
          content: Text(
            pending > 0
                ? 'Abhi $pending entries sync nahi hui hain. Sign out karne se local data delete nahi hoga, lekin pehle Sync now chalana behtar hai.'
                : 'Yeh dukaan sirf is phone par hai. Sign out ke baad bhi local ledger surakshit rahega.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
            FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Sign out')),
          ],
        ),
      );
      if (proceed != true) return;
    }

    await ref.read(apiClientProvider).logout();
    if (mounted) {
      setState(() => _msg = 'Session safely signed out. Local data preserved.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final shop = ref.watch(activeShopProvider).value;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(HisabiIcons.back)),
        title: const Text('Connected phone & sign-out'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (shop == null || !shop.isBound)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cloud recovery off hai', style: HisabiType.sectionTitle),
                      const SizedBox(height: 6),
                      const Text('Phone number aur password se cloud sync aur phone handover chalu karein.'),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => context.push('/account/verify?mode=protect'),
                        child: const Text('Recovery on karein'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              Card(
                child: ListTile(
                  leading: const Icon(HisabiIcons.phone, color: HisabiColors.brand),
                  title: Text('Writer generation $_generation'),
                  subtitle: Text('Active writer: ${_activeWriter ?? "This phone"}'),
                ),
              ),
              const SizedBox(height: 12),
              if (_loading) const LinearProgressIndicator(),
              for (final d in _devices)
                Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: const Icon(HisabiIcons.phone),
                    title: Text(d['label'] as String? ?? 'Device'),
                    subtitle: Text('ID: ${d['deviceId']}'),
                    trailing: (d['isActiveWriter'] == true)
                        ? const Chip(label: Text('Active'))
                        : null,
                  ),
                ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => context.push('/account/verify?mode=handover'),
                icon: const Icon(HisabiIcons.phone),
                label: const Text('Naye phone par handover karein'),
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(foregroundColor: HisabiColors.criticalInk),
                onPressed: _safeSignOut,
                icon: const Icon(HisabiIcons.logout),
                label: const Text('Safe sign-out'),
              ),
            ],
            if (_msg != null) ...[
              const SizedBox(height: 12),
              InlineNotice(message: _msg!),
            ],
          ],
        ),
      ),
    );
  }
}
