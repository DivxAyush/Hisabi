import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/ledger_engine.dart';
import '../../domain/models.dart';

class ReminderSettingsScreen extends ConsumerStatefulWidget {
  const ReminderSettingsScreen({super.key});

  @override
  ConsumerState<ReminderSettingsScreen> createState() => _ReminderSettingsScreenState();
}

class _ReminderSettingsScreenState extends ConsumerState<ReminderSettingsScreen> {
  bool _enabled = false;
  int _timeMinutes = 540;
  bool _privateNotification = true;
  final _firstCtrl = TextEditingController(text: '8');
  final _overdueCtrl = TextEditingController(text: '16');
  final _criticalCtrl = TextEditingController(text: '31');
  bool _loaded = false;
  String? _error;
  String? _savedMsg;

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final shop = await ref.read(ledgerRepositoryProvider).getActiveShop();
    if (shop == null) return;
    final s = await ref.read(ledgerRepositoryProvider).getShopReminderSettings(shop.shopId);
    if (mounted && !_loaded) {
      setState(() {
        _enabled = s.enabled;
        _timeMinutes = s.timeMinutes;
        _privateNotification = s.privateNotification;
        _firstCtrl.text = s.firstDays.toString();
        _overdueCtrl.text = s.overdueDays.toString();
        _criticalCtrl.text = s.criticalDays.toString();
        _loaded = true;
      });
    }
  }

  @override
  void dispose() {
    _firstCtrl.dispose();
    _overdueCtrl.dispose();
    _criticalCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final shop = await ref.read(ledgerRepositoryProvider).getActiveShop();
    if (shop == null) return;
    setState(() {
      _error = null;
      _savedMsg = null;
    });
    try {
      final f = int.tryParse(_firstCtrl.text.trim()) ?? 0;
      final o = int.tryParse(_overdueCtrl.text.trim()) ?? 0;
      final c = int.tryParse(_criticalCtrl.text.trim()) ?? 0;
      validateThresholds(ThresholdsConfig(first: f, overdue: o, critical: c));

      if (_enabled) {
        final notif = ref.read(notificationServiceProvider);
        await notif.init();
        await notif.requestPermissionIfNeeded();
      }

      final settings = ShopReminderSettingsModel(
        enabled: _enabled,
        timeMinutes: _timeMinutes,
        firstDays: f,
        overdueDays: o,
        criticalDays: c,
        privateNotification: _privateNotification,
      );
      await ref.read(ledgerRepositoryProvider).updateShopReminderSettings(shop.shopId, settings);
      final live = await ref.read(ledgerRepositoryProvider).getLiveSnapshot(shop.shopId);
      await ref.read(notificationServiceProvider).syncSchedule(
            shopId: shop.shopId,
            settings: settings,
            snapshot: live,
            clock: ref.read(clockProvider),
            skipOsCallsInTest: true,
          );
      ref.read(dataRevisionProvider.notifier).bump();
      setState(() => _savedMsg = 'Reminder settings save ho gayi.');
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final hour = (_timeMinutes ~/ 60).toString().padLeft(2, '0');
    final min = (_timeMinutes % 60).toString().padLeft(2, '0');

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(HisabiIcons.back)),
        title: const Text('Recovery reminders'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Daily owner reminder'),
                    subtitle: const Text('Roz ek baar purane baaki ki yaad dilayenge.'),
                    value: _enabled,
                    onChanged: (v) => setState(() => _enabled = v),
                  ),
                  const Divider(),
                  ListTile(
                    leading: const Icon(HisabiIcons.clock),
                    title: const Text('Reminder time'),
                    trailing: Text('$hour:$min', style: HisabiType.rowAmount),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: TimeOfDay(hour: _timeMinutes ~/ 60, minute: _timeMinutes % 60),
                      );
                      if (picked != null) {
                        setState(() => _timeMinutes = picked.hour * 60 + picked.minute);
                      }
                    },
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('Private notification'),
                    subtitle: const Text('Lock screen par kisi customer ka naam ya rakam nahi dikhegi.'),
                    value: _privateNotification,
                    onChanged: (v) => setState(() => _privateNotification = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Aging thresholds (days)', style: HisabiType.sectionTitle),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _firstCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Reminder'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _overdueCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Overdue'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _criticalCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Critical'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => setState(() {
                  _firstCtrl.text = '8';
                  _overdueCtrl.text = '16';
                  _criticalCtrl.text = '31';
                }),
                child: const Text('Reset defaults (8 / 16 / 31)'),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              InlineNotice(message: _error!, isError: true),
            ],
            if (_savedMsg != null) ...[
              const SizedBox(height: 8),
              InlineNotice(message: _savedMsg!),
            ],
            const SizedBox(height: 12),
            FilledButton(onPressed: _save, child: const Text('Save reminder settings')),
          ],
        ),
      ),
    );
  }
}
