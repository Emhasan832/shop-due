import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../domain/entities/transaction.dart';
import '../utils/date_formatter.dart';

abstract final class ReceiptService {
  static Future<File> generateReceipt({
    required Transaction transaction,
    required String customerName,
    required String shopName,
    required double remainingBalance,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(36),
        build: (context) => _buildPage(
          transaction: transaction,
          customerName: customerName,
          shopName: shopName,
          remainingBalance: remainingBalance,
        ),
      ),
    );

    final bytes = await doc.save();
    final dir = await getTemporaryDirectory();
    final file = File(
      '${dir.path}/receipt_${transaction.id}.pdf',
    );
    await file.writeAsBytes(bytes);
    return file;
  }

  static pw.Widget _buildPage({
    required Transaction transaction,
    required String customerName,
    required String shopName,
    required double remainingBalance,
  }) {
    final primary = PdfColor.fromHex('#2563EB');
    final muted = PdfColor.fromHex('#64748B');
    final dark = PdfColor.fromHex('#0F172A');

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 20),
          width: double.infinity,
          decoration: pw.BoxDecoration(
            color: primary,
            borderRadius: pw.BorderRadius.circular(12),
          ),
          child: pw.Column(
            children: [
              pw.Text(
                shopName,
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 24,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                'OFFICIAL RECEIPT',
                style: pw.TextStyle(
                  color: PdfColors.white,
                  fontSize: 11,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 24),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Receipt #${transaction.id.substring(0, 8).toUpperCase()}',
              style: pw.TextStyle(color: muted, fontSize: 11),
            ),
            pw.Text(
              DateFormatter.formatDateTime(transaction.createdAt),
              style: pw.TextStyle(color: muted, fontSize: 11),
            ),
          ],
        ),
        pw.SizedBox(height: 16),
        pw.Container(
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
            color: PdfColor.fromHex('#F1F5F9'),
            borderRadius: pw.BorderRadius.circular(10),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Customer',
                style: pw.TextStyle(color: muted, fontSize: 10),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                customerName,
                style: pw.TextStyle(
                  color: dark,
                  fontSize: 16,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text(
                _typeLabel(transaction.type),
                style: pw.TextStyle(
                  color: primary,
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 20),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: pw.BorderSide(color: PdfColor.fromHex('#E2E8F0')),
              bottom: pw.BorderSide(color: PdfColor.fromHex('#E2E8F0')),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Transaction Type',
                style: pw.TextStyle(color: muted, fontSize: 12),
              ),
              pw.Text(
                _typeLabel(transaction.type),
                style: pw.TextStyle(
                  color: dark,
                  fontSize: 12,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 12),
          decoration: pw.BoxDecoration(
            border: pw.Border(
              bottom: pw.BorderSide(color: PdfColor.fromHex('#E2E8F0')),
            ),
          ),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Status',
                style: pw.TextStyle(color: muted, fontSize: 12),
              ),
              pw.Text(
                transaction.status.name.toUpperCase(),
                style: pw.TextStyle(color: dark, fontSize: 12),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Amount',
              style: pw.TextStyle(
                color: dark,
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.Text(
              _formatAmount(transaction.amount),
              style: pw.TextStyle(
                color: dark,
                fontSize: 20,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 4),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Remaining Balance',
              style: pw.TextStyle(color: muted, fontSize: 12),
            ),
            pw.Text(
              _formatAmount(remainingBalance),
              style: pw.TextStyle(
                color: remainingBalance > 0
                    ? PdfColor.fromHex('#DC2626')
                    : PdfColor.fromHex('#16A34A'),
                fontSize: 13,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 24),
        pw.Divider(color: PdfColor.fromHex('#E2E8F0')),
        pw.SizedBox(height: 16),
        pw.Text(
          transaction.description.isEmpty
              ? _typeLabel(transaction.type)
              : transaction.description,
          style: pw.TextStyle(color: muted, fontSize: 11),
        ),
        pw.SizedBox(height: 24),
        pw.Center(
          child: pw.Text(
            'Thank you for your business!',
            style: pw.TextStyle(color: muted, fontSize: 11),
          ),
        ),
        pw.SizedBox(height: 4),
        pw.Center(
          child: pw.Text(
            'Generated by Shop Due',
            style: pw.TextStyle(color: muted, fontSize: 9),
          ),
        ),
      ],
    );
  }

  static String _formatAmount(double amount) {
    final formatted = amount.toStringAsFixed(2);
    final parts = formatted.split('.');
    final digits = parts.first.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (match) => '${match[1]},',
    );
    return 'Tk $digits.${parts[1]}';
  }

  static String _typeLabel(TransactionType type) => switch (type) {
        TransactionType.sale => 'Sale',
        TransactionType.due => 'Due',
        TransactionType.payment => 'Payment',
        TransactionType.expense => 'Expense',
      };
}
