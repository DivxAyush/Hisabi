import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../app/providers.dart';
import '../../core/dates.dart';
import '../../core/errors.dart';
import '../../core/money.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';

class CreditEntryScreen extends ConsumerStatefulWidget {
  const CreditEntryScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<CreditEntryScreen> createState() => _CreditEntryScreenState();
}

class _CreditEntryScreenState extends ConsumerState<CreditEntryScreen> {
  static const Uuid _uuid = Uuid();

  String _draft = '';
  final _noteCtrl = TextEditingController();
  bool _editingNote = false;
  late String _selectedDay;
  late String _draftOpId;
  bool _committing = false;
  String? _error;

  final List<({String entryId, int paise})> _committedStrip = [];
  CustomerSummaryView? _customerSummary;
  String? _shopId;

  @override
  void initState() {
    super.initState();
    _selectedDay = ref.read(clockProvider).todayShopDay();
    _draftOpId = 'op_${_uuid.v4().replaceAll('-', '')}';
    Future.microtask(_loadCustomer);
  }

  Future<void> _loadCustomer() async {
    final repo = ref.read(ledgerRepositoryProvider);
    final shop = await repo.getActiveShop();
    if (shop == null) return;
    final summaries = await repo.getCustomerSummaries(shop.shopId);
    final match = summaries.where((s) => s.customer.customerId == widget.customerId).firstOrNull;
    if (mounted) {
      setState(() {
        _shopId = shop.shopId;
        _customerSummary = match;
      });
    }
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  int? get _parsedDraftPaise {
    if (_draft.isEmpty || _draft.endsWith('.')) return null;
    try {
      return parseRupeesStrict(_draft);
    } catch (_) {
      return null;
    }
  }

  void _onDigit(String d) {
    if (_committing) return;
    if (_draft.contains('.')) {
      final frac = _draft.split('.')[1];
      if (frac.length >= 2) return;
    }
    if (_draft.length >= 12) return;
    setState(() {
      _draft = _draft == '0' ? d : '$_draft$d';
      _error = null;
    });
  }

  void _onDecimal() {
    if (_committing || _draft.contains('.')) return;
    setState(() {
      _draft = _draft.isEmpty ? '0.' : '$_draft.';
      _error = null;
    });
  }

  void _onBackspace() {
    if (_committing || _draft.isEmpty) return;
    setState(() {
      _draft = _draft.substring(0, _draft.length - 1);
      _error = null;
    });
  }

  Future<bool> _confirmLimitWarningIfNeeded(int currentBal, int addingPaise, int? limitPaise) async {
    if (limitPaise == null) return true;
    final proposed = currentBal + addingPaise;
    if (proposed <= limitPaise) return true;
    final excess = proposed - limitPaise;

    final proceed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Warning limit se zyada'),
        content: Text(
          'Pehle: ${formatPaiseInr(currentBal)}\n'
          'Naya total: ${formatPaiseInr(proposed)}\n'
          'Limit se zyada: ${formatPaiseInr(excess)}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Back')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Phir bhi jodein')),
        ],
      ),
    );
    return proceed == true;
  }

  Future<void> _commit({required bool stayOpen}) async {
    if (_committing || _shopId == null || _customerSummary == null) return;
    final amt = _parsedDraftPaise;
    if (amt == null) {
      if (!stayOpen && _draft.isEmpty && _committedStrip.isNotEmpty) {
        context.pop();
        return;
      }
      setState(() => _error = 'Sahi rakam daalein.');
      return;
    }

    setState(() {
      _committing = true;
      _error = null;
    });

    try {
      final allowed = await _confirmLimitWarningIfNeeded(
        _customerSummary!.balancePaise,
        amt,
        _customerSummary!.customer.limitPaise,
      );
      if (!allowed) {
        if (mounted) setState(() => _committing = false);
        return;
      }

      final repo = ref.read(ledgerRepositoryProvider);
      final res = await repo.addLedgerEntry(
        shopId: _shopId!,
        customerId: widget.customerId,
        kind: LedgerKind.credit,
        amountPaise: amt,
        businessDay: _selectedDay,
        note: _noteCtrl.text,
        opId: _draftOpId,
      );

      if (ref.read(hapticsEnabledProvider)) {
        HapticFeedback.lightImpact();
      }

      ref.read(dataRevisionProvider.notifier).bump();
      triggerBestEffortSync(ref, _shopId!);

      if (!mounted) return;

      if (stayOpen) {
        await _loadCustomer();
        setState(() {
          _committedStrip.add((entryId: res.entry.entryId, paise: amt));
          _draft = '';
          _noteCtrl.clear();
          _editingNote = false;
          _draftOpId = 'op_${_uuid.v4().replaceAll('-', '')}';
          _committing = false;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            duration: const Duration(seconds: 8),
            content: Text('${formatPaiseInr(amt)} udhar joda · ${formatPaiseInr(res.newBalancePaise)} baaki'),
            action: SnackBarAction(
              label: ref.read(stringsProvider).undo,
              onPressed: () async {
                await repo.reverseOrCorrectEntry(
                  shopId: _shopId!,
                  customerId: widget.customerId,
                  targetEntryId: res.entry.entryId,
                  reason: 'Quick undo',
                );
                ref.read(dataRevisionProvider.notifier).bump();
              },
            ),
          ),
        );
        context.pop();
      }
    } on DomainException catch (e) {
      setState(() {
        _error = e.message;
        _committing = false;
      });
    } catch (_) {
      setState(() {
        _error = ref.read(stringsProvider).saveFailed;
        _committing = false;
      });
    }
  }

  Future<bool> _handleBack() async {
    if (_draft.isEmpty && _noteCtrl.text.trim().isEmpty) return true;
    final discard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Likha hua rakam save nahi hua'),
        content: Text(
          _committedStrip.isNotEmpty
              ? 'Save & next se jodi gayi entries save rahengi. Kya abhi wala draft chhodna hai?'
              : 'Kya bina save kiye band karna hai?',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep editing')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Discard draft')),
        ],
      ),
    );
    return discard == true;
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final cust = _customerSummary?.customer;
    final prevBal = _customerSummary?.balancePaise ?? 0;
    final draftPaise = _parsedDraftPaise;
    final today = ref.watch(clockProvider).todayShopDay();
    final isBackdated = _selectedDay != today;

    return PopScope(
      canPop: _draft.isEmpty && _noteCtrl.text.trim().isEmpty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final ok = await _handleBack();
        if (ok && context.mounted) Navigator.of(context).pop();
      },
      child: Scaffold(
        backgroundColor: HisabiColors.surface,
        appBar: AppBar(
          backgroundColor: HisabiColors.surface,
          leading: IconButton(
            onPressed: () async {
              final ok = await _handleBack();
              if (ok && context.mounted) context.pop();
            },
            icon: const Icon(HisabiIcons.close),
          ),
          title: Row(
            children: [
              const Icon(HisabiIcons.creditPlus, color: HisabiColors.creditInk, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.gaveCredit, style: HisabiType.sectionTitle),
                    if (cust != null)
                      Text(
                        '${cust.name}${cust.hint != null ? " · ${cust.hint}" : ""}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: HisabiType.label,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              children: [
                if (_committedStrip.isNotEmpty)
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _committedStrip.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (ctx, idx) {
                        final item = _committedStrip[idx];
                        return Chip(
                          visualDensity: VisualDensity.compact,
                          backgroundColor: HisabiColors.creditFill,
                          label: Text(
                            '+${formatPaiseInr(item.paise)}',
                            style: HisabiType.label.copyWith(color: HisabiColors.creditInk, fontWeight: FontWeight.w700),
                          ),
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Abhi baaki: ${formatPaiseInr(prevBal)}',
                        style: HisabiType.label,
                      ),
                      Text(
                        '₹ ${_draft.isEmpty ? "0" : _draft}',
                        style: HisabiType.entryAmount.copyWith(color: HisabiColors.creditInk),
                      ),
                      if (draftPaise != null)
                        Text(
                          '${formatPaiseInr(prevBal)} + ${formatPaiseInr(draftPaise)} → ${formatPaiseInr(prevBal + draftPaise)} baaki',
                          style: HisabiType.label.copyWith(color: HisabiColors.ink, fontWeight: FontWeight.w600),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      avatar: const Icon(HisabiIcons.note, size: 16),
                      label: Text(_noteCtrl.text.isEmpty ? strings.noteOptional : _noteCtrl.text),
                      onPressed: () => setState(() => _editingNote = !_editingNote),
                    ),
                    ActionChip(
                      avatar: Icon(
                        HisabiIcons.calendar,
                        size: 16,
                        color: isBackdated ? HisabiColors.amberInk : null,
                      ),
                      backgroundColor: isBackdated ? HisabiColors.amberFill : null,
                      label: Text(isBackdated ? formatDayShort(_selectedDay) : 'Aaj (${formatDayCompact(_selectedDay)})'),
                      onPressed: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: parseBusinessDayUtcMidnight(_selectedDay),
                          firstDate: DateTime(2000),
                          lastDate: parseBusinessDayUtcMidnight(today),
                        );
                        if (picked != null) {
                          setState(() {
                            _selectedDay =
                                '${picked.year.toString().padLeft(4, '0')}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
                          });
                        }
                      },
                    ),
                  ],
                ),
                if (_editingNote) ...[
                  const SizedBox(height: 8),
                  TextField(
                    controller: _noteCtrl,
                    autofocus: true,
                    maxLength: 240,
                    maxLines: 2,
                    decoration: InputDecoration(
                      labelText: strings.noteOptional,
                      suffixIcon: TextButton(
                        onPressed: () => setState(() => _editingNote = false),
                        child: Text(strings.done),
                      ),
                    ),
                  ),
                ],
                if (_error != null) ...[
                  const SizedBox(height: 6),
                  InlineNotice(message: _error!, isError: true),
                ],
                const Spacer(),
                if (!_editingNote)
                  MoneyPad(
                    onDigit: _onDigit,
                    onDecimal: _onDecimal,
                    onBackspace: _onBackspace,
                  ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: (_committing || draftPaise == null) ? null : () => _commit(stayOpen: true),
                        icon: const Icon(HisabiIcons.plus, size: 18),
                        label: Text(strings.saveAndNext),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: (draftPaise == null && _committedStrip.isNotEmpty)
                              ? HisabiColors.brand
                              : HisabiColors.creditInk,
                        ),
                        onPressed: _committing || (draftPaise == null && _committedStrip.isEmpty)
                            ? null
                            : () => _commit(stayOpen: false),
                        child: Text(
                          draftPaise != null
                              ? strings.addCreditAmount(formatPaiseInr(draftPaise))
                              : (_committedStrip.isNotEmpty ? strings.done : strings.gaveCredit),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
