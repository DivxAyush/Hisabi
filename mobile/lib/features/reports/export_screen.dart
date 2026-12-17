import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/providers.dart';
import '../../core/dates.dart';
import '../../design/components.dart';
import '../../design/icons.dart';
import '../../design/tokens.dart';
import '../../domain/models.dart';
import '../../services/export/export_service.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({
    super.key,
    this.customerId,
    this.fromDay,
    this.throughDay,
    this.kindFilter,
  });

  final String? customerId;
  final String? fromDay;
  final String? throughDay;
  final String? kindFilter;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _includeNotes = false;
  bool _includePhone = false;
  bool _busy = false;
  String? _statusMsg;

  Future<ExportDescriptor?> _buildDescriptor() async {
    final repo = ref.read(ledgerRepositoryProvider);
    final shop = await repo.getActiveShop();
    if (shop == null) return null;

    final today = ref.read(clockProvider).todayShopDay();
    final from = widget.fromDay ?? monthStartForDay(today);
    final through = widget.throughDay ?? today;
    final summaries = await repo.getCustomerSummaries(shop.shopId);
    final nameMap = {for (final s in summaries) s.customer.customerId: s.customer.name};

    final custSummary = widget.customerId != null
        ? summaries.where((s) => s.customer.customerId == widget.customerId).firstOrNull
        : null;

    LedgerKind? kind;
    if (widget.kindFilter == 'credit') kind = LedgerKind.credit;
    if (widget.kindFilter == 'payment') kind = LedgerKind.payment;
    if (widget.kindFilter == 'opening') kind = LedgerKind.opening;

    final entries = await repo.getShopEffectiveEntries(
      shop.shopId,
      fromDay: widget.customerId != null ? null : from,
      throughDay: widget.customerId != null ? null : through,
      customerId: widget.customerId,
      kind: kind,
      limit: 5000,
    );

    final periodSum = await repo.getPeriodSummary(shop.shopId, from, through);
    final pendingCount = await ref.read(pendingOutboxCountProvider.future);

    return ExportDescriptor(
      shopName: shop.displayName,
      customerName: custSummary?.customer.name,
      customerPhone: custSummary?.customer.phone,
      fromDay: from,
      throughDay: through,
      periodSummary: periodSum,
      entries: entries,
      customerSummaries: summaries,
      customerNameMap: nameMap,
      includeNotes: _includeNotes,
      includePhone: _includePhone,
      pendingSyncCount: pendingCount,
      generatedAtUtc: ref.read(clockProvider).nowUtc(),
      isFilteredActivity: kind != null,
    );
  }

  Future<void> _export({required bool isPdf, required bool share}) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _statusMsg = null;
    });

    try {
      final desc = await _buildDescriptor();
      if (desc == null) return;

      final service = ref.read(exportServiceProvider);
      final bytes = isPdf ? await service.generatePdf(desc) : service.generateXlsx(desc);
      final ext = isPdf ? 'pdf' : 'xlsx';
      final fileName = 'Hisabi_Statement_${desc.fromDay}_${desc.throughDay}.$ext';

      if (share) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/$fileName');
        await file.writeAsBytes(bytes, flush: true);
        await SharePlus.instance.share(
          ShareParams(files: [XFile(file.path)], text: '${desc.shopName} · $fileName'),
        );
        if (await file.exists()) {
          await file.delete();
        }
        setState(() => _statusMsg = '$fileName share ke liye tayyar hua.');
      } else {
        final outUri = await FilePicker.saveFile(
          dialogTitle: 'Save $fileName',
          fileName: fileName,
          bytes: bytes,
        );
        setState(() => _statusMsg = outUri != null ? 'Saved: $fileName' : 'Save cancelled.');
      }
    } catch (e) {
      setState(() => _statusMsg = 'Export failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final pendingCount = ref.watch(pendingOutboxCountProvider).value ?? 0;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(HisabiIcons.back),
        ),
        title: const Text('Statement & Export'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            InlineNotice(message: strings.exportDisclaimer),
            if (pendingCount > 0) ...[
              const SizedBox(height: 10),
              InlineNotice(
                message: 'Abhi $pendingCount local entries sync hona baaki hain. Export mein woh shamil rahengi.',
              ),
            ],
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    title: const Text('Entry notes shamil karein'),
                    subtitle: const Text('Customer statement mein by-default band rehta hai'),
                    value: _includeNotes,
                    onChanged: (v) => setState(() => _includeNotes = v),
                  ),
                  const Divider(),
                  SwitchListTile(
                    title: const Text('Customer phone number shamil karein'),
                    subtitle: const Text('Privacy ke liye by-default band rehta hai'),
                    value: _includePhone,
                    onChanged: (v) => setState(() => _includePhone = v),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : () => _export(isPdf: true, share: false),
                    icon: const Icon(HisabiIcons.pdf),
                    label: const Text('Save PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _export(isPdf: true, share: true),
                    icon: const Icon(HisabiIcons.share),
                    label: const Text('Share PDF'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: HisabiColors.brandPressed),
                    onPressed: _busy ? null : () => _export(isPdf: false, share: false),
                    icon: const Icon(HisabiIcons.excel),
                    label: const Text('Save Excel (.xlsx)'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _export(isPdf: false, share: true),
                    icon: const Icon(HisabiIcons.share),
                    label: const Text('Share Excel'),
                  ),
                ),
              ],
            ),
            if (_busy) ...[
              const SizedBox(height: 16),
              const LinearProgressIndicator(),
            ],
            if (_statusMsg != null) ...[
              const SizedBox(height: 12),
              InlineNotice(message: _statusMsg!),
            ],
          ],
        ),
      ),
    );
  }
}
