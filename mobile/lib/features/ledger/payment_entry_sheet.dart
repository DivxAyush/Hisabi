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

class PaymentEntryScreen extends ConsumerStatefulWidget {
  const PaymentEntryScreen({super.key, required this.customerId});

  final String customerId;

  @override
  ConsumerState<PaymentEntryScreen> createState() => _PaymentEntryScreenState();
}

class _PaymentEntryScreenState extends ConsumerState<PaymentEntryScreen> {
  static const Uuid _uuid = Uuid();

  String _draft = '';
  PaymentMode? _mode;
  final _noteCtrl = TextEditingController();
  bool _editingNote = false;
  late String _selectedDay;
  late String _draftOpId;
  bool _committing = false;
  String? _error;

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
    if (_draft.contains('.') && _draft.split('.')[1].length >= 2) return;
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

  void _fillFullBalance(int balPaise) {
    final rupees = balPaise ~/ 100;
    final rem = balPaise % 100;
    setState(() {
      _draft = rem == 0 ? '$rupees' : '$rupees.${rem.toString().padLeft(2, '0')}';
      _error = null;
    });
  }

  Future<void> _commit() async {
    if (_committing || _shopId == null || _customerSummary == null) return;
    final amt = _parsedDraftPaise;
    if (amt == null) return;

    setState(() {
      _committing = true;
      _error = null;
    });

    try {
      final repo = ref.read(ledgerRepositoryProvider);
      final res = await repo.addLedgerEntry(
        shopId: _shopId!,
        customerId: widget.customerId,
        kind: LedgerKind.payment,
        amountPaise: amt,
        businessDay: _selectedDay,
        note: _noteCtrl.text,
        mode: _mode,
        opId: _draftOpId,
      );

      if (ref.read(hapticsEnabledProvider)) {
        HapticFeedback.lightImpact();
      }

      ref.read(dataRevisionProvider.notifier).bump();
      triggerBestEffortSync(ref, _shopId!);

      if (!mounted) return;
      final strings = ref.read(stringsProvider);
      final msg = res.newBalancePaise == 0
          ? strings.settledSuccess(formatPaiseInr(amt))
          : strings.paymentSuccess(formatPaiseInr(amt), formatPaiseInr(res.newBalancePaise));

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(msg),
          action: SnackBarAction(
            label: strings.undo,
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
    } on DomainException catch (e) {
      setState(() {
        _error = e.code == 'OVERPAYMENT' ? ref.read(stringsProvider).exceedsBalance : e.message;
        _committing = false;
      });
    } catch (_) {
      setState(() {
        _error = ref.read(stringsProvider).saveFailed;
        _committing = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final cust = _customerSummary?.customer;
    final currentBal = _customerSummary?.balancePaise ?? 0;
    final draftPaise = _parsedDraftPaise;
    final isOverpayment = draftPaise != null && draftPaise > currentBal;
    final today = ref.watch(clockProvider).todayShopDay();

    return Scaffold(
      backgroundColor: HisabiColors.surface,
      appBar: AppBar(
        backgroundColor: HisabiColors.surface,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.close),
        ),
        title: Row(
          children: [
            const Icon(HisabiIcons.paymentMinus, color: HisabiColors.paidInk, size: 22),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.receivedPayment, style: HisabiType.sectionTitle),
                  if (cust != null)
                    Text(
                      '${cust.name} · Abhi baaki ${formatPaiseInr(currentBal)}',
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (currentBal > 0)
                    ActionChip(
                      label: Text(strings.fullSettleChip(formatPaiseInr(currentBal))),
                      onPressed: () => _fillFullBalance(currentBal),
                    )
                  else
                    const SizedBox.shrink(),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        '₹ ${_draft.isEmpty ? "0" : _draft}',
                        style: HisabiType.entryAmount.copyWith(color: HisabiColors.paidInk),
                      ),
                    ),
                  ),
                ],
              ),
              if (draftPaise != null) ...[
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: isOverpayment
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${strings.exceedsBalance} (+${formatPaiseInr(draftPaise - currentBal)})',
                              style: HisabiType.label.copyWith(color: HisabiColors.criticalInk, fontWeight: FontWeight.w600),
                            ),
                            TextButton(
                              onPressed: () => _fillFullBalance(currentBal),
                              child: const Text('Poora baaki bharein'),
                            ),
                          ],
                        )
                      : Text(
                          currentBal - draftPaise == 0
                              ? 'Payment ke baad hisaab clear ho jayega'
                              : '${formatPaiseInr(currentBal)} − ${formatPaiseInr(draftPaise)} = ${formatPaiseInr(currentBal - draftPaise)} baaki',
                          style: HisabiType.label.copyWith(color: HisabiColors.paidInk, fontWeight: FontWeight.w600),
                        ),
                ),
              ],
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final m in PaymentMode.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          label: Text(m.name.toUpperCase()),
                          selected: _mode == m,
                          onSelected: (sel) => setState(() => _mode = sel ? m : null),
                        ),
                      ),
                    ActionChip(
                      avatar: const Icon(HisabiIcons.note, size: 16),
                      label: Text(_noteCtrl.text.isEmpty ? 'Note' : _noteCtrl.text),
                      onPressed: () => setState(() => _editingNote = !_editingNote),
                    ),
                    const SizedBox(width: 6),
                    ActionChip(
                      avatar: const Icon(HisabiIcons.calendar, size: 16),
                      label: Text(_selectedDay == today ? 'Aaj' : formatDayCompact(_selectedDay)),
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
              ),
              if (_editingNote) ...[
                const SizedBox(height: 8),
                TextField(
                  controller: _noteCtrl,
                  autofocus: true,
                  maxLength: 240,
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
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: (_committing || draftPaise == null || isOverpayment || currentBal == 0)
                      ? null
                      : _commit,
                  child: Text(
                    draftPaise != null
                        ? strings.receiveAmount(formatPaiseInr(draftPaise))
                        : strings.receivedPayment,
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
