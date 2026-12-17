import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../core/dates.dart';
import '../../core/errors.dart';
import '../../core/money.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';

class CustomerFormScreen extends ConsumerStatefulWidget {
  const CustomerFormScreen({
    super.key,
    this.customerId,
    this.initialName,
    this.flow = 'customers', // 'customers' | 'credit'
  });

  final String? customerId;
  final String? initialName;
  final String flow;

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends ConsumerState<CustomerFormScreen> {
  final _nameCtrl = TextEditingController();
  final _hintCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _limitCtrl = TextEditingController();
  final _openingCtrl = TextEditingController();
  final _openingNoteCtrl = TextEditingController();

  bool _showMore = false;
  bool _approxDate = false;
  late String _openingDay;
  bool _saving = false;
  bool _confirmedDuplicate = false;
  List<CustomerSummaryView> _duplicates = const [];
  String? _error;

  bool get _isEdit => widget.customerId != null;

  @override
  void initState() {
    super.initState();
    _openingDay = ref.read(clockProvider).todayShopDay();
    if (widget.initialName != null) {
      _nameCtrl.text = widget.initialName!;
    }
    if (_isEdit) {
      Future.microtask(_loadExisting);
    }
  }

  Future<void> _loadExisting() async {
    final shop = await ref.read(ledgerRepositoryProvider).getActiveShop();
    if (shop == null) return;
    final summaries = await ref.read(ledgerRepositoryProvider).getCustomerSummaries(shop.shopId);
    final match = summaries.where((s) => s.customer.customerId == widget.customerId).firstOrNull;
    if (match != null && mounted) {
      setState(() {
        _nameCtrl.text = match.customer.name;
        _hintCtrl.text = match.customer.hint ?? '';
        _phoneCtrl.text = match.customer.phone ?? '';
        if (match.customer.limitPaise != null) {
          _limitCtrl.text = formatPaiseInr(match.customer.limitPaise!, withSymbol: false);
        }
        _showMore = true;
      });
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _hintCtrl.dispose();
    _phoneCtrl.dispose();
    _limitCtrl.dispose();
    _openingCtrl.dispose();
    _openingNoteCtrl.dispose();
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
      final shop = await repo.getActiveShop();
      if (shop == null) return;

      final limitPaise = _limitCtrl.text.trim().isNotEmpty ? parseRupeesStrict(_limitCtrl.text) : null;

      if (_isEdit) {
        await repo.updateCustomer(
          shopId: shop.shopId,
          customerId: widget.customerId!,
          name: _nameCtrl.text,
          hint: _hintCtrl.text,
          phone: _phoneCtrl.text,
          limitPaise: limitPaise,
        );
        ref.read(dataRevisionProvider.notifier).bump();
        if (mounted) context.pop();
        return;
      }

      if (!_confirmedDuplicate) {
        final dups = await repo.findDuplicateCandidates(
          shopId: shop.shopId,
          name: _nameCtrl.text,
          phone: _phoneCtrl.text,
        );
        if (dups.isNotEmpty) {
          setState(() {
            _duplicates = dups;
            _saving = false;
          });
          return;
        }
      }

      final openingPaise =
          _openingCtrl.text.trim().isNotEmpty ? parseRupeesStrict(_openingCtrl.text) : null;
      final noteText = _approxDate
          ? '${_openingNoteCtrl.text.trim().isEmpty ? "Purani copy" : _openingNoteCtrl.text.trim()} (Approx date)'
          : _openingNoteCtrl.text;

      final created = await repo.createCustomer(
        shopId: shop.shopId,
        name: _nameCtrl.text,
        hint: _hintCtrl.text,
        phone: _phoneCtrl.text,
        limitPaise: limitPaise,
        openingPaise: openingPaise,
        openingDay: _openingDay,
        openingNote: openingPaise != null ? noteText : null,
      );

      ref.read(dataRevisionProvider.notifier).bump();
      if (!mounted) return;
      if (widget.flow == 'credit') {
        context.pushReplacement('/entry/credit?customerId=${created.customerId}');
      } else {
        context.pushReplacement('/customers/${created.customerId}');
      }
    } on DomainException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = ref.read(stringsProvider).saveFailed);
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
        ),
        title: Text(_isEdit ? 'Customer sudhaarein' : strings.newCustomer),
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
                        const Icon(HisabiIcons.user, color: HisabiColors.brand),
                        const SizedBox(width: 8),
                        Text(strings.customerNameLabel, style: HisabiType.sectionTitle),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameCtrl,
                      autofocus: !_isEdit,
                      maxLength: 80,
                      onChanged: (_) {
                        if (_duplicates.isNotEmpty) {
                          setState(() {
                            _duplicates = const [];
                            _confirmedDuplicate = false;
                          });
                        }
                      },
                      decoration: InputDecoration(labelText: strings.customerNameLabel),
                    ),
                    if (_duplicates.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Card(
                        color: HisabiColors.amberFill,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Is naam ya number se pehle se customer hai:',
                                style: HisabiType.body.copyWith(
                                  color: HisabiColors.amberInk,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 8),
                              for (final d in _duplicates)
                                ListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: Text('${d.customer.name} (${d.customer.localRef})'),
                                  subtitle: Text(
                                    '${d.customer.hint ?? ""} · Baaki ${formatPaiseInr(d.balancePaise)}',
                                  ),
                                  trailing: TextButton(
                                    onPressed: () {
                                      if (widget.flow == 'credit') {
                                        context.pushReplacement('/entry/credit?customerId=${d.customer.customerId}');
                                      } else {
                                        context.pushReplacement('/customers/${d.customer.customerId}');
                                      }
                                    },
                                    child: const Text('Isi customer ko kholein'),
                                  ),
                                ),
                              OutlinedButton(
                                onPressed: () {
                                  _confirmedDuplicate = true;
                                  _submit();
                                },
                                child: const Text('Alag customer banayein'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () => setState(() => _showMore = !_showMore),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Text(strings.moreDetails, style: HisabiType.body.copyWith(color: HisabiColors.brand)),
                            const SizedBox(width: 4),
                            Icon(
                              _showMore ? Icons.keyboard_arrow_up : HisabiIcons.expand,
                              size: 18,
                              color: HisabiColors.brand,
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showMore) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: _hintCtrl,
                        maxLength: 60,
                        decoration: InputDecoration(labelText: strings.hintLabel),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: InputDecoration(
                          labelText: strings.mobileOptionalLabel,
                          prefixText: '+91 ',
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _limitCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(labelText: strings.limitLabel),
                      ),
                      if (!_isEdit) ...[
                        const SizedBox(height: 14),
                        const Divider(),
                        const SizedBox(height: 10),
                        Text(strings.openingBalanceLabel, style: HisabiType.sectionTitle),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _openingCtrl,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          decoration: InputDecoration(
                            labelText: strings.openingBalanceLabel,
                            prefixText: '₹ ',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  final now = parseBusinessDayUtcMidnight(_openingDay);
                                  final today = parseBusinessDayUtcMidnight(
                                    ref.read(clockProvider).todayShopDay(),
                                  );
                                  final picked = await showDatePicker(
                                    context: context,
                                    initialDate: now,
                                    firstDate: DateTime(2000),
                                    lastDate: today,
                                  );
                                  if (picked != null) {
                                    setState(() {
                                      _openingDay =
                                          '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                                    });
                                  }
                                },
                                icon: const Icon(HisabiIcons.calendar, size: 18),
                                label: Text('Date: ${formatDayShort(_openingDay)}'),
                              ),
                            ),
                          ],
                        ),
                        CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          title: const Text('Exact date yaad nahi'),
                          subtitle: const Text('Aging chuni hui onboarding date se shuru hogi'),
                          value: _approxDate,
                          onChanged: (v) => setState(() => _approxDate = v ?? false),
                        ),
                        TextField(
                          controller: _openingNoteCtrl,
                          maxLength: 240,
                          decoration: const InputDecoration(labelText: 'Purani copy ka note (optional)'),
                        ),
                      ],
                    ],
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
                  onPressed: _saving ? null : _submit,
                  child: Text(
                    _saving
                        ? '...'
                        : (_isEdit
                            ? strings.saveCustomer
                            : (widget.flow == 'credit' ? strings.saveAndWriteCredit : strings.saveCustomer)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
