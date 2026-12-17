import 'package:excel/excel.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../core/dates.dart';
import '../../core/money.dart';
import '../../domain/models.dart';

class ExportDescriptor {
  const ExportDescriptor({
    required this.shopName,
    this.customerName,
    this.customerPhone,
    required this.fromDay,
    required this.throughDay,
    required this.periodSummary,
    required this.entries,
    required this.customerSummaries,
    required this.customerNameMap,
    required this.includeNotes,
    required this.includePhone,
    required this.pendingSyncCount,
    required this.generatedAtUtc,
    this.isFilteredActivity = false,
  });

  final String shopName;
  final String? customerName;
  final String? customerPhone;
  final String fromDay;
  final String throughDay;
  final PeriodSummaryModel periodSummary;
  final List<EffectiveEntryModel> entries;
  final List<CustomerSummaryView> customerSummaries;
  final Map<String, String> customerNameMap;
  final bool includeNotes;
  final bool includePhone;
  final int pendingSyncCount;
  final DateTime generatedAtUtc;
  final bool isFilteredActivity;
}

class ExportService {
  /// Neutralizes spreadsheet formula injection (including leading whitespace/control chars).
  static String sanitizeSpreadsheetText(String raw) {
    final strippedLeading = raw.replaceFirst(RegExp(r'^[\s\u0000-\u001F]+'), '');
    if (strippedLeading.isEmpty) return raw;
    final first = strippedLeading[0];
    if (first == '=' || first == '+' || first == '-' || first == '@') {
      return "'$raw";
    }
    return raw;
  }

  static double paiseToDoubleRupees(int paise) => paise / 100.0;

