import 'package:hive_ce/hive.dart';

import '../../../core/domain/entities/transaction.dart';
import '../transaction_model.dart';

final class TransactionItemModelAdapter extends TypeAdapter<TransactionItemModel> {
  const TransactionItemModelAdapter();

  @override
  final int typeId = 1;

  @override
  TransactionItemModel read(BinaryReader reader) {
    return TransactionItemModel(
      productId: reader.readString(),
      productName: reader.readString(),
      quantity: reader.readInt(),
      unitPrice: reader.readDouble(),
    );
  }

  @override
  void write(BinaryWriter writer, TransactionItemModel obj) {
    writer.writeString(obj.productId);
    writer.writeString(obj.productName);
    writer.writeInt(obj.quantity);
    writer.writeDouble(obj.unitPrice);
  }
}

final class TransactionModelAdapter extends TypeAdapter<TransactionModel> {
  const TransactionModelAdapter();

  @override
  final int typeId = 2;

  @override
  TransactionModel read(BinaryReader reader) {
    final itemsLength = reader.readInt();
    final items = List.generate(
      itemsLength,
      (_) => TransactionItemModel(
        productId: reader.readString(),
        productName: reader.readString(),
        quantity: reader.readInt(),
        unitPrice: reader.readDouble(),
      ),
    );

    return TransactionModel(
      id: reader.readString(),
      customerId: reader.readString(),
      amount: reader.readDouble(),
      status: TransactionStatus.values[reader.readInt()],
      items: items,
      createdAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(reader.readInt()),
      type: TransactionType.values[reader.readInt()],
      description: reader.readString(),
    );
  }

  @override
  void write(BinaryWriter writer, TransactionModel obj) {
    writer.writeInt(obj.items.length);
    for (final item in obj.items) {
      writer.writeString(item.productId);
      writer.writeString(item.productName);
      writer.writeInt(item.quantity);
      writer.writeDouble(item.unitPrice);
    }

    writer.writeString(obj.id);
    writer.writeString(obj.customerId);
    writer.writeDouble(obj.amount);
    writer.writeInt(obj.status.index);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.updatedAt.millisecondsSinceEpoch);
    writer.writeInt(obj.type.index);
    writer.writeString(obj.description);
  }
}

final class TransactionStatusAdapter extends TypeAdapter<TransactionStatus> {
  const TransactionStatusAdapter();

  @override
  final int typeId = 4;

  @override
  TransactionStatus read(BinaryReader reader) {
    return TransactionStatus.values[reader.readInt()];
  }

  @override
  void write(BinaryWriter writer, TransactionStatus obj) {
    writer.writeInt(obj.index);
  }
}

final class TransactionTypeAdapter extends TypeAdapter<TransactionType> {
  const TransactionTypeAdapter();

  @override
  final int typeId = 7;

  @override
  TransactionType read(BinaryReader reader) {
    return TransactionType.values[reader.readInt()];
  }

  @override
  void write(BinaryWriter writer, TransactionType obj) {
    writer.writeInt(obj.index);
  }
}
