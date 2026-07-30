import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../core/errors/result.dart';
import '../../core/logger/app_logger.dart';
import '../../data/datasources/local/hive_boxes.dart';
import '../../data/datasources/local/hive_local_source.dart';
import '../../data/models/settings_model.dart';
import '../domain/entities/settings.dart' as ent;
import 'connectivity_service.dart';

final class SyncService {
  SyncService({
    required ConnectivityService connectivity,
  }) : _connectivity = connectivity {
    _subscription = connectivity.onStatusChanged.listen(_onConnectivityChanged);
  }

  final ConnectivityService _connectivity;
  StreamSubscription<bool>? _subscription;

  void _onConnectivityChanged(bool isOnline) {
    if (isOnline) {
      processQueue();
    }
  }

  Future<void> processQueue() async {
    final source = HiveLocalSource.instance;
    final result = await source.getAll<String>(HiveBoxes.syncQueue);

    final items = result.dataOrNull ?? [];
    if (items.isEmpty) return;

    AppLogger.info('Sync: Processing ${items.length} queued items');

    final firestore = FirebaseFirestore.instance;

    for (final jsonString in items) {
      try {
        final parts = jsonString.split('|||');
        if (parts.length < 4) {
          await source.delete<String>(HiveBoxes.syncQueue, parts[0]);
          continue;
        }

        final id = parts[0];
        final entityType = parts[1];
        final entityKey = parts[2];
        final data = parts.length > 3 ? parts[3] : '';

        if (entityType == 'settings') {
          final docRef = firestore.collection('settings').doc(entityKey);
          final dataMap = <String, dynamic>{
            'updatedAt': FieldValue.serverTimestamp(),
          };
          final fields = data.split(',');
          for (final field in fields) {
            final kv = field.split(':');
            if (kv.length == 2) {
              dataMap[kv[0]] = kv[1];
            }
          }
          await docRef.set(dataMap, SetOptions(merge: true));
        } else if (entityType == 'customers') {
          final docRef = firestore.collection('customers').doc(entityKey);
          final dataMap = <String, dynamic>{
            'updatedAt': FieldValue.serverTimestamp(),
          };
          final fields = data.split(',');
          for (final field in fields) {
            final kv = field.split(':');
            if (kv.length == 2) {
              dataMap[kv[0]] = kv[1];
            }
          }
          await docRef.set(dataMap, SetOptions(merge: true));
        }

        await source.delete<String>(HiveBoxes.syncQueue, id);
      } catch (e) {
        AppLogger.error('Sync: Failed to process item', e);
      }
    }

    await _updateLastSync(source);
    AppLogger.info('Sync: Completed');
  }

  Future<void> enqueueSettings(ent.Settings settings) async {
    final source = HiveLocalSource.instance;
    final data =
        'shopName:${settings.shopName},ownerName:${settings.ownerName},currency:${settings.currency},themeMode:${settings.themeMode.name}';
    final item = 'settings|||app_settings|||update|||$data';
    await source.put(HiveBoxes.syncQueue, 'settings', item);

    if (_connectivity.isOnline) {
      await processQueue();
    }
  }

  Future<void> _updateLastSync(HiveLocalSource source) async {
    final result = await source.get<SettingsModel>(
      HiveBoxes.settings,
      'app_settings',
    );
    await result.fold(
      (model) async {
        if (model != null) {
          final updated = SettingsModel(
            themeMode: model.themeMode,
            currency: model.currency,
            language: model.language,
            lastSync: DateTime.now(),
            shopName: model.shopName,
            ownerName: model.ownerName,
            phone: model.phone,
            email: model.email,
            businessAddress: model.businessAddress,
          );
          await source.put(HiveBoxes.settings, 'app_settings', updated);
        }
      },
      (_) async {},
    );
  }

  void dispose() {
    _subscription?.cancel();
  }
}