  Future<Uint8List> generatePdf(ExportDescriptor d) async {
    pw.Font? regular;
    pw.Font? devanagari;
    try {
      final interData = await rootBundle.load('assets/fonts/Inter.ttf');
      regular = pw.Font.ttf(interData);
      final devaData = await rootBundle.load('assets/fonts/NotoSansDevanagari.ttf');
      devanagari = pw.Font.ttf(devaData);
    } catch (_) {
      // Fallback in headless unit tests without asset bundle if needed
    }

    final doc = pw.Document();
    final theme = regular != null
        ? pw.ThemeData.withFont(
            base: regular,
            bold: regular,
            fontFallback: devanagari != null ? [devanagari] : const [],
          )
        : pw.ThemeData.base();

    final isSingleCustomer = d.customerName != null;
    final sortedChronological = [...d.entries]..sort((a, b) {
        final dc = a.businessDay.compareTo(b.businessDay);
        if (dc != 0) return dc;
        return a.originalSlot.compareTo(b.originalSlot);
      });

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: theme,
        margin: const pw.EdgeInsets.all(28),
        header: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  d.shopName,
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold, color: PdfColor.fromHex('#006B3C')),
                ),
                pw.Text(
                  'Hisabi Statement',
                  style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700),
                ),
              ],
            ),
            if (isSingleCustomer)
              pw.Text(
                'Customer: ${d.customerName}${d.includePhone && d.customerPhone != null ? " (${d.customerPhone})" : ""}',
                style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
              ),
            pw.Text(
              'Period: ${formatDayShort(d.fromDay)} - ${formatDayShort(d.throughDay)} (Asia/Kolkata)',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
            ),
            if (d.pendingSyncCount > 0)
              pw.Container(
                margin: const pw.EdgeInsets.only(top: 4),
                padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: PdfColor.fromHex('#FFF5D9'),
                child: pw.Text(
                  'Local changes pending sync (${d.pendingSyncCount})',
                  style: pw.TextStyle(fontSize: 9, color: PdfColor.fromHex('#835000')),
                ),
              ),
            pw.SizedBox(height: 8),
            pw.Divider(color: PdfColor.fromHex('#E2E8E3')),
          ],
        ),
        footer: (ctx) => pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Generated ${toShopDay(d.generatedAtUtc)} ${formatIstTime(d.generatedAtUtc)}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
            pw.Text(
              'Page ${ctx.pageNumber} of ${ctx.pagesCount}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey600),
            ),
          ],
        ),
        build: (ctx) => [
          if (!d.isFilteredActivity) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColor.fromHex('#E2E8E3')),
                borderRadius: pw.BorderRadius.circular(6),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  _pdfMetric('Opening', formatPaiseInr(d.periodSummary.openingPaise)),
                  _pdfMetric('Old dues', formatPaiseInr(d.periodSummary.introducedOpeningPaise)),
                  _pdfMetric('Credit', formatPaiseInr(d.periodSummary.creditsPaise)),
                  _pdfMetric('Received', formatPaiseInr(d.periodSummary.paymentsPaise)),
                  _pdfMetric('Closing', formatPaiseInr(d.periodSummary.closingPaise)),
                ],
              ),
            ),
            pw.SizedBox(height: 12),
          ],
          pw.TableHelper.fromTextArray(
            headers: [
              'Date',
              if (!isSingleCustomer) 'Customer',
              'Type',
              if (d.includeNotes) 'Note',
              'Credit',
              'Payment',
              if (isSingleCustomer) 'Balance',
            ],
            headerStyle: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold, color: PdfColors.white),
            headerDecoration: pw.BoxDecoration(color: PdfColor.fromHex('#006B3C')),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignment: pw.Alignment.centerLeft,
            data: sortedChronological.map((e) {
              final isCredit = e.kind == LedgerKind.credit || e.kind == LedgerKind.opening;
              return [
                e.businessDay,
                if (!isSingleCustomer) d.customerNameMap[e.customerId] ?? e.customerId,
                e.kind == LedgerKind.opening ? 'Old dues' : (isCredit ? 'Udhar' : 'Payment'),
                if (d.includeNotes) e.note ?? '',
                isCredit ? formatPaiseInr(e.amountPaise) : '',
                !isCredit ? formatPaiseInr(e.amountPaise) : '',
                if (isSingleCustomer) formatPaiseInr(e.runningAfterPaise),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    return Uint8List.fromList(await doc.save());
  }

  pw.Widget _pdfMetric(String label, String val) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700)),
          pw.Text(val, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
        ],
      );

  Uint8List generateXlsx(ExportDescriptor d) {
    final excel = Excel.createExcel();
    final summarySheet = excel['Summary'];
    excel.delete('Sheet1');

    summarySheet.appendRow([TextCellValue('Shop'), TextCellValue(sanitizeSpreadsheetText(d.shopName))]);
    if (d.customerName != null) {
      summarySheet.appendRow([
        TextCellValue('Customer'),
        TextCellValue(sanitizeSpreadsheetText(d.customerName!)),
      ]);
    }
    summarySheet.appendRow([TextCellValue('Period'), TextCellValue('${d.fromDay} to ${d.throughDay}')]);
    summarySheet.appendRow([
      TextCellValue('Sync Status'),
      TextCellValue(d.pendingSyncCount > 0 ? 'Local changes pending (${d.pendingSyncCount})' : 'Synced'),
    ]);
    summarySheet.appendRow([
      TextCellValue('Opening (INR)'),
      DoubleCellValue(paiseToDoubleRupees(d.periodSummary.openingPaise)),
    ]);
    summarySheet.appendRow([
      TextCellValue('Old Dues Added (INR)'),
      DoubleCellValue(paiseToDoubleRupees(d.periodSummary.introducedOpeningPaise)),
    ]);
    summarySheet.appendRow([
      TextCellValue('Credit Given (INR)'),
      DoubleCellValue(paiseToDoubleRupees(d.periodSummary.creditsPaise)),
    ]);
    summarySheet.appendRow([
      TextCellValue('Money Received (INR)'),
      DoubleCellValue(paiseToDoubleRupees(d.periodSummary.paymentsPaise)),
    ]);
    summarySheet.appendRow([
      TextCellValue('Closing (INR)'),
      DoubleCellValue(paiseToDoubleRupees(d.periodSummary.closingPaise)),
    ]);

    final entriesSheet = excel['Entries'];
    entriesSheet.appendRow([
      TextCellValue('Entry ID'),
      TextCellValue('Business Day'),
      TextCellValue('Customer'),
      TextCellValue('Kind'),
      TextCellValue('Amount (INR)'),
      TextCellValue('Exact Paise'),
      TextCellValue('Mode'),
      if (d.includeNotes) TextCellValue('Note'),
      TextCellValue('Running Balance (INR)'),
    ]);

    final sorted = [...d.entries]..sort((a, b) {
        final dc = a.businessDay.compareTo(b.businessDay);
        if (dc != 0) return dc;
        return a.originalSlot.compareTo(b.originalSlot);
      });

    for (final e in sorted) {
      entriesSheet.appendRow([
        TextCellValue(e.entryId),
        TextCellValue(e.businessDay),
        TextCellValue(sanitizeSpreadsheetText(d.customerNameMap[e.customerId] ?? e.customerId)),
        TextCellValue(e.kind.name),
        DoubleCellValue(paiseToDoubleRupees(e.amountPaise)),
        TextCellValue(e.amountPaise.toString()),
        TextCellValue(e.mode?.name ?? ''),
        if (d.includeNotes) TextCellValue(sanitizeSpreadsheetText(e.note ?? '')),
        DoubleCellValue(paiseToDoubleRupees(e.runningAfterPaise)),
      ]);
    }

    if (d.customerName == null) {
      final custSheet = excel['Customers'];
      custSheet.appendRow([
        TextCellValue('Customer ID'),
        TextCellValue('Ref'),
        TextCellValue('Name'),
        if (d.includePhone) TextCellValue('Phone'),
        TextCellValue('Balance (INR)'),
        TextCellValue('Exact Paise'),
        TextCellValue('Oldest Unpaid Day'),
        TextCellValue('Bucket'),
      ]);
      for (final c in d.customerSummaries) {
        custSheet.appendRow([
          TextCellValue(c.customer.customerId),
          TextCellValue(c.customer.localRef),
          TextCellValue(sanitizeSpreadsheetText(c.customer.name)),
          if (d.includePhone) TextCellValue(c.customer.phone ?? ''),
          DoubleCellValue(paiseToDoubleRupees(c.balancePaise)),
          TextCellValue(c.balancePaise.toString()),
          TextCellValue(c.oldestUnpaidDay ?? ''),
          TextCellValue(c.bucket.name),
        ]);
      }
    }

    final encoded = excel.encode();
    return Uint8List.fromList(encoded ?? const <int>[]);
  }
}
