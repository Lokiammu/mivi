// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recording_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class RecordingModelAdapter extends TypeAdapter<RecordingModel> {
  @override
  final int typeId = 0;

  @override
  RecordingModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return RecordingModel(
      id: fields[0] as String,
      fileName: fields[1] as String,
      filePath: fields[2] as String,
      createdAt: fields[3] as DateTime,
      durationInSeconds: fields[4] as int,
      fileSizeInBytes: fields[5] as int,
      format: fields[6] as String,
      sampleRate: fields[7] as int,
      bluetoothDeviceName: fields[8] as String?,
      isFromBluetooth: fields[9] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, RecordingModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.fileName)
      ..writeByte(2)
      ..write(obj.filePath)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.durationInSeconds)
      ..writeByte(5)
      ..write(obj.fileSizeInBytes)
      ..writeByte(6)
      ..write(obj.format)
      ..writeByte(7)
      ..write(obj.sampleRate)
      ..writeByte(8)
      ..write(obj.bluetoothDeviceName)
      ..writeByte(9)
      ..write(obj.isFromBluetooth);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is RecordingModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
