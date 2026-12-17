import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/errors.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';

class CreateShopScreen extends ConsumerStatefulWidget {
  const CreateShopScreen({super.key});

  @override
  ConsumerState<CreateShopScreen> createState() => _CreateShopScreenState();
}

class _CreateShopScreenState extends ConsumerState<CreateShopScreen> {
  final _shopController = TextEditingController();
  final _ownerController = TextEditingController();
  bool _showOptional = false;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _shopController.dispose();
    _ownerController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(ledgerRepositoryProvider);
      await repo.createShopOffline(
        displayName: _shopController.text,
        ownerName: _ownerController.text.isEmpty ? null : _ownerController.text,
      );
      ref.read(dataRevisionProvider.notifier).bump();
      if (mounted) {
        context.go('/home?justCreated=1');
      }
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = ref.read(stringsProvider).shopSaveFailed);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.back),
          tooltip: 'Back',
        ),
        title: Text(strings.shopSetupTitle),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: HisabiColors.paidFill,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(HisabiIcons.shop, color: HisabiColors.brand, size: 24),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(strings.shopNameLabel, style: HisabiType.sectionTitle),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _shopController,
                      autofocus: true,
                      maxLength: 80,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => _submit(),
                      decoration: InputDecoration(
                        labelText: strings.shopNameLabel,
                        hintText: strings.shopNameExample,
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      InlineNotice(message: _error!, isError: true),
                    ],
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => setState(() => _showOptional = !_showOptional),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Text(strings.moreDetails, style: HisabiType.body.copyWith(color: HisabiColors.brand)),
                            const SizedBox(width: 4),
                            Icon(
                              _showOptional ? Icons.keyboard_arrow_up : HisabiIcons.expand,
                              size: 18,
                              color: HisabiColors.brand,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showOptional) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _ownerController,
                        maxLength: 60,
                        decoration: InputDecoration(labelText: strings.ownerNameLabel),
                      ),
                    ],
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: HisabiColors.surface,
                        borderRadius: BorderRadius.circular(HisabiRadii.control),
                        border: Border.all(color: HisabiColors.divider),
                      ),
                      child: const Row(
                        children: [
                          Icon(HisabiIcons.wallet, size: 18, color: HisabiColors.muted),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text('INR (₹) · Asia/Kolkata (IST)', style: HisabiType.label),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _saving ? null : _submit,
                  child: Text(_saving ? '...' : strings.startCta),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
