import 'package:hive_flutter/hive_flutter.dart';
import '../models/note_model.dart';
import '../utils/constants.dart';

/// Handles all local persistence for notes using Hive.
/// Initialized once in main.dart before the app runs.
class HiveService {
  static Box<NoteModel>? _box;

  static Future<void> init() async {
    await Hive.initFlutter();
    Hive.registerAdapter(NoteModelAdapter());
    Hive.registerAdapter(NoteColorAdapter());
    _box = await Hive.openBox<NoteModel>(AppConstants.hiveNotesBox);
  }

  static Box<NoteModel> get box {
    if (_box == null) {
      throw Exception('HiveService not initialized. Call HiveService.init() first.');
    }
    return _box!;
  }

  static List<NoteModel> getAllNotes() => box.values.toList();

  static Future<void> saveNote(NoteModel note) async {
    await box.put(note.id, note);
  }

  static Future<void> deleteNote(String id) async {
    await box.delete(id);
  }

  static NoteModel? getNote(String id) => box.get(id);
}
