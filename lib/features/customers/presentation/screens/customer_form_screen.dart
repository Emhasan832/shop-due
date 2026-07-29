import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/domain/entities/customer.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/customers_providers.dart';

final class CustomerFormScreen extends ConsumerStatefulWidget {
  final String? customerId;

  const CustomerFormScreen({super.key, this.customerId});

  @override
  ConsumerState<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

final class _CustomerFormScreenState
    extends ConsumerState<CustomerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  bool _initialized = false;

  bool get _isEditing => widget.customerId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _initForm(Customer? customer) {
    if (_initialized) return;
    _initialized = true;
    if (customer != null) {
      _nameController.text = customer.name;
      _emailController.text = customer.email;
      _phoneController.text = customer.phone ?? '';
      _addressController.text = customer.address ?? '';
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    await ref.read(customerFormNotifierProvider.notifier).save(
          customerId: widget.customerId,
          name: _nameController.text,
          email: _emailController.text,
          phone: _phoneController.text,
          address: _addressController.text,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final formState = ref.watch(customerFormNotifierProvider);

    ref.listen<CustomerFormState>(
      customerFormNotifierProvider,
      (previous, next) {
        switch (next) {
          case CustomerFormSuccess():
            ref.invalidate(customersListProvider);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    _isEditing
                        ? 'Customer updated successfully'
                        : 'Customer added successfully',
                  ),
                ),
              );
              context.pop();
            });
          case CustomerFormError(:final message):
            ref.read(customerFormNotifierProvider.notifier).reset();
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
      },
    );

    ref.listen<AsyncValue<Customer?>>(
      customerByIdProvider(widget.customerId ?? ''),
      (_, next) {
        if (!_isEditing) return;
        next.whenData((customer) {
          if (customer != null) _initForm(customer);
        });
      },
    );

    final isLoading = formState is CustomerFormSaving;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Customer' : 'Add Customer'),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        message: _isEditing ? 'Updating...' : 'Saving...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildNameField(),
                const SizedBox(height: 16),
                _buildEmailField(),
                const SizedBox(height: 16),
                _buildPhoneField(),
                const SizedBox(height: 16),
                _buildAddressField(),
                const SizedBox(height: 32),
                FilledButton.icon(
                  onPressed: isLoading ? null : _submit,
                  icon: Icon(_isEditing
                      ? Icons.save_rounded
                      : Icons.person_add_rounded),
                  label: Text(_isEditing ? 'Update Customer' : 'Add Customer'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() {
    return TextFormField(
      controller: _nameController,
      textInputAction: TextInputAction.next,
      textCapitalization: TextCapitalization.words,
      decoration: const InputDecoration(
        labelText: 'Name',
        prefixIcon: Icon(Icons.person_rounded),
      ),
      validator: (v) => Validators.name(v),
    );
  }

  Widget _buildEmailField() {
    return TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.email_rounded),
      ),
      validator: (v) => Validators.email(v),
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _phoneController,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(
        labelText: 'Phone (optional)',
        prefixIcon: Icon(Icons.phone_rounded),
      ),
      validator: (v) =>
          v?.trim().isEmpty == true ? null : Validators.phone(v),
    );
  }

  Widget _buildAddressField() {
    return TextFormField(
      controller: _addressController,
      textInputAction: TextInputAction.done,
      textCapitalization: TextCapitalization.sentences,
      minLines: 2,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: 'Address (optional)',
        prefixIcon: Icon(Icons.location_on_rounded),
        alignLabelWithHint: true,
      ),
      validator: (v) => null,
    );
  }
}
