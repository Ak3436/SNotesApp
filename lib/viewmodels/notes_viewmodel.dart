import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';
import '../models/note_model.dart';
import '../services/hive_service.dart';

enum SortOrder { newest, oldest, titleAZ }

/// Manages the list of notes: loading, creating, updating, deleting,
/// pinning, searching and sorting. The View layer only talks to this.
class NotesViewModel extends ChangeNotifier {
  List<NoteModel> _notes = [];
  String _searchQuery = '';
  SortOrder _sortOrder = SortOrder.newest;

  List<NoteModel> get notes => _filteredAndSorted();
  String get searchQuery => _searchQuery;
  SortOrder get sortOrder => _sortOrder;

  NotesViewModel() {
    loadNotes();
  }

  void loadNotes() {
    _notes = HiveService.getAllNotes();
    notifyListeners();
  }

  List<NoteModel> _filteredAndSorted() {
    List<NoteModel> list = _notes;

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((n) {
        return n.title.toLowerCase().contains(q) ||
            n.content.toLowerCase().contains(q) ||
            n.tags.any((t) => t.toLowerCase().contains(q));
      }).toList();
    }

    switch (_sortOrder) {
      case SortOrder.newest:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case SortOrder.oldest:
        list.sort((a, b) => a.updatedAt.compareTo(b.updatedAt));
        break;
      case SortOrder.titleAZ:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
        break;
    }

    // Pinned notes always float to top, preserving the chosen sort within each group.
    final pinned = list.where((n) => n.isPinned).toList();
    final unpinned = list.where((n) => !n.isPinned).toList();
    return [...pinned, ...unpinned];
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSortOrder(SortOrder order) {
    _sortOrder = order;
    notifyListeners();
  }

  Future<NoteModel> createNote({
    required String title,
    required String content,
    NoteColor color = NoteColor.defaultColor,
    List<String> tags = const [],
  }) async {
    final now = DateTime.now();
    final note = NoteModel(
      id: const Uuid().v4(),
      title: title,
      content: content,
      createdAt: now,
      updatedAt: now,
      color: color,
      tags: tags,
    );
    await HiveService.saveNote(note);
    loadNotes();
    return note;
  }

  Future<void> updateNote(NoteModel note) async {
    await HiveService.saveNote(note);
    loadNotes();
  }

  Future<void> deleteNote(String id) async {
    await HiveService.deleteNote(id);
    loadNotes();
  }

  Future<void> togglePin(NoteModel note) async {
    final updated = note.copyWith(isPinned: !note.isPinned);
    await HiveService.saveNote(updated);
    loadNotes();
  }

  int get totalNotes => _notes.length;
  int get pinnedCount => _notes.where((n) => n.isPinned).length;
}
