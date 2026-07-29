import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/customers_providers.dart';
import '../widgets/customer_card.dart';
import '../widgets/empty_state.dart';

final class CustomerListScreen extends ConsumerWidget {
  const CustomerListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customersAsync = ref.watch(customersListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Customers'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            onPressed: () => showSearch(
              context: context,
              delegate: _CustomerSearchDelegate(),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(customersListProvider.future),
        child: customersAsync.when(
          data: (customers) {
            if (customers.isEmpty) {
              return const EmptyState(
                icon: Icons.people_outline_rounded,
                title: 'No customers yet',
                subtitle: 'Add your first customer to get started',
                actionLabel: 'Add Customer',
              );
            }
            return ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
              itemCount: customers.length,
              itemBuilder: (context, index) {
                final customer = customers[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: CustomerCard(
                    customer: customer,
                    onTap: () => context.go('/customers/${customer.id}'),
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/customers/add'),
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}

final class _CustomerSearchDelegate extends SearchDelegate<String?> {
  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear_rounded),
          onPressed: () => query = '',
        ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back_rounded),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) => _buildSearchResults(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildSearchResults(context);

  Widget _buildSearchResults(BuildContext context) {
    if (query.isEmpty) return const SizedBox.shrink();

    final container = ProviderScope.containerOf(context, listen: false);
    final customersAsync = container.read(customersListProvider);

    return customersAsync.when(
      data: (allCustomers) {
        final q = query.toLowerCase();
        final results = allCustomers.where((c) {
          return c.name.toLowerCase().contains(q) ||
              c.email.toLowerCase().contains(q) ||
              (c.phone?.toLowerCase().contains(q) ?? false);
        }).toList();

        if (results.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.search_off_rounded,
                    size: 64,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant
                        .withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No results for "$query"',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          itemCount: results.length,
          itemBuilder: (context, index) {
            final customer = results[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: CustomerCard(
                customer: customer,
                onTap: () {
                  close(context, null);
                  context.go('/customers/${customer.id}');
                },
              ),
            );
          },
        );
      },
      loading: () => const _CustomerListShimmer(),
      error: (error, _) => Center(child: Text(error.toString())),
    );
  }
}

final class _CustomerListShimmer extends StatelessWidget {
  const _CustomerListShimmer();

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHighest;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      itemCount: 6,
      itemBuilder: (_, _) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: color,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 140,
                        height: 14,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 200,
                        height: 12,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(4),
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
    );
  }
}
