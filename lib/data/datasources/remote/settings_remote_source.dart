import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../core/domain/entities/settings.dart' as ent;
import '../../../core/errors/firebase_error_handler.dart';
import '../../../core/errors/result.dart';

final class SettingsRemoteSource {
  SettingsRemoteSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;
  static const String _collection = 'settings';

  Future<Result<void>> uploadSettings(ent.Settings settings) async {
    try {
      await _firestore.collection(_collection).doc('app_settings').set({
        'shopName': settings.shopName,
        'ownerName': settings.ownerName,
        'currency': settings.currency,
        'themeMode': settings.themeMode.name,
        'language': settings.language,
        'phone': settings.phone,
        'email': settings.email,
        'businessAddress': settings.businessAddress,
        'lastSync': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return const Success(null);
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }

  Future<Result<Map<String, dynamic>?>> getSettings() async {
    try {
      final doc = await _firestore
          .collection(_collection)
          .doc('app_settings')
          .get();
      return Success(doc.data());
    } catch (e) {
      return Error(FirebaseErrorHandler.handleGeneralError(e));
    }
  }
}
