import 'package:hive_ce/hive.dart';

import '../../../core/domain/entities/due.dart';
import '../due_model.dart';

final class DueModelAdapter extends TypeAdapter<DueModel> {
  @override
  final int typeId = 5;

  @override
  DueModel read(BinaryReader reader) {
    return DueModel(
      id: reader.readString(),
      customerId: reader.readString(),
      amount: reader.readDouble(),
      remainingAmount: reader.readDouble(),
      description: reader.readString(),
      status: DueStatus.values[reader.readByte()],
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, DueModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.customerId);
    writer.writeDouble(obj.amount);
    writer.writeDouble(obj.remainingAmount);
    writer.writeString(obj.description);
    writer.writeByte(obj.status.index);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
  }
}
