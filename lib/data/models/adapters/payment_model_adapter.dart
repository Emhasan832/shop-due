import 'package:hive_ce/hive.dart';

import '../payment_model.dart';

final class PaymentModelAdapter extends TypeAdapter<PaymentModel> {
  @override
  final int typeId = 6;

  @override
  PaymentModel read(BinaryReader reader) {
    return PaymentModel(
      id: reader.readString(),
      dueId: reader.readString(),
      customerId: reader.readString(),
      amount: reader.readDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
    );
  }

  @override
  void write(BinaryWriter writer, PaymentModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.dueId);
    writer.writeString(obj.customerId);
    writer.writeDouble(obj.amount);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
  }
}
