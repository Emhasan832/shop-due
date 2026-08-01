import 'package:hive_ce/hive.dart';

import '../reminder_model.dart';

final class ReminderModelAdapter extends TypeAdapter<ReminderModel> {
  @override
  final int typeId = 7;

  @override
  ReminderModel read(BinaryReader reader) {
    return ReminderModel(
      id: reader.readString(),
      customerId: reader.readString(),
      amount: reader.readDouble(),
      note: reader.readString(),
      remindDate: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      isDone: reader.readBool(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, ReminderModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.customerId);
    writer.writeDouble(obj.amount);
    writer.writeString(obj.note);
    writer.writeInt(obj.remindDate.millisecondsSinceEpoch);
    writer.writeBool(obj.isDone);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
