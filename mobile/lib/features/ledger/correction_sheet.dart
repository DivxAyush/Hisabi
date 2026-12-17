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

class CorrectionScreen extends ConsumerStatefulWidget {
  const CorrectionScreen({
    super.key,
    required this.entryId,
    required this.customerId,
    this.mode = 'edit', // 'edit' | 'reverse'
  });

  final String entryId;
  final String customerId;
  final String mode;

  @override
  ConsumerState<CorrectionScreen> createState() => _CorrectionScreenState();
}

class _CorrectionScreenState extends ConsumerState<CorrectionScreen> {
  final _amountCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();
  PaymentMode? _payMode;
  EffectiveEntryModel? _target;
  String? _shopId;
  bool _saving = false;
  String? _error;

  bool get _isEdit => widget.mode == 'edit';

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    final repo = ref.read(ledgerRepositoryProvider);
    final shop = await repo.getActiveShop();
    if (shop == null) return;
    final effs = await repo.getCustomerEffectiveEntries(shop.shopId, widget.customerId);
    final target = effs.where((e) => e.entryId == widget.entryId).firstOrNull;
    if (mounted && target != null) {
      setState(() {
        _shopId = shop.shopId;
        _target = target;
        _amountCtrl.text = formatPaiseInr(target.amountPaise, withSymbol: false).replaceAll(',', '');
        _noteCtrl.text = target.note ?? '';
        _payMode = target.mode;
        if (!_isEdit) _reasonCtrl.text = 'Galat entry wapas li';
      });
    }
  }

  @override
  void dispose() {
    _amountCtrl.dispose();
    _noteCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || _shopId == null || _target == null) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final repo = ref.read(ledgerRepositoryProvider);
      final newPaise = _isEdit ? parseRupeesStrict(_amountCtrl.text) : null;
      await repo.reverseOrCorrectEntry(
        shopId: _shopId!,
        customerId: widget.customerId,
        targetEntryId: widget.entryId,
        reason: _reasonCtrl.text.trim().isEmpty ? 'Sudhaar' : _reasonCtrl.text,
        replacementAmountPaise: newPaise,
        replacementNote: _isEdit ? _noteCtrl.text : null,
        replacementMode: _payMode,
        isCorrection: _isEdit,
      );
      ref.read(dataRevisionProvider.notifier).bump();
      triggerBestEffortSync(ref, _shopId!);
      if (mounted) {
        context.pop();
        context.pop();
      }
    } on DomainException catch (e) {
      String msg = e.message;
      if (e.code == 'OVERPAYMENT' && e.details?['impactedPaymentId'] != null) {
        msg = 'Is badlaav se aage ki payment (${e.details!['impactedPaymentId']}) baaki se zyada ho jayegi. Pehle us payment ko sudhaarein.';
      }
      setState(() {
        _error = msg;
        _saving = false;
      });
    } catch (_) {
      setState(() {
        _error = ref.read(stringsProvider).saveFailed;
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final t = _target;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.back),
        ),
        title: Text(_isEdit ? strings.correctEntry : strings.reverseEntry),
      ),
      body: t == null
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        children: [
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Pehle (Original)', style: HisabiType.label),
                                  Text(
                                    formatPaiseInr(t.amountPaise),
                                    style: HisabiType.rowAmount,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (_isEdit) ...[
                            TextField(
                              controller: _amountCtrl,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              decoration: const InputDecoration(
                                labelText: 'Ab (Nayi rakam ₹)',
                                prefixText: '₹ ',
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextField(
                              controller: _noteCtrl,
                              maxLength: 240,
                              decoration: const InputDecoration(labelText: 'Note'),
                            ),
                            if (t.kind == LedgerKind.payment) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                children: [
                                  for (final m in PaymentMode.values)
                                    ChoiceChip(
                                      label: Text(m.name.toUpperCase()),
                                      selected: _payMode == m,
                                      onSelected: (sel) => setState(() => _payMode = sel ? m : null),
                                    ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 10),
                          ],
                          TextField(
                            controller: _reasonCtrl,
                            maxLength: 120,
                            decoration: const InputDecoration(
                              labelText: 'Badlaav ki wajah (Reason)',
                              hintText: 'Jaise: Galat rakam likhi gayi',
                            ),
                          ),
                          const SizedBox(height: 8),
                          const InlineNotice(
                            message: 'Purani entry aur uska badlaav dono audit history mein surakshit rahenge.',
                          ),
                          if (_error != null) ...[
                            const SizedBox(height: 10),
                            InlineNotice(message: _error!, isError: true),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: _isEdit ? HisabiColors.brand : HisabiColors.criticalInk,
                        ),
                        onPressed: _saving ? null : _submit,
                        child: Text(_saving ? '...' : (_isEdit ? 'Sudhaar save karein' : 'Entry reverse karein')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
