import 'package:flutter/foundation.dart';
import '../models/note_model.dart';
import '../services/gemini_service.dart';
import '../services/voice_service.dart';

enum AiActionState { idle, loading, success, error }

/// Manages the state for the note editor screen:
/// - editing title/content/color/tags of one note
/// - calling Gemini for title/summary/grammar/expand/tags/ask
/// - voice dictation (speech-to-text) and read-aloud (text-to-speech)
class NoteEditorViewModel extends ChangeNotifier {
  final GeminiService _geminiService;
  final VoiceService _voiceService = VoiceService();

  NoteEditorViewModel(this._geminiService);

  String title = '';
  String content = '';
  NoteColor color = NoteColor.defaultColor;
  List<String> tags = [];
  String? aiSummary;

  AiActionState aiState = AiActionState.idle;
  String? aiError;

  bool isListening = false;
  bool isSpeaking = false;
  String dictatedText = '';
  String? voiceError;
  String _contentBeforeVoice = '';

  void loadFromNote(NoteModel note) {
    title = note.title;
    content = note.content;
    color = note.color;
    tags = note.tags;
    aiSummary = note.aiSummary;
    notifyListeners();
  }

  void setTitle(String value) {
    title = value;
    notifyListeners();
  }

  void setContent(String value) {
    content = value;
    notifyListeners();
  }

  void setColor(NoteColor value) {
    color = value;
    notifyListeners();
  }

  // ---------------- AI Actions ----------------

  Future<void> _runAiAction(Future<void> Function() action) async {
    if (content.trim().isEmpty) {
      aiState = AiActionState.error;
      aiError = 'Write something in the note first.';
      notifyListeners();
      return;
    }
    aiState = AiActionState.loading;
    aiError = null;
    notifyListeners();
    try {
      await action();
      aiState = AiActionState.success;
    } catch (e) {
      aiState = AiActionState.error;
      aiError = e.toString().replaceAll('Exception: ', '');
    }
    notifyListeners();
  }

  Future<void> generateTitle() async {
    await _runAiAction(() async {
      title = await _geminiService.generateTitle(content);
    });
  }

  Future<void> generateSummary() async {
    await _runAiAction(() async {
      aiSummary = await _geminiService.summarize(content);
    });
  }

  Future<void> fixGrammar() async {
    await _runAiAction(() async {
      content = await _geminiService.fixGrammar(content);
    });
  }

  Future<void> expandNote() async {
    await _runAiAction(() async {
      content = await _geminiService.expandNote(content);
    });
  }

  Future<void> suggestTags() async {
    await _runAiAction(() async {
      tags = await _geminiService.suggestTags(content);
    });
  }

  Future<String> askAboutNote(String question) async {
    return _geminiService.askAboutNote(content, question);
  }

  void clearAiError() {
    aiError = null;
    aiState = AiActionState.idle;
    notifyListeners();
  }

  void clearVoiceError() {
    voiceError = null;
    notifyListeners();
  }

  // ---------------- Voice Actions ----------------

  Future<void> startVoiceInput() async {
    _contentBeforeVoice = content.trim();
    dictatedText = '';
    voiceError = null;
    isListening = true;
    notifyListeners();
    final started = await _voiceService.startListening(
      onResult: (text) {
        dictatedText = text.trim();
        if (dictatedText.isEmpty) {
          content = _contentBeforeVoice;
        } else if (_contentBeforeVoice.isEmpty) {
          content = dictatedText;
        } else {
          content = '$_contentBeforeVoice $dictatedText';
        }
        notifyListeners();
      },
    );
    if (!started) {
      isListening = false;
      voiceError = 'Microphone permission nahi mili. Please permission allow karein.';
      notifyListeners();
    }
  }

  Future<void> stopVoiceInput() async {
    await _voiceService.stopListening();
    isListening = false;
    notifyListeners();
  }

  Future<void> readNoteAloud() async {
    final textToRead = content.trim().isEmpty ? title : content;
    if (textToRead.trim().isEmpty) return;
    isSpeaking = true;
    notifyListeners();
    await _voiceService.speak(textToRead);
  }

  Future<void> stopReading() async {
    await _voiceService.stopSpeaking();
    isSpeaking = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _voiceService.stopSpeaking();
    _voiceService.stopListening();
    super.dispose();
  }
}
