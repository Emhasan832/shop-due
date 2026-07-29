import 'package:hive_ce/hive.dart';

import '../customer_model.dart';

final class CustomerModelAdapter extends TypeAdapter<CustomerModel> {
  @override
  final int typeId = 0;

  @override
  CustomerModel read(BinaryReader reader) {
    return CustomerModel(
      id: reader.readString(),
      name: reader.readString(),
      email: reader.readString(),
      phone: reader.readBool() ? reader.readString() : null,
      address: reader.readBool() ? reader.readString() : null,
      avatarUrl: reader.readBool() ? reader.readString() : null,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, CustomerModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.email);
    writer.writeBool(obj.phone != null);
    if (obj.phone != null) writer.writeString(obj.phone!);
    writer.writeBool(obj.address != null);
    if (obj.address != null) writer.writeString(obj.address!);
    writer.writeBool(obj.avatarUrl != null);
    if (obj.avatarUrl != null) writer.writeString(obj.avatarUrl!);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
