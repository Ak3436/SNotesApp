import 'package:hive/hive.dart';

part 'note_model.g.dart';

/// Note color tags - used to visually categorize notes in the UI
@HiveType(typeId: 1)
enum NoteColor {
  @HiveField(0)
  defaultColor,
  @HiveField(1)
  peach,
  @HiveField(2)
  mint,
  @HiveField(3)
  lavender,
  @HiveField(4)
  sky,
  @HiveField(5)
  rose,
}

@HiveType(typeId: 0)
class NoteModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String content;

  @HiveField(3)
  DateTime createdAt;

  @HiveField(4)
  DateTime updatedAt;

  @HiveField(5)
  bool isPinned;

  @HiveField(6)
  String? aiSummary;

  @HiveField(7)
  NoteColor color;

  @HiveField(8)
  List<String> tags;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.aiSummary,
    this.color = NoteColor.defaultColor,
    this.tags = const [],
  });

  NoteModel copyWith({
    String? title,
    String? content,
    DateTime? updatedAt,
    bool? isPinned,
    String? aiSummary,
    NoteColor? color,
    List<String>? tags,
  }) {
    return NoteModel(
      id: id,
      title: title ?? this.title,
      content: content ?? this.content,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isPinned: isPinned ?? this.isPinned,
      aiSummary: aiSummary ?? this.aiSummary,
      color: color ?? this.color,
      tags: tags ?? this.tags,
    );
  }
}
