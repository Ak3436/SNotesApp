import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../models/note_model.dart';
import '../../services/gemini_service.dart';
import '../../services/hive_service.dart';
import '../../utils/constants.dart';
import '../../viewmodels/note_editor_viewmodel.dart';
import '../../viewmodels/notes_viewmodel.dart';
import '../widgets/ai_action_chip.dart';
import '../widgets/color_picker_row.dart';

class NoteEditorScreen extends StatefulWidget {
  final String? noteId;

  const NoteEditorScreen({super.key, this.noteId});

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late NoteEditorViewModel _editorVM;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  NoteModel? _existingNote;

  bool get _isEditing => _existingNote != null;

  @override
  void initState() {
    super.initState();
    _editorVM = NoteEditorViewModel(GeminiService(AppConstants.geminiApiKey));

    if (widget.noteId != null) {
      _existingNote = HiveService.getNote(widget.noteId!);
      if (_existingNote != null) {
        _editorVM.loadFromNote(_existingNote!);
        _titleController.text = _existingNote!.title;
        _contentController.text = _existingNote!.content;
      }
    }

    _editorVM.addListener(_syncControllersFromVM);
  }

  void _syncControllersFromVM() {
    if (_titleController.text != _editorVM.title) {
      _titleController.value = _titleController.value.copyWith(
        text: _editorVM.title,
        selection: TextSelection.collapsed(offset: _editorVM.title.length),
      );
    }
    if (_contentController.text != _editorVM.content) {
      _contentController.value = _contentController.value.copyWith(
        text: _editorVM.content,
        selection: TextSelection.collapsed(offset: _editorVM.content.length),
      );
    }

    final message = _editorVM.aiError ?? _editorVM.voiceError;
    if (message != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
        if (_editorVM.aiError != null) _editorVM.clearAiError();
        if (_editorVM.voiceError != null) _editorVM.clearVoiceError();
      });
    }
  }

  @override
  void dispose() {
    _editorVM.removeListener(_syncControllersFromVM);
    _editorVM.dispose();
    _titleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  bool _hasUnsavedChanges() {
    if (_existingNote == null) {
      return _editorVM.title.trim().isNotEmpty || _editorVM.content.trim().isNotEmpty;
    }

    return _editorVM.title.trim() != _existingNote!.title ||
        _editorVM.content.trim() != _existingNote!.content ||
        _editorVM.color != _existingNote!.color ||
        _editorVM.tags.join(',') != _existingNote!.tags.join(',') ||
        _editorVM.aiSummary != _existingNote!.aiSummary;
  }

  Future<void> _handleBack() async {
    if (!_hasUnsavedChanges()) {
      if (mounted) Navigator.pop(context);
      return;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Discard changes?'),
        content: const Text('Your note will save only after you tap Save note.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Keep editing')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Discard', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );

    if (shouldDiscard == true && mounted) Navigator.pop(context);
  }

  Future<void> _saveAndExit() async {
    final notesVM = context.read<NotesViewModel>();
    final title = _editorVM.title.trim();
    final content = _editorVM.content.trim();

    if (title.isEmpty && content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please write something before saving.'),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
      return;
    }

    final finalTitle = title.isEmpty ? 'Untitled' : title;

    if (_existingNote != null) {
      final updated = _existingNote!.copyWith(
        title: finalTitle,
        content: content,
        updatedAt: DateTime.now(),
        color: _editorVM.color,
        tags: _editorVM.tags,
        aiSummary: _editorVM.aiSummary,
      );
      await notesVM.updateNote(updated);
    } else {
      await notesVM.createNote(
        title: finalTitle,
        content: content,
        color: _editorVM.color,
        tags: _editorVM.tags,
      );
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _editorVM,
      child: Consumer<NoteEditorViewModel>(
        builder: (context, vm, _) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final noteColor = isDark
              ? AppColors.noteColorsDark[vm.color]!
              : AppColors.noteColorsLight[vm.color]!;
          final surfaceColor = isDark ? AppColors.darkCard : Colors.white;

          return WillPopScope(
            onWillPop: () async {
              await _handleBack();
              return false;
            },
            child: Scaffold(
              backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
              appBar: AppBar(
                title: Text(_isEditing ? 'Edit note' : 'New note'),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Back',
                  onPressed: _handleBack,
                ),
                actions: [
                  IconButton(
                    icon: Icon(vm.isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded),
                    tooltip: vm.isSpeaking ? 'Stop reading' : 'Listen to note',
                    onPressed: vm.isSpeaking ? vm.stopReading : vm.readNoteAloud,
                  ),
                  if (_existingNote != null)
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      tooltip: 'Delete note',
                      onPressed: () => _confirmDelete(context),
                    ),
                ],
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildVoicePanel(context, vm),
                            const SizedBox(height: 14),
                            _buildEditorPanel(context, vm, noteColor, surfaceColor),
                            if (vm.tags.isNotEmpty) ...[
                              const SizedBox(height: 14),
                              _buildTags(context, vm),
                            ],
                          ],
                        ),
                      ),
                    ),
                    _buildBottomBar(context, vm),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEditorPanel(
    BuildContext context,
    NoteEditorViewModel vm,
    Color noteColor,
    Color surfaceColor,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: noteColor.withOpacity(isDark ? 0.42 : 0.9), width: 1.4),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.07),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 38,
                decoration: BoxDecoration(
                  color: noteColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black.withOpacity(0.08)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ColorPickerRow(
                  selected: vm.color,
                  onSelect: vm.setColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _titleController,
            onChanged: vm.setTitle,
            textInputAction: TextInputAction.next,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.15,
                ),
            decoration: const InputDecoration(
              hintText: 'Note title',
              border: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
          if (vm.aiSummary != null) _buildSummaryCard(context, vm),
          const SizedBox(height: 10),
          Divider(color: Theme.of(context).dividerColor.withOpacity(0.12)),
          const SizedBox(height: 6),
          TextField(
            controller: _contentController,
            onChanged: vm.setContent,
            maxLines: null,
            minLines: 11,
            keyboardType: TextInputType.multiline,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(height: 1.55),
            decoration: const InputDecoration(
              hintText: 'Write your note here...',
              border: InputBorder.none,
              filled: false,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVoicePanel(BuildContext context, NoteEditorViewModel vm) {
    final showPanel = vm.isListening || vm.dictatedText.isNotEmpty;
    if (!showPanel) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Theme.of(context).colorScheme.primary.withOpacity(0.12)),
        ),
        child: Row(
          children: [
            const Icon(Icons.mic_none_rounded, color: AppColors.primary),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tap mic to dictate. You can edit the text before saving.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: vm.isListening ? Colors.redAccent.withOpacity(0.1) : AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: vm.isListening ? Colors.redAccent.withOpacity(0.28) : AppColors.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: vm.isListening ? Colors.redAccent : AppColors.primary,
              shape: BoxShape.circle,
            ),
            child: Icon(
              vm.isListening ? Icons.graphic_eq_rounded : Icons.check_rounded,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  vm.isListening ? 'Listening now...' : 'Voice text added',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  vm.dictatedText.isEmpty ? 'Speak clearly near the microphone.' : vm.dictatedText,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTags(BuildContext context, NoteEditorViewModel vm) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: vm.tags
          .map(
            (tag) => Chip(
              label: Text('#$tag'),
              backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
              labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              padding: EdgeInsets.zero,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          )
          .toList(),
    );
  }

  Widget _buildSummaryCard(BuildContext context, NoteEditorViewModel vm) {
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary.withOpacity(0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome, size: 17, color: AppColors.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              vm.aiSummary!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.45),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context, NoteEditorViewModel vm) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(color: Theme.of(context).dividerColor.withOpacity(0.12)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildAiToolbar(context, vm),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildRoundIconButton(
                tooltip: vm.isListening ? 'Stop listening' : 'Start voice input',
                icon: vm.isListening ? Icons.stop_rounded : Icons.mic_none_rounded,
                color: vm.isListening ? Colors.redAccent : AppColors.primary,
                onPressed: () async {
                  if (vm.isListening) {
                    await vm.stopVoiceInput();
                  } else {
                    await vm.startVoiceInput();
                  }
                },
              ),
              const SizedBox(width: 10),
              _buildRoundIconButton(
                tooltip: vm.isSpeaking ? 'Stop reading' : 'Listen to text',
                icon: vm.isSpeaking ? Icons.stop_rounded : Icons.volume_up_rounded,
                color: AppColors.accent,
                onPressed: vm.isSpeaking ? vm.stopReading : vm.readNoteAloud,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _saveAndExit,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_isEditing ? 'Update note' : 'Save note'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(52),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRoundIconButton({
    required String tooltip,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 52,
      height: 52,
      child: IconButton.filled(
        tooltip: tooltip,
        style: IconButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        onPressed: onPressed,
        icon: Icon(icon),
      ),
    );
  }

  Widget _buildAiToolbar(BuildContext context, NoteEditorViewModel vm) {
    final isLoading = vm.aiState == AiActionState.loading;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          AiActionChip(
            icon: Icons.title_rounded,
            label: 'Title',
            isLoading: isLoading,
            onTap: vm.generateTitle,
          ),
          const SizedBox(width: 10),
          AiActionChip(
            icon: Icons.summarize_outlined,
            label: 'Summarize',
            isLoading: isLoading,
            onTap: vm.generateSummary,
          ),
          const SizedBox(width: 10),
          AiActionChip(
            icon: Icons.spellcheck_rounded,
            label: 'Fix grammar',
            isLoading: isLoading,
            onTap: vm.fixGrammar,
          ),
          const SizedBox(width: 10),
          AiActionChip(
            icon: Icons.unfold_more_rounded,
            label: 'Expand',
            isLoading: isLoading,
            onTap: vm.expandNote,
          ),
          const SizedBox(width: 10),
          AiActionChip(
            icon: Icons.label_outline_rounded,
            label: 'Tags',
            isLoading: isLoading,
            onTap: vm.suggestTags,
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete note?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (_existingNote != null) {
                context.read<NotesViewModel>().deleteNote(_existingNote!.id);
              }
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }
}
