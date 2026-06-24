// GENERATED CODE - DO NOT MODIFY BY HAND
// (Hand-written here to match what build_runner would generate,
// so the project compiles immediately. If you change note_model.dart,
// run: flutter pub run build_runner build --delete-conflicting-outputs)

part of 'note_model.dart';

class NoteModelAdapter extends TypeAdapter<NoteModel> {
  @override
  final int typeId = 0;

  @override
  NoteModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return NoteModel(
      id: fields[0] as String,
      title: fields[1] as String,
      content: fields[2] as String,
      createdAt: fields[3] as DateTime,
      updatedAt: fields[4] as DateTime,
      isPinned: fields[5] as bool,
      aiSummary: fields[6] as String?,
      color: fields[7] as NoteColor,
      tags: (fields[8] as List).cast<String>(),
    );
  }

  @override
  void write(BinaryWriter writer, NoteModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.title)
      ..writeByte(2)
      ..write(obj.content)
      ..writeByte(3)
      ..write(obj.createdAt)
      ..writeByte(4)
      ..write(obj.updatedAt)
      ..writeByte(5)
      ..write(obj.isPinned)
      ..writeByte(6)
      ..write(obj.aiSummary)
      ..writeByte(7)
      ..write(obj.color)
      ..writeByte(8)
      ..write(obj.tags);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class NoteColorAdapter extends TypeAdapter<NoteColor> {
  @override
  final int typeId = 1;

  @override
  NoteColor read(BinaryReader reader) {
    switch (reader.readByte()) {
      case 0:
        return NoteColor.defaultColor;
      case 1:
        return NoteColor.peach;
      case 2:
        return NoteColor.mint;
      case 3:
        return NoteColor.lavender;
      case 4:
        return NoteColor.sky;
      case 5:
        return NoteColor.rose;
      default:
        return NoteColor.defaultColor;
    }
  }

  @override
  void write(BinaryWriter writer, NoteColor obj) {
    switch (obj) {
      case NoteColor.defaultColor:
        writer.writeByte(0);
        break;
      case NoteColor.peach:
        writer.writeByte(1);
        break;
      case NoteColor.mint:
        writer.writeByte(2);
        break;
      case NoteColor.lavender:
        writer.writeByte(3);
        break;
      case NoteColor.sky:
        writer.writeByte(4);
        break;
      case NoteColor.rose:
        writer.writeByte(5);
        break;
    }
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is NoteColorAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
