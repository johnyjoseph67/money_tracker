import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'logic.dart';
import 'models.dart';

const _navy = PdfColor.fromInt(0xFF0F172A);
const _teal = PdfColor.fromInt(0xFF0F766E);
const _stripe = PdfColor.fromInt(0xFFF1F5F9);
const _palette = [0xFF0F766E, 0xFF14B8A6, 0xFF1E40AF, 0xFF9A3412, 0xFF7C3AED, 0xFFDB2777, 0xFFCA8A04, 0xFF64748B, 0xFFB91C1C, 0xFF15803D];

/// Monthly report, always A4 portrait.
Future<Uint8List> buildReport({required CashSummary cash, required String month, required String userName}) async {
  final doc = pw.Document(
    theme: pw.ThemeData.withFont(
      base: await PdfGoogleFonts.notoSansRegular(),
      bold: await PdfGoogleFonts.notoSansBold(),
      fontFallback: [await PdfGoogleFonts.notoSansArabicRegular()],
    ),
  );

  final spend = [for (final c in spendCategories) MapEntry(c, cash.byCategory(c))].where((e) => e.value > 0).toList()
    ..sort((a, b) => b.value.compareTo(a.value));
  PdfColor color(int i) => PdfColor.fromInt(_palette[i % _palette.length]);
  final txns = [...cash.selected]..sort((a, b) => a.day.compareTo(b.day));

  pw.Widget heading(String text) => pw.Padding(
        padding: const pw.EdgeInsets.only(top: 18, bottom: 8),
        child: pw.Text(text, style: pw.TextStyle(fontSize: 13, fontWeight: pw.FontWeight.bold, color: _navy)),
      );

  pw.Widget table(List<String> headers, List<List<String>> rows, Map<int, pw.TableColumnWidth> widths) => pw.TableHelper.fromTextArray(
        headers: headers,
        data: rows,
        columnWidths: widths,
        border: null,
        headerDecoration: const pw.BoxDecoration(color: _teal),
        headerStyle: pw.TextStyle(color: PdfColors.white, fontWeight: pw.FontWeight.bold, fontSize: 10),
        cellStyle: const pw.TextStyle(fontSize: 9),
        oddRowDecoration: const pw.BoxDecoration(color: _stripe),
        cellAlignments: {headers.length - 1: pw.Alignment.centerRight},
        headerAlignments: {headers.length - 1: pw.Alignment.centerRight},
      );

  doc.addPage(pw.MultiPage(
    pageFormat: PdfPageFormat.a4,
    margin: const pw.EdgeInsets.all(36),
    maxPages: 200,
    footer: (ctx) => pw.Container(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('Page ${ctx.pageNumber} of ${ctx.pagesCount}', style: const pw.TextStyle(fontSize: 8)),
    ),
    build: (_) => [
      pw.Text('Monthly report: ${monthLabel(month)}', style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold, color: _navy)),
      pw.Text('$userName  |  Currency: $cur  |  Created ${DateFormat('dd MMM yyyy').format(DateTime.now())}', style: const pw.TextStyle(fontSize: 9)),
      heading('Summary'),
      table(['Item', 'Amount ($cur)'], [
        ['Opening balance', aed(cash.opening)],
        ['Salary', aed(cash.salary)],
        ['Borrow + received', aed(cash.received)],
        ['Expenses / Savings', aed(cash.expenses)],
        ['Lend + settled', aed(cash.paid)],
        ['Closing cash balance', aed(cash.closing)],
      ], const {}),
      heading('Spending by category'),
      if (spend.isEmpty)
        pw.Text('No spending this month.', style: const pw.TextStyle(fontSize: 10))
      else ...[
        pw.SizedBox(
          height: 160,
          child: pw.Chart(
            grid: pw.PieGrid(),
            datasets: [
              for (var i = 0; i < spend.length; i++)
                pw.PieDataSet(value: spend[i].value / 100, color: color(i), innerRadius: 40, legendPosition: pw.PieLegendPosition.none),
            ],
          ),
        ),
        pw.SizedBox(height: 10),
        // Colour key for the diagram.
        pw.Wrap(spacing: 12, runSpacing: 4, children: [
          for (var i = 0; i < spend.length; i++)
            pw.Row(mainAxisSize: pw.MainAxisSize.min, children: [
              pw.Container(width: 8, height: 8, color: color(i)),
              pw.SizedBox(width: 4),
              pw.Text('${spend[i].key} ${(spend[i].value * 100 / cash.expenses).toStringAsFixed(1)}%', style: const pw.TextStyle(fontSize: 9)),
            ]),
        ]),
        pw.SizedBox(height: 10),
        table(['Category', 'Amount ($cur)'], [for (final e in spend) [e.key, aed(e.value)]], const {}),
      ],
      heading('Transactions'),
      table(
        ['Date', 'Category', 'Name / note', 'Amount ($cur)'],
        [
          for (final t in txns)
            [
              DateFormat('dd MMM').format(t.date),
              t.category,
              [t.name, t.note].where((s) => s.isNotEmpty).join(' - '),
              '${isCashIn(t.category) ? '+' : '-'}${aed(t.amount)}',
            ]
        ],
        const {0: pw.FixedColumnWidth(50), 1: pw.FlexColumnWidth(2), 2: pw.FlexColumnWidth(3), 3: pw.FixedColumnWidth(85)},
      ),
    ],
  ));
  return doc.save();
}
