import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/domain/entities/settings.dart';
import '../../../../core/utils/date_formatter.dart';
import '../providers/settings_providers.dart';

final class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

final class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _shopController;
  late final TextEditingController _ownerController;
  bool _saving = false;
  String? _syncStatus;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _shopController = TextEditingController();
    _ownerController = TextEditingController();
    _shopController.addListener(_onShopChanged);
    _ownerController.addListener(_onOwnerChanged);
    ref.read(settingsFormProvider.notifier).load().then((_) => _syncControllers());
  }

  @override
  void dispose() {
    _shopController.removeListener(_onShopChanged);
    _ownerController.removeListener(_onOwnerChanged);
    _shopController.dispose();
    _ownerController.dispose();
    super.dispose();
  }

  void _onShopChanged() {
    if (_initialized) {
      ref.read(settingsFormProvider.notifier).updateShopName(_shopController.text);
    }
  }

  void _onOwnerChanged() {
    if (_initialized) {
      ref.read(settingsFormProvider.notifier).updateOwnerName(_ownerController.text);
    }
  }

  void _syncControllers() {
    final settings = ref.read(settingsFormProvider);
    _shopController.text = settings.shopName;
    _ownerController.text = settings.ownerName;
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = ref.watch(settingsFormProvider);
    final onlineAsync = ref.watch(isOnlineProvider);
    final isOnline = onlineAsync.asData?.value ?? true;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        actions: [
          _saving
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.save_rounded),
                  onPressed: _save,
                ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (_syncStatus != null) _StatusBanner(message: _syncStatus!),
          if (!isOnline)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Offline — changes will sync when connected',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.orange,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          if (settings.lastSync != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                'Last synced: ${DateFormatter.relative(settings.lastSync!)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          const SizedBox(height: 8),
          _SectionHeader(title: 'Business Info'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _SettingsTextField(
                  controller: _shopController,
                  label: 'Shop Name',
                  icon: Icons.store_rounded,
                ),
                const Divider(height: 1, indent: 56),
                _SettingsTextField(
                  controller: _ownerController,
                  label: 'Owner Name',
                  icon: Icons.person_rounded,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionHeader(title: 'Preferences'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                _CurrencyPicker(
                  value: settings.currency,
                  onChanged: (v) => ref.read(settingsFormProvider.notifier).updateCurrency(v),
                ),
                const Divider(height: 1, indent: 56),
                _DarkModeToggle(
                  value: settings.themeMode,
                  onChanged: (v) => ref.read(settingsFormProvider.notifier).updateThemeMode(v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          Center(
            child: FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.cloud_upload_rounded),
              label: const Text('Save & Sync'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await ref.read(settingsFormProvider.notifier).save();
      if (mounted) {
        setState(() => _syncStatus = 'Synced');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Settings saved')),
        );
      }
    } catch (_) {
      if (mounted) {
        setState(() => _syncStatus = 'Sync pending');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved locally. Will sync when online.')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

final class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

final class _SettingsTextField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;

  const _SettingsTextField({
    required this.controller,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

final class _CurrencyPicker extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  const _CurrencyPicker({required this.value, required this.onChanged});

  static const _currencies = ['USD', 'EUR', 'GBP', 'INR', 'BDT', 'PKR', 'JPY', 'CAD', 'AUD', 'NGN', 'KES', 'GHS'];

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const Icon(Icons.attach_money_rounded),
      title: const Text('Currency'),
      trailing: DropdownButton<String>(
        value: _currencies.contains(value) ? value : 'USD',
        underline: const SizedBox(),
        items: _currencies.map((c) {
          return DropdownMenuItem(value: c, child: Text(c));
        }).toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }
}

final class _DarkModeToggle extends StatelessWidget {
  final ThemeModePreference value;
  final ValueChanged<ThemeModePreference> onChanged;

  const _DarkModeToggle({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.dark_mode_rounded),
          title: const Text('Dark Mode'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(56, 0, 16, 8),
          child: SegmentedButton<ThemeModePreference>(
            segments: const [
              ButtonSegment(value: ThemeModePreference.light, label: Text('Light'), icon: Icon(Icons.light_mode_rounded)),
              ButtonSegment(value: ThemeModePreference.system, label: Text('System'), icon: Icon(Icons.brightness_auto_rounded)),
              ButtonSegment(value: ThemeModePreference.dark, label: Text('Dark'), icon: Icon(Icons.dark_mode_rounded)),
            ],
            selected: {value},
            onSelectionChanged: (v) => onChanged(v.first),
          ),
        ),
      ],
    );
  }
}

final class _StatusBanner extends StatelessWidget {
  final String message;

  const _StatusBanner({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSynced = message == 'Synced';
    final color = isSynced ? Colors.green : Colors.orange;
    final icon = isSynced ? Icons.cloud_done_rounded : Icons.cloud_upload_rounded;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            message,
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
