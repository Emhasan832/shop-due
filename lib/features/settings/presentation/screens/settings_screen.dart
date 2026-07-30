import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart' as path_provider;

import '../../../../core/constants/app_constants.dart';
import '../../../../core/domain/entities/settings.dart';
import '../../../../core/errors/result.dart';
import '../../../../data/datasources/local/hive_boxes.dart';
import '../../../../data/datasources/local/hive_service.dart';
import '../providers/settings_providers.dart';

final class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

final class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  late final TextEditingController _shopController;
  late final TextEditingController _ownerController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;
  late final TextEditingController _addressController;
  final _formKey = GlobalKey<FormState>();
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _shopController = TextEditingController();
    _ownerController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _addressController = TextEditingController();
    ref.read(settingsFormProvider.notifier).load().then((_) => _syncControllers());
  }

  @override
  void dispose() {
    _shopController.dispose();
    _ownerController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    super.dispose();
  }

  void _syncControllers() {
    final settings = ref.read(settingsFormProvider);
    _shopController.text = settings.shopName;
    _ownerController.text = settings.ownerName;
    _phoneController.text = settings.phone;
    _emailController.text = settings.email;
    _addressController.text = settings.businessAddress;
    _initialized = true;
  }

  void _onFieldChanged() {
    if (!_initialized) return;
    final notifier = ref.read(settingsFormProvider.notifier);
    notifier.updateShopName(_shopController.text);
    notifier.updateOwnerName(_ownerController.text);
    notifier.updatePhone(_phoneController.text);
    notifier.updateEmail(_emailController.text);
    notifier.updateBusinessAddress(_addressController.text);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final error = await ref.read(settingsFormProvider.notifier).save();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error ?? 'Settings saved'),
          backgroundColor: error != null ? Theme.of(context).colorScheme.error : null,
        ),
      );
    }
  }

  Future<void> _exportBackup() async {
    try {
      final service = HiveService.instance;
      final backupData = <String, dynamic>{};
      for (final boxName in HiveBoxes.all) {
        final result = await service.getAll<dynamic>(boxName);
        if (result case Success(:final data)) {
          backupData[boxName] = data;
        }
      }
      final json = const JsonEncoder.withIndent('  ').convert(backupData);
      final dir = await path_provider.getApplicationDocumentsDirectory();
      final file = File('${dir.path}/shop_due_backup.json');
      await file.writeAsString(json);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Backup saved to ${file.path}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Backup failed: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _importBackup() async {
    try {
      final dir = await path_provider.getApplicationDocumentsDirectory();
      final file = File('${dir.path}/shop_due_backup.json');
      if (!await file.exists()) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No backup file found')),
          );
        }
        return;
      }
      final json = await file.readAsString();
      final data = Map<String, dynamic>.from(jsonDecode(json) as Map);
      final service = HiveService.instance;
      for (final entry in data.entries) {
        final list = List<dynamic>.from(entry.value as List);
        if (list.isEmpty) continue;
        for (int i = 0; i < list.length; i++) {
          await service.put(entry.key, i.toString(), list[i]);
        }
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Backup restored successfully')),
        );
        ref.invalidate(settingsProvider);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Restore failed: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsFormProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
          children: [
            _SectionCard(
              icon: Icons.store_rounded,
              title: 'Business Information',
              children: [
                _buildTextField(
                  controller: _shopController,
                  icon: Icons.store_rounded,
                  label: 'Shop Name',
                  onChanged: _onFieldChanged,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Shop name is required';
                    if (v.trim().length < 2) return 'Must be at least 2 characters';
                    return null;
                  },
                ),
                _divider(),
                _buildTextField(
                  controller: _ownerController,
                  icon: Icons.person_rounded,
                  label: 'Owner Name',
                  onChanged: _onFieldChanged,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'Owner name is required';
                    return null;
                  },
                ),
                _divider(),
                _buildTextField(
                  controller: _phoneController,
                  icon: Icons.phone_rounded,
                  label: 'Phone',
                  keyboardType: TextInputType.phone,
                  onChanged: _onFieldChanged,
                ),
                _divider(),
                _buildTextField(
                  controller: _emailController,
                  icon: Icons.email_rounded,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  onChanged: _onFieldChanged,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    if (!v.contains('@')) return 'Enter a valid email';
                    return null;
                  },
                ),
                _divider(),
                _buildTextField(
                  controller: _addressController,
                  icon: Icons.location_on_rounded,
                  label: 'Business Address',
                  onChanged: _onFieldChanged,
                  minLines: 2,
                  maxLines: 3,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.tune_rounded,
              title: 'Preferences',
              children: [
                _buildCurrencyPicker(),
                _divider(),
                _buildLanguagePicker(
                  value: settings.language,
                  onChanged: (v) =>
                      ref.read(settingsFormProvider.notifier).updateLanguage(v),
                ),
                _divider(),
                _buildThemeSelector(
                  value: settings.themeMode,
                  onChanged: (v) =>
                      ref.read(settingsFormProvider.notifier).updateThemeMode(v),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.backup_rounded,
              title: 'Data Management',
              children: [
                _buildActionTile(
                  icon: Icons.file_download_rounded,
                  title: 'Export Backup',
                  subtitle: 'Save all data to a backup file',
                  onTap: _exportBackup,
                ),
                _divider(),
                _buildActionTile(
                  icon: Icons.file_upload_rounded,
                  title: 'Import Backup',
                  subtitle: 'Restore data from a backup file',
                  onTap: _importBackup,
                ),
              ],
            ),
            const SizedBox(height: 12),
            _SectionCard(
              icon: Icons.info_outline_rounded,
              title: 'About',
              children: [
                _buildInfoTile(
                  icon: Icons.info_outline_rounded,
                  title: 'App Name',
                  value: AppConstants.appName,
                ),
                _divider(),
                _buildInfoTile(
                  icon: Icons.tag_rounded,
                  title: 'Version',
                  value: AppConstants.appVersion,
                ),
              ],
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save Settings'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(double.infinity, 52),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required IconData icon,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
    int? minLines,
    int? maxLines,
    void Function()? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      onChanged: (_) => onChanged?.call(),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }

  Widget _divider() =>
      const Divider(height: 1, indent: 56);

  Widget _buildCurrencyPicker() {
    return ListTile(
      leading: const Icon(Icons.attach_money_rounded),
      title: const Text('Currency'),
      trailing: const Text('BDT'),
    );
  }

  Widget _buildThemeSelector({
    required ThemeModePreference value,
    required ValueChanged<ThemeModePreference> onChanged,
  }) {
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.dark_mode_rounded),
          title: const Text('Theme'),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(56, 0, 16, 12),
          child: SegmentedButton<ThemeModePreference>(
            segments: const [
              ButtonSegment(
                value: ThemeModePreference.light,
                label: Text('Light'),
                icon: Icon(Icons.light_mode_rounded),
              ),
              ButtonSegment(
                value: ThemeModePreference.system,
                label: Text('System'),
                icon: Icon(Icons.brightness_auto_rounded),
              ),
              ButtonSegment(
                value: ThemeModePreference.dark,
                label: Text('Dark'),
                icon: Icon(Icons.dark_mode_rounded),
              ),
            ],
            selected: {value},
            onSelectionChanged: (v) => onChanged(v.first),
          ),
        ),
      ],
    );
  }

  Widget _buildLanguagePicker({
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    const languages = {
      'bn': 'Bengali',
      'en': 'English',
    };
    return ListTile(
      leading: const Icon(Icons.language_rounded),
      title: const Text('Language'),
      trailing: DropdownButton<String>(
        value: languages.containsKey(value) ? value : 'bn',
        underline: const SizedBox(),
        items: languages.entries
            .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
            .toList(),
        onChanged: (v) {
          if (v != null) onChanged(v);
        },
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: Text(
        value,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

final class _SectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _SectionCard({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: theme.colorScheme.primary),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        Card(
          margin: EdgeInsets.zero,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            ),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }
}
