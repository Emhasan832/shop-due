import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/due.dart';
import '../../../../core/domain/entities/settings.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/validators.dart';
import '../../../customers/presentation/providers/customers_providers.dart';
import '../../../../data/di/hive_providers.dart';
import '../../../../shared/utils/due_share_utils.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/due_providers.dart';

final class DueFormScreen extends ConsumerStatefulWidget {
  final String customerId;

  const DueFormScreen({super.key, required this.customerId});

  @override
  ConsumerState<DueFormScreen> createState() => _DueFormScreenState();
}

final class _DueFormScreenState extends ConsumerState<DueFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(dueFormNotifierProvider.notifier).save(
          customerId: widget.customerId,
          amount: double.parse(_amountController.text.trim()),
          description: _descriptionController.text.trim(),
        );
  }

  Future<void> _showShareSheetAndPop(Due due) async {
    final customer = (await ref
            .read(customerRepositoryProvider)
            .getCustomer(widget.customerId))
        .dataOrNull;
    final settings = (await ref.read(settingsRepositoryProvider).getSettings())
            .dataOrNull ??
        Settings.defaultSettings;
    if (!mounted) return;

    final message = buildPaymentReminderMessage(
      customerName: customer?.name ?? 'Customer',
      dueAmount: due.remainingAmount,
      dueDate: due.createdAt,
      shopName: settings.shopName,
    );

    await showPaymentReminderSheet(context, message: message);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Due added successfully')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(dueFormNotifierProvider);

    ref.listen<DueFormState>(dueFormNotifierProvider, (previous, next) {
      switch (next) {
        case DueFormSuccess(:final due):
          ref.invalidate(customerDuesProvider(widget.customerId));
          ref.invalidate(customerBalanceProvider(widget.customerId));
          ref.invalidate(customerBalancesProvider);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!context.mounted) return;
            _showShareSheetAndPop(due);
          });
        case DueFormError(:final message):
          ref.read(dueFormNotifierProvider.notifier).reset();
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

    final isLoading = formState is DueFormSaving;

    return Scaffold(
      appBar: AppBar(title: const Text('Add Due')),
      body: LoadingOverlay(
        isLoading: isLoading,
        message: 'Saving...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 100),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _amountController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '\$ ',
                    prefixIcon: Icon(Icons.attach_money_rounded),
                  ),
                  validator: (v) => Validators.positiveNumber(v, field: 'Amount'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descriptionController,
                  textInputAction: TextInputAction.done,
                  textCapitalization: TextCapitalization.sentences,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText: 'e.g. Loan, Credit purchase',
                    prefixIcon: Icon(Icons.description_rounded),
                    alignLabelWithHint: true,
                  ),
                  validator: (v) => Validators.description(v),
                ),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: isLoading ? null : _submit,
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Save Due'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
