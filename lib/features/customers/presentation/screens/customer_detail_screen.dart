import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../data/di/hive_providers.dart';
import '../../../../shared/widgets/error_dialog.dart';
import '../../../../shared/widgets/responsive_layout.dart';
import '../../../due/presentation/providers/due_providers.dart';
import '../../../due/presentation/widgets/balance_card.dart';
import '../providers/customers_providers.dart';
import '../widgets/customer_card.dart';
import '../widgets/empty_state.dart';

final class CustomerDetailScreen extends ConsumerWidget {
  final String customerId;

  const CustomerDetailScreen({
    super.key,
    required this.customerId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerByIdProvider(customerId));
    final balanceAsync = ref.watch(customerBalanceProvider(customerId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customer Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_rounded),
            onPressed: () => context.go('/customers/$customerId/dues'),
            tooltip: 'Manage Dues',
          ),
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => context.go('/customers/$customerId/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_rounded),
            onPressed: () =>
                _confirmDelete(context, ref),
          ),
        ],
      ),
      body: customerAsync.when(
        data: (customer) {
          if (customer == null) {
            return const EmptyState(
              icon: Icons.person_off_rounded,
              title: 'Customer not found',
              subtitle: 'This customer may have been deleted',
            );
          }
          return _CustomerDetailBody(
            customer: customer,
            balanceAsync: balanceAsync,
          );
        },
        loading: () => const _DetailShimmer(),
        error: (error, _) => EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Something went wrong',
          subtitle: error.toString(),
          actionLabel: 'Retry',
          onAction: () => ref.invalidate(customerByIdProvider(customerId)),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Customer'),
        content: const Text(
          'Are you sure you want to delete this customer? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final result =
        await ref.read(customerRepositoryProvider).deleteCustomer(customerId);
    result.fold(
      (_) {
        ref.invalidate(customersListProvider);
        ref.invalidate(customerByIdProvider(customerId));
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Customer deleted')),
          );
          context.pop();
        }
      },
      (failure) {
        if (context.mounted) {
          showErrorDialog(context, failure.message);
        }
      },
    );
  }
}

final class _CustomerDetailBody extends StatelessWidget {
  final Customer customer;
  final AsyncValue<CustomerBalance>? balanceAsync;

  const _CustomerDetailBody({
    required this.customer,
    this.balanceAsync,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ResponsiveLayout(
      mobile: _buildContent(context, theme, maxWidth: null),
      tablet: _buildContent(context, theme, maxWidth: 600),
      desktop: _buildContent(context, theme, maxWidth: 600),
    );
  }

  Widget _buildContent(BuildContext context, ThemeData theme, {double? maxWidth}) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth ?? double.infinity),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              CircleAvatar(
                radius: 48,
                backgroundColor: theme.colorScheme.primaryContainer,
                  child: Text(
                    customerInitials(customer.name),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                customer.name,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.email_rounded,
                        label: 'Email',
                        value: customer.email,
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.phone_rounded,
                        label: 'Phone',
                        value: customer.phone ?? 'Not provided',
                        valueColor: customer.phone == null
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.location_on_rounded,
                        label: 'Address',
                        value: customer.address ?? 'Not provided',
                        valueColor: customer.address == null
                            ? theme.colorScheme.onSurfaceVariant
                            : null,
                      ),
                      const Divider(height: 24),
                      _InfoRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'Customer since',
                        value: DateFormatter.fullDate(customer.createdAt),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              balanceAsync?.whenOrNull(
                    data: (balance) => BalanceCard(balance: balance),
                  ) ??
                  const SizedBox.shrink(),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () => context.go('/customers/${customer.id}/dues'),
                icon: const Icon(Icons.account_balance_rounded),
                label: const Text('Manage Dues'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: valueColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

final class _DetailShimmer extends StatelessWidget {
  const _DetailShimmer();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: color,
            ),
            const SizedBox(height: 16),
            Container(
              width: 160,
              height: 16,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 32),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: List.generate(
                    4,
                    (_) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            decoration: BoxDecoration(
                              color: color,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 60,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  width: 180,
                                  height: 12,
                                  decoration: BoxDecoration(
                                    color: color,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
