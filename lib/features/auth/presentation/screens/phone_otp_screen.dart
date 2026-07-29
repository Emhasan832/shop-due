import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../shared/widgets/error_dialog.dart';
import '../../../../shared/widgets/loading_overlay.dart';
import '../providers/auth_notifier.dart';

final class PhoneOtpScreen extends ConsumerStatefulWidget {
  const PhoneOtpScreen({super.key});

  @override
  ConsumerState<PhoneOtpScreen> createState() => _PhoneOtpScreenState();
}

final class _PhoneOtpScreenState extends ConsumerState<PhoneOtpScreen> {
  final _phoneController = TextEditingController();
  final _otpController = TextEditingController();
  final _phoneFormKey = GlobalKey<FormState>();
  final _otpFormKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (!_phoneFormKey.currentState!.validate()) return;
    ref.read(authNotifierProvider.notifier).sendOtp(_phoneController.text.trim());
  }

  void _verifyOtp() {
    if (!_otpFormKey.currentState!.validate()) return;
    ref.read(authNotifierProvider.notifier).verifyOtp(_otpController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = ref.watch(authNotifierProvider);

    ref.listen<AuthNotifierState>(authNotifierProvider, (previous, next) {
      switch (next) {
        case AuthNotifierAuthenticated():
          context.go('/profile');
        case AuthNotifierError(:final message):
          showErrorDialog(context, message);
        case _:
          break;
      }
    });

    final isLoading = authState is AuthNotifierLoading ||
        authState is AuthNotifierSigningOut;
    final isOtpSent = authState is AuthNotifierOtpSent;

    return Scaffold(
      appBar: AppBar(
        title: Text(isOtpSent ? 'Verify OTP' : 'Sign In'),
      ),
      body: LoadingOverlay(
        isLoading: isLoading,
        message: isOtpSent ? 'Verifying...' : 'Sending OTP...',
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 32),
              Icon(
                isOtpSent ? Icons.smartphone_rounded : Icons.phone_android_rounded,
                size: 80,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(height: 24),
              Text(
                isOtpSent ? 'Enter verification code' : 'Welcome to Shop Due',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                isOtpSent
                    ? 'Enter the 6-digit code sent to\n${_phoneController.text.trim()}'
                    : 'Enter your phone number to receive a verification code',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (!isOtpSent) _buildPhoneStep(),
              if (isOtpSent) _buildOtpStep(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhoneStep() {
    return Column(
      children: [
        Form(
          key: _phoneFormKey,
          child: TextFormField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              labelText: 'Phone Number',
              hintText: '+1 (555) 123-4567',
              prefixIcon: Icon(Icons.phone_rounded),
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Phone number is required';
              }
              if (!RegExp(r'^\+?[\d\s\-()]{7,15}$')
                  .hasMatch(value.trim())) {
                return 'Enter a valid phone number';
              }
              return null;
            },
            onFieldSubmitted: (_) => _sendOtp(),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _sendOtp,
          icon: const Icon(Icons.send_rounded),
          label: const Text('Send OTP'),
        ),
      ],
    );
  }

  Widget _buildOtpStep() {
    return Column(
      children: [
        Form(
          key: _otpFormKey,
          child: TextFormField(
            controller: _otpController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'OTP Code',
              hintText: '123456',
              prefixIcon: Icon(Icons.lock_rounded),
              counterText: '',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'OTP is required';
              }
              if (value.trim().length != 6 ||
                  !RegExp(r'^\d{6}$').hasMatch(value.trim())) {
                return 'Enter a valid 6-digit code';
              }
              return null;
            },
            onFieldSubmitted: (_) => _verifyOtp(),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: _verifyOtp,
          icon: const Icon(Icons.verified_rounded),
          label: const Text('Verify OTP'),
        ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => ref.read(authNotifierProvider.notifier).reset(),
          icon: const Icon(Icons.arrow_back_rounded),
          label: const Text('Change phone number'),
        ),
      ],
    );
  }
}
