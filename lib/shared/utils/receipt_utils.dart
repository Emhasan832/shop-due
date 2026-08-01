import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/domain/entities/settings.dart';
import '../../../core/domain/entities/transaction.dart';
import '../../../core/errors/result.dart';
import '../../../core/services/receipt_service.dart';
import '../../data/di/hive_providers.dart';

Future<void> shareTransactionReceipt(
  BuildContext context,
  WidgetRef ref,
  Transaction transaction,
) async {
  try {
    final customer = (await ref
            .read(customerRepositoryProvider)
            .getCustomer(transaction.customerId))
        .dataOrNull;
    final settings = (await ref.read(settingsRepositoryProvider).getSettings())
            .dataOrNull ??
        Settings.defaultSettings;

    final dueRepo = ref.read(dueRepositoryProvider);
    final paymentRepo = ref.read(paymentRepositoryProvider);
    final dues = (await dueRepo.getDuesByCustomer(transaction.customerId))
            .dataOrNull ??
        [];
    final payments =
        (await paymentRepo.getPaymentsByCustomer(transaction.customerId))
                .dataOrNull ??
            [];
    final totalDue = dues.fold<double>(0, (sum, d) => sum + d.amount);
    final totalPaid = payments.fold<double>(0, (sum, p) => sum + p.amount);

    final file = await ReceiptService.generateReceipt(
      transaction: transaction,
      customerName: customer?.name ?? 'Customer',
      shopName: settings.shopName,
      remainingBalance: totalDue - totalPaid,
    );

    if (!context.mounted) return;
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Receipt from ${settings.shopName}',
        subject: 'Receipt - ${settings.shopName}',
      ),
    );
  } catch (e) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Could not generate receipt: $e')),
    );
  }
}
