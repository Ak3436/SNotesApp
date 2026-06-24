import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../viewmodels/notes_viewmodel.dart';
import '../../viewmodels/theme_viewmodel.dart';
import '../widgets/empty_notes_view.dart';
import '../widgets/note_card.dart';
import 'note_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isSearchActive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notesVM = context.watch<NotesViewModel>();
    final themeVM = context.watch<ThemeViewModel>();
    final notes = notesVM.notes;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: _buildHeader(context, notesVM, themeVM),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              sliver: SliverToBoxAdapter(
                child: _buildSearchBar(notesVM),
              ),
            ),
            if (notes.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyNotesView(isSearching: _isSearchActive),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 0.82,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final note = notes[index];
                      return NoteCard(
                        note: note,
                        index: index,
                        onTap: () => _openEditor(context, noteId: note.id),
                        onPinToggle: () => notesVM.togglePin(note),
                        onDelete: () => _confirmDelete(context, notesVM, note.id),
                      );
                    },
                    childCount: notes.length,
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.4),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: () => _openEditor(context),
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, NotesViewModel notesVM, ThemeViewModel themeVM) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Smart Notes',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                '${notesVM.totalNotes} notes · ${notesVM.pinnedCount} pinned',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondaryLight,
                    ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () => themeVM.toggleTheme(),
          icon: Icon(
            themeVM.isDarkMode ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          ),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).cardTheme.color,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
        ),
        const SizedBox(width: 8),
        PopupMenuButton<SortOrder>(
          icon: const Icon(Icons.sort_rounded),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).cardTheme.color,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          onSelected: (order) => notesVM.setSortOrder(order),
          itemBuilder: (context) => const [
            PopupMenuItem(value: SortOrder.newest, child: Text('Newest first')),
            PopupMenuItem(value: SortOrder.oldest, child: Text('Oldest first')),
            PopupMenuItem(value: SortOrder.titleAZ, child: Text('Title A-Z')),
          ],
        ),
      ],
    );
  }

  Widget _buildSearchBar(NotesViewModel notesVM) {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() => _isSearchActive = value.isNotEmpty);
        notesVM.setSearchQuery(value);
      },
      decoration: InputDecoration(
        hintText: 'Search notes...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _isSearchActive
            ? IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () {
                  _searchController.clear();
                  setState(() => _isSearchActive = false);
                  notesVM.setSearchQuery('');
                },
              )
            : null,
      ),
    );
  }

  void _openEditor(BuildContext context, {String? noteId}) {
    Navigator.push(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 350),
        pageBuilder: (_, __, ___) => NoteEditorScreen(noteId: noteId),
        transitionsBuilder: (_, animation, __, child) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.05),
                end: Offset.zero,
              ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
              child: child,
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, NotesViewModel notesVM, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete note?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              notesVM.deleteNote(id);
              Navigator.pop(ctx);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
