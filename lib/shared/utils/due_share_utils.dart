import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/price_calculator.dart';

String buildPaymentReminderMessage({
  required String customerName,
  required double dueAmount,
  required DateTime dueDate,
  required String shopName,
}) {
  return 'Dear $customerName,\n\n'
      'This is a friendly reminder about your pending payment of '
      '${PriceCalculator.formatBdt(dueAmount)} (৳ ${dueAmount.toStringAsFixed(2)}), '
      'recorded on ${DateFormatter.fullDate(dueDate)}.\n\n'
      'Please settle the amount at your earliest convenience.\n\n'
      'Thank you,\n$shopName';
}

String buildReminderMessage({
  required String customerName,
  required String shopName,
  required double dueAmount,
}) {
  return 'Hello $customerName,\n\n'
      'This is a friendly reminder from $shopName.\n\n'
      'Your current due amount is ${PriceCalculator.formatBdt(dueAmount)}.\n\n'
      'Please complete the payment at your earliest convenience.\n\n'
      'Thank you.';
}

Future<ShareResult> sharePaymentReminder(String message) {
  return SharePlus.instance.share(
    ShareParams(
      text: message,
      subject: 'Payment Reminder',
    ),
  );
}

Future<void> showPaymentReminderSheet(
  BuildContext context, {
  required String message,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.cardBackground,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          12,
          24,
          MediaQuery.of(sheetContext).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.onSurfaceVariant,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.alarm_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Payment Reminder',
                  style: TextStyle(
                    color: AppColors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: () async {
                await sharePaymentReminder(message);
                if (sheetContext.mounted) Navigator.of(sheetContext).pop();
              },
              icon: const Icon(Icons.share_rounded),
              label: const Text('Share Reminder'),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => Navigator.of(sheetContext).pop(),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    },
  );
}
