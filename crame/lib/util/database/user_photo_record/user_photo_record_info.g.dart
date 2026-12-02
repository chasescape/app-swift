// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_photo_record_info.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class UserPhotoRecordInfoAdapter extends TypeAdapter<UserPhotoRecordInfo> {
  @override
  final int typeId = 1;

  @override
  UserPhotoRecordInfo read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return UserPhotoRecordInfo(
      sourceUrl: fields[0] as String?,
      photoMd5: fields[1] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, UserPhotoRecordInfo obj) {
    writer
      ..writeByte(2)
      ..writeByte(0)
      ..write(obj.sourceUrl)
      ..writeByte(1)
      ..write(obj.photoMd5);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is UserPhotoRecordInfoAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
