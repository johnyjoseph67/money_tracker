import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:provider/provider.dart';

import '../app_state.dart';
import '../logic.dart';
import '../models.dart';
import '../report_pdf.dart';
import '../theme.dart';
import '../widgets.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  String month = currentMonth();
  bool saving = false;

  Future<void> _download(Future<Uint8List> Function() build) async {
    final messenger = ScaffoldMessenger.of(context);
    final fileName = 'money_report_$month.pdf';
    setState(() => saving = true);
    try {
      final bytes = await build();
      if (kIsWeb) {
        await Printing.sharePdf(bytes: bytes, filename: fileName); // browser download
      } else {
        final path = await FilePicker.platform.saveFile(fileName: fileName, type: FileType.custom, allowedExtensions: ['pdf'], bytes: bytes);
        if (path != null) {
          messenger.showSnackBar(const SnackBar(content: Text('Report saved'), backgroundColor: C.teal));
        }
      }
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Could not save the report: ${errText(e)}'), backgroundColor: C.red));
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final selected = month;
    final cash = cashSummary(app.history, app.salaries, selected, app.initial);
    final empty = cash.selected.isEmpty;
    Future<Uint8List> pdf() => buildReport(cash: cash, month: selected, userName: app.user?.name ?? '');

    return Scaffold(
      appBar: AppBar(title: const Text('Report')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 12),
          child: MonthBar(month: month, onChanged: (m) => setState(() => month = m)),
        ),
        Expanded(
          child: empty
              ? const Center(child: Text('No transactions in this month', style: TextStyle(color: C.slate)))
              : PdfPreview(
                  key: ValueKey('$month-${app.lastSync}-$cur'),
                  build: (_) => pdf(),
                  initialPageFormat: PdfPageFormat.a4,
                  useActions: false, // only our Download button
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: empty || saving ? null : () => _download(pdf),
                icon: const Icon(Icons.download_rounded),
                label: Text(saving ? 'Preparing PDF…' : 'Download PDF'),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
