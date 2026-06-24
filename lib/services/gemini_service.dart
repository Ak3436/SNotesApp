import 'package:google_generative_ai/google_generative_ai.dart';
import '../utils/constants.dart';

/// Wraps the Gemini API for every AI feature the app needs:
/// - Auto title generation
/// - Summarization
/// - Grammar / clarity fix
/// - Expanding short notes into fuller text
///
/// IMPORTANT: Put your Gemini API key in lib/utils/constants.dart
class GeminiService {
  final GenerativeModel _model;

  GeminiService(String apiKey)
      : _model = GenerativeModel(
    model: AppConstants.geminiModel,
    apiKey: apiKey,
    generationConfig: GenerationConfig(
      temperature: 0.7,
      maxOutputTokens: 1024,
    ),
  );

  /// Calls the model with automatic retry for transient server errors
  /// (HTTP 503 / UNAVAILABLE = "model overloaded, try again"). This is
  /// common on the free tier during peak hours and is NOT a bug in your
  /// code — it just means Google's servers are busy right now.
  Future<String> _generate(String prompt, {int maxRetries = 3}) async {
    int attempt = 0;
    Duration delay = const Duration(seconds: 2);

    while (true) {
      try {
        final response = await _model.generateContent([Content.text(prompt)]);
        final text = response.text?.trim();
        if (text == null || text.isEmpty) {
          throw Exception('Empty response from AI');
        }
        return text;
      } catch (e) {
        final isOverloaded = e.toString().contains('503') ||
            e.toString().toLowerCase().contains('unavailable') ||
            e.toString().toLowerCase().contains('overloaded');

        attempt++;
        if (isOverloaded && attempt <= maxRetries) {
          await Future.delayed(delay);
          delay *= 2; // exponential backoff: 2s, 4s, 8s
          continue;
        }

        if (isOverloaded) {
          throw Exception(
              'Gemini is currently overloaded (high demand). Please wait a moment and try again.');
        }
        throw Exception('AI request failed: $e');
      }
    }
  }

  /// Generates a short, catchy title (max ~6 words) from note content.
  Future<String> generateTitle(String content) async {
    final prompt =
        'Generate a short, clear title (maximum 6 words, no quotes, no punctuation at the end) '
        'for the following note. Reply with ONLY the title, nothing else.\n\n'
        'Note content:\n$content';
    final result = await _generate(prompt);
    return result.replaceAll('"', '').replaceAll('*', '').trim();
  }

  /// Summarizes note content into 2-3 concise sentences.
  Future<String> summarize(String content) async {
    final prompt =
        'Summarize the following note in 2-3 concise sentences. '
        'Keep it simple and clear. Reply with ONLY the summary text.\n\n'
        'Note content:\n$content';
    return _generate(prompt);
  }

  /// Fixes grammar, spelling and improves clarity while preserving meaning and tone.
  Future<String> fixGrammar(String content) async {
    final prompt =
        'Fix grammar, spelling and punctuation in the following text. '
        'Keep the original meaning, tone and language. Do not add new ideas. '
        'Reply with ONLY the corrected text.\n\n'
        'Text:\n$content';
    return _generate(prompt);
  }

  /// Expands short/bullet-style notes into fuller, well-written text.
  Future<String> expandNote(String content) async {
    final prompt =
        'Expand the following short note into a more detailed, well-written paragraph '
        'while keeping the original meaning and tone. Reply with ONLY the expanded text.\n\n'
        'Note:\n$content';
    return _generate(prompt);
  }

  /// Suggests 1-4 short topical tags for the note (e.g. "work", "idea", "health").
  Future<List<String>> suggestTags(String content) async {
    final prompt =
        'Suggest 1 to 4 short topical tags (single words, lowercase) for this note. '
        'Reply with ONLY the tags separated by commas, nothing else.\n\n'
        'Note:\n$content';
    final result = await _generate(prompt);
    return result
        .split(',')
        .map((t) => t.trim().toLowerCase())
        .where((t) => t.isNotEmpty)
        .take(4)
        .toList();
  }

  /// General-purpose chat-style ask, used by the "Ask AI about this note" feature.
  Future<String> askAboutNote(String noteContent, String question) async {
    final prompt =
        'You are a helpful assistant answering a question about the user\'s note.\n\n'
        'Note content:\n$noteContent\n\n'
        'Question: $question\n\n'
        'Answer clearly and concisely based on the note content.';
    return _generate(prompt);
  }
}