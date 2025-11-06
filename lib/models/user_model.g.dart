// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_model.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserModelAdapter extends TypeAdapter<UserModel> {
  @override
  final int typeId = 0;

  @override
  UserModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserModel(
      regno: fields[0] as String?,
      iqamaNo: fields[1] as String?,
      insuredName: fields[2] as String?,
      insuredNameAr: fields[3] as String?,
      mobileNo: fields[4] as String?,
      emailId: fields[5] as String?,
      identityNo: fields[6] as String?,
      language: fields[7] as String?,
      lastVisited: fields[8] as String?,
      createdAt: fields[9] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, UserModel obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.regno)
      ..writeByte(1)
      ..write(obj.iqamaNo)
      ..writeByte(2)
      ..write(obj.insuredName)
      ..writeByte(3)
      ..write(obj.insuredNameAr)
      ..writeByte(4)
      ..write(obj.mobileNo)
      ..writeByte(5)
      ..write(obj.emailId)
      ..writeByte(6)
      ..write(obj.identityNo)
      ..writeByte(7)
      ..write(obj.language)
      ..writeByte(8)
      ..write(obj.lastVisited)
      ..writeByte(9)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
