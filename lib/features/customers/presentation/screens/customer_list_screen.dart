import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/errors/result.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../data/di/hive_providers.dart';
import '../providers/customers_providers.dart';
import '../widgets/customer_card.dart';
import '../widgets/empty_state.dart';

final class CustomerListScreen extends ConsumerStatefulWidget {
  const CustomerListScreen({super.key});

  @override
  ConsumerState<CustomerListScreen> createState() => _CustomerListScreenState();
}

final class _CustomerListScreenState extends ConsumerState<CustomerListScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _sortAscending = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<Customer> _process(List<Customer> customers) {
    var result = List<Customer>.of(customers);

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((c) {
        return c.name.toLowerCase().contains(q) ||
            c.email.toLowerCase().contains(q) ||
            (c.phone?.toLowerCase().contains(q) ?? false);
      }).toList();
    }

    result.sort((a, b) => _sortAscending
        ? a.name.compareTo(b.name)
        : b.name.compareTo(a.name));

    return result;
  }

  Future<void> _confirmDelete(Customer customer) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Customer'),
        content: Text('Delete "${customer.name}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    final result = await deleteCustomerWithData(
      customerRepository: ref.read(customerRepositoryProvider),
      transactionRepository: ref.read(transactionRepositoryProvider),
      dueRepository: ref.read(dueRepositoryProvider),
      paymentRepository: ref.read(paymentRepositoryProvider),
      customerId: customer.id,
    );
    result.fold(
      (_) {
        ref.invalidate(customersListProvider);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('${customer.name} deleted')),
          );
        }
      },
      (failure) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(failure.message), backgroundColor: AppColors.error),
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final customersAsync = ref.watch(customersListProvider);
    final balancesAsync = ref.watch(customerBalancesProvider);
    final balances = balancesAsync.value ?? const <String, double>{};

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      appBar: AppBar(
        title: const Text('Customers'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              decoration: InputDecoration(
                hintText: 'Search customers...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                const Icon(Icons.sort_by_alpha_rounded, size: 18, color: AppColors.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  'Name',
                  style: const TextStyle(color: AppColors.onSurfaceVariant, fontSize: 13),
                ),
                IconButton(
                  icon: Icon(
                    _sortAscending ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  onPressed: () => setState(() => _sortAscending = !_sortAscending),
                  constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                  padding: EdgeInsets.zero,
                  tooltip: _sortAscending ? 'A-Z' : 'Z-A',
                ),
              ],
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                await Future.wait([
                  ref.refresh(customersListProvider.future),
                  ref.refresh(customerBalancesProvider.future),
                ]);
              },
              child: customersAsync.when(
                data: (customers) {
                  final processed = _process(customers);

                  if (customers.isEmpty) {
                    return const EmptyState(
                      icon: Icons.people_outline_rounded,
                      title: 'No customers yet',
                      subtitle: 'Tap + to add your first customer',
                    );
                  }

                  if (processed.isEmpty) {
                    return _buildNoResults();
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    itemCount: processed.length,
                    itemBuilder: (context, index) {
                      final customer = processed[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: CustomerCard(
                          customer: customer,
                          balance: balances[customer.id],
                          onTap: () =>
                              context.push('/customers/${customer.id}'),
                          onEdit: () =>
                              context.push('/customers/${customer.id}/edit'),
                          onDelete: () => _confirmDelete(customer),
                        ),
                      );
                    },
                  );
                },
                loading: () => const _CustomerListShimmer(),
                error: (error, _) => EmptyState(
                  icon: Icons.cloud_off_rounded,
                  title: 'Something went wrong',
                  subtitle: error.toString(),
                  actionLabel: 'Retry',
                  onAction: () => ref.invalidate(customersListProvider),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoResults() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 72,
              color: AppColors.onSurfaceVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(
                color: AppColors.onSurfaceVariant,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try a different search term or filter',
              style: TextStyle(
                color: AppColors.onSurfaceVariant.withValues(alpha: 0.7),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _CustomerListShimmer extends StatelessWidget {
  const _CustomerListShimmer();

  @override
  Widget build(BuildContext context) {
    final color = AppColors.shimmerBase;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
      itemCount: 6,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          color: color,
          child: const SizedBox(height: 64),
        ),
      ),
    );
  }
}
