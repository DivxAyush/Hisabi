import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../core/money.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';

class ShopProfileScreen extends ConsumerStatefulWidget {
  const ShopProfileScreen({super.key});

  @override
  ConsumerState<ShopProfileScreen> createState() => _ShopProfileScreenState();
}

class _ShopProfileScreenState extends ConsumerState<ShopProfileScreen> {
  final _shopCtrl = TextEditingController();
  final _ownerCtrl = TextEditingController();
  bool _loaded = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _shopCtrl.dispose();
    _ownerCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final shop = ref.read(activeShopProvider).value;
    if (_saving || shop == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await ref.read(ledgerRepositoryProvider).updateShopProfile(
            shopId: shop.shopId,
            displayName: _shopCtrl.text,
            ownerName: _ownerCtrl.text,
          );
      ref.read(dataRevisionProvider.notifier).bump();
      triggerBestEffortSync(ref, shop.shopId);
      if (mounted) context.pop();
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final locale = ref.watch(localeProvider);
    final hidden = ref.watch(hideBalancesProvider);
    final haptics = ref.watch(hapticsEnabledProvider);
    final shop = ref.watch(activeShopProvider).value;

    if (shop != null && !_loaded) {
      _shopCtrl.text = shop.displayName;
      _ownerCtrl.text = shop.ownerName ?? '';
      _loaded = true;
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => context.pop(), icon: const Icon(HisabiIcons.back)),
        title: const Text('Shop profile & bhasha'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _shopCtrl,
              maxLength: 80,
              decoration: InputDecoration(labelText: strings.shopNameLabel),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _ownerCtrl,
              maxLength: 60,
              decoration: InputDecoration(labelText: strings.ownerNameLabel),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              InlineNotice(message: _error!, isError: true),
            ],
            const SizedBox(height: 8),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? '...' : 'Save profile'),
            ),
            const SizedBox(height: 20),
            const Text('Bhasha (Language)', style: HisabiType.sectionTitle),
            const SizedBox(height: 8),
            SegmentedButton<AppLocale>(
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(value: AppLocale.romanHindi, label: Text('Roman Hindi')),
                ButtonSegment(value: AppLocale.hindi, label: Text('हिन्दी')),
                ButtonSegment(value: AppLocale.english, label: Text('English')),
              ],
              selected: {locale},
              onSelectionChanged: (s) => ref.read(localeProvider.notifier).setLocale(s.first),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Amounts chhupayein (Privacy)'),
                    value: hidden,
                    onChanged: (_) => ref.read(hideBalancesProvider.notifier).toggle(),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('Save par halka vibration (Haptics)'),
                    value: haptics,
                    onChanged: (v) => ref.read(hapticsEnabledProvider.notifier).setEnabled(v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(HisabiIcons.eye),
                title: Text(strings.outstandingNow),
                trailing: Text(
                  hidden ? '₹••••' : formatPaiseInr(12345650),
                  style: HisabiType.rowAmount,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
