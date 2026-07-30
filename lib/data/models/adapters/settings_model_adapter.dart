import 'package:hive_ce/hive.dart';

import '../../../../core/domain/entities/settings.dart';
import '../settings_model.dart';

final class SettingsModelAdapter extends TypeAdapter<SettingsModel> {
  const SettingsModelAdapter();

  @override
  final int typeId = 3;

  @override
  SettingsModel read(BinaryReader reader) {
    final themeMode = ThemeModePreference.values[reader.readInt()];
    final currency = reader.readString();
    final language = reader.readString();
    final hasLastSync = reader.readBool();
    final lastSync = hasLastSync
        ? DateTime.fromMillisecondsSinceEpoch(reader.readInt())
        : null;
    final shopName = reader.readString();
    final ownerName = reader.readString();
    final phone = reader.readString();
    final email = reader.readString();
    final businessAddress = reader.readString();
    return SettingsModel(
      themeMode: themeMode,
      currency: currency,
      language: language,
      lastSync: lastSync,
      shopName: shopName,
      ownerName: ownerName,
      phone: phone,
      email: email,
      businessAddress: businessAddress,
    );
  }

  @override
  void write(BinaryWriter writer, SettingsModel obj) {
    writer.writeInt(obj.themeMode.index);
    writer.writeString(obj.currency);
    writer.writeString(obj.language);
    writer.writeBool(obj.lastSync != null);
    if (obj.lastSync != null) {
      writer.writeInt(obj.lastSync!.millisecondsSinceEpoch);
    }
    writer.writeString(obj.shopName);
    writer.writeString(obj.ownerName);
    writer.writeString(obj.phone);
    writer.writeString(obj.email);
    writer.writeString(obj.businessAddress);
  }
}
