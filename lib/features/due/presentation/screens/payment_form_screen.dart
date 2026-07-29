import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/due.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/validators.dart';
import '../../../../data/di/hive_providers.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/due_providers.dart';

final class PaymentFormScreen extends ConsumerStatefulWidget {
  final String dueId;

  const PaymentFormScreen({super.key, required this.dueId});

  @override
  ConsumerState<PaymentFormScreen> createState() => _PaymentFormScreenState();
}

final class _PaymentFormScreenState extends ConsumerState<PaymentFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  Due? _due;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(paymentFormNotifierProvider);

    ref.listen<PaymentFormState>(paymentFormNotifierProvider, (previous, next) {
      switch (next) {
        case PaymentFormSuccess():
          if (_due != null) {
            ref.invalidate(customerDuesProvider(_due!.customerId));
            ref.invalidate(customerBalanceProvider(_due!.customerId));
          }
          ref.invalidate(duePaymentsProvider(widget.dueId));
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Payment recorded successfully')),
            );
            context.pop();
          });
        case PaymentFormError(:final message):
          ref.read(paymentFormNotifierProvider.notifier).reset();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(message),
                backgroundColor: theme.colorScheme.error,
              ),
            );
          });
        case _:
          break;
      }
    });

    final isLoading = formState is PaymentFormSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Make Payment')),
      body: LoadingOverlay(
        isLoading: isLoading,
        message: 'Processing payment...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildDueInfo(),
                const SizedBox(height: 24),
                _buildAmountField(),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: isLoading ? null : _submit,
                  icon: const Icon(Icons.check_circle_rounded),
                  label: const Text('Record Payment'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDueInfo() {
    if (_due == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _due!.description,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Original: \$${_due!.amount.toStringAsFixed(2)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
                Text(
                  'Remaining: \$${_due!.remainingAmount.toStringAsFixed(2)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountField() {
    return TextFormField(
      controller: _amountController,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: 'Payment Amount',
        prefixText: '\$ ',
        prefixIcon: const Icon(Icons.payments_rounded),
        suffixIcon: _due != null && _due!.remainingAmount > 0
            ? TextButton(
                onPressed: () {
                  _amountController.text =
                      _due!.remainingAmount.toStringAsFixed(2);
                },
                child: const Text('Full'),
              )
            : null,
      ),
      validator: (v) {
        final numError = Validators.positiveNumber(v, field: 'Amount');
        if (numError != null) return numError;
        if (_due != null && double.parse(v!.trim()) > _due!.remainingAmount) {
          return 'Amount exceeds remaining due';
        }
        return null;
      },
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final dueRepo = ref.read(dueRepositoryProvider);
    final dueResult = await dueRepo.getDue(widget.dueId);

    final due = dueResult.dataOrNull;
    if (due == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Due not found')),
        );
      });
      return;
    }
    _due = due;

    ref.read(paymentFormNotifierProvider.notifier).pay(
          customerId: due.customerId,
          dueId: widget.dueId,
          amount: double.parse(_amountController.text.trim()),
          currentRemaining: due.remainingAmount,
        );
  }
}
