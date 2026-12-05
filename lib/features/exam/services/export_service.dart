import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../../../shared/models/exam_model.dart';
import '../../../shared/models/exam_attempt_model.dart';

class ExportService {
  static Future<void> exportResultsCsv(
    ExamModel exam,
    List<ExamAttemptModel> attempts,
    Map<String, String> names,
  ) async {
    final sorted = [...attempts]
      ..sort((a, b) => b.percentage.compareTo(a.percentage));

    final buffer = StringBuffer();
    buffer.writeln('Rank,Name,Score,Total,Percentage,Pass/Fail,Date');
    for (var i = 0; i < sorted.length; i++) {
      final a = sorted[i];
      final name = names[a.studentId] ?? a.studentId;
      final passed = a.percentage >= exam.passThreshold ? 'Pass' : 'Fail';
      final date = a.submittedAt != null
          ? DateFormat('dd MMM yyyy').format(a.submittedAt!)
          : '-';
      buffer.writeln(
          '${i + 1},"$name",${a.score},${a.totalMarks},${a.percentage.toStringAsFixed(1)}%,$passed,$date');
    }

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${exam.title}_results.csv');
    await file.writeAsString(buffer.toString());
    await Share.shareXFiles([XFile(file.path)],
        subject: '${exam.title} — Results');
  }

  static Future<void> exportResultsPdf(
    ExamModel exam,
    List<ExamAttemptModel> attempts,
    Map<String, String> names,
  ) async {
    final sorted = [...attempts]
      ..sort((a, b) => b.percentage.compareTo(a.percentage));

    final pdf = pw.Document();
    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (ctx) => [
          pw.Text(exam.title,
              style: pw.TextStyle(
                  fontSize: 20, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 4),
          pw.Text(
              'Exported ${DateFormat('dd MMM yyyy').format(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey600)),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            headers: ['#', 'Name', 'Score', '%', 'Result', 'Date'],
            data: sorted.asMap().entries.map((entry) {
              final i = entry.key;
              final a = entry.value;
              final name = names[a.studentId] ?? a.studentId;
              final passed = a.percentage >= exam.passThreshold;
              final date = a.submittedAt != null
                  ? DateFormat('dd MMM yy').format(a.submittedAt!)
                  : '-';
              return [
                '${i + 1}',
                name,
                '${a.score}/${a.totalMarks}',
                '${a.percentage.toStringAsFixed(0)}%',
                passed ? 'Pass' : 'Fail',
                date,
              ];
            }).toList(),
            headerStyle: pw.TextStyle(
                fontWeight: pw.FontWeight.bold, fontSize: 11),
            cellStyle: const pw.TextStyle(fontSize: 10),
            headerDecoration:
                const pw.BoxDecoration(color: PdfColors.grey200),
            cellHeight: 28,
            columnWidths: {
              0: const pw.FixedColumnWidth(24),
              1: const pw.FlexColumnWidth(3),
              2: const pw.FixedColumnWidth(56),
              3: const pw.FixedColumnWidth(40),
              4: const pw.FixedColumnWidth(40),
              5: const pw.FixedColumnWidth(64),
            },
          ),
        ],
      ),
    );

    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${exam.title}_results.pdf');
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles([XFile(file.path)],
        subject: '${exam.title} — Results');
  }

  static Future<void> exportMarksheet(
    ExamAttemptModel attempt,
    ExamModel exam,
  ) async {
    final passed = attempt.percentage >= exam.passThreshold;
    final date = attempt.submittedAt != null
        ? DateFormat('dd MMM yyyy').format(attempt.submittedAt!)
        : DateFormat('dd MMM yyyy').format(DateTime.now());

    final pdf = pw.Document();
    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(48),
        build: (ctx) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            pw.Text('MARKSHEET',
                style: pw.TextStyle(
                    fontSize: 28,
                    fontWeight: pw.FontWeight.bold,
                    letterSpacing: 4)),
            pw.SizedBox(height: 8),
            pw.Divider(color: PdfColors.grey400),
            pw.SizedBox(height: 32),
            pw.Container(
              padding: const pw.EdgeInsets.all(24),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey300),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
              ),
              child: pw.Column(
                children: [
                  _marksheetRow('Exam', exam.title),
                  pw.SizedBox(height: 12),
                  _marksheetRow('Score',
                      '${attempt.score} / ${attempt.totalMarks}'),
                  pw.SizedBox(height: 12),
                  _marksheetRow('Percentage',
                      '${attempt.percentage.toStringAsFixed(1)}%'),
                  pw.SizedBox(height: 12),
                  _marksheetRow('Pass Threshold', '${exam.passThreshold}%'),
                  pw.SizedBox(height: 12),
                  _marksheetRow('Result', passed ? 'PASSED' : 'NOT PASSED'),
                  pw.SizedBox(height: 12),
                  _marksheetRow('Date', date),
                ],
              ),
            ),
            pw.SizedBox(height: 32),
            pw.Text('Generated by Scrúdú',
                style: const pw.TextStyle(
                    fontSize: 9, color: PdfColors.grey500)),
          ],
        ),
      ),
    );

    final dir = await getTemporaryDirectory();
    final safeTitle = exam.title.replaceAll(RegExp(r'[^\w\s-]'), '');
    final file = File('${dir.path}/${safeTitle}_marksheet.pdf');
    await file.writeAsBytes(await pdf.save());
    await Share.shareXFiles([XFile(file.path)],
        subject: '${exam.title} — Marksheet');
  }

  static pw.Widget _marksheetRow(String label, String value) =>
      pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(label,
              style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColors.grey700)),
          pw.Text(value, style: const pw.TextStyle(fontSize: 13)),
        ],
      );
}
