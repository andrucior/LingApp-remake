import 'dart:convert';

import 'package:crypto/crypto.dart';
import '../../llm/domain/chat_provider.dart';
import '../../llm/domain/llm_message.dart';
import '../domain/flashcard.dart';

/// Thrown when flashcards cannot be generated from a source.
class FlashcardGenerationException implements Exception {
  /// Creates an exception with an explanatory [message] and optional [cause].
  FlashcardGenerationException(this.message, {this.cause});

  /// Human-readable description of what went wrong.
  final String message;

  /// The underlying error, when the failure originated downstream.
  final Object? cause;

  @override
  String toString() =>
      'FlashcardGenerationException: $message'
      '${cause == null ? '' : ' (caused by $cause)'}';
}

/// Produces [Flashcard]s from raw study material using the LLM.
abstract interface class FlashcardGenerationService {
  /// Generates flashcards from raw text, a video transcript, or an audio
  /// transcription.
  ///
  /// Throws [ArgumentError] when [source] is blank and
  /// [FlashcardGenerationException] when the model fails or returns output
  /// that does not contain any valid flashcards.
  Future<List<Flashcard>> generateFlashcards(String source);
}

/// [FlashcardGenerationService] backed by the chat engine abstraction
/// ([ChatProvider]).
class LlmFlashcardGenerationService implements FlashcardGenerationService {
  /// Creates a service that prompts the currently loaded model of [provider].
  LlmFlashcardGenerationService({
    required this._provider,
    this.params = const ChatParams(
      temperature: 0.2,
      maxTokens: 1024,
    ),
  });

  final ChatProvider _provider;

  /// Generation parameters favoring deterministic, structured output.
  final ChatParams params;

  static const _systemPrompt =
      'You create study flashcards from learning material such as raw text, '
      'video transcripts, or audio transcriptions.\n'
      'Respond with ONLY a JSON array - no explanations, no markdown fences. '
      'Each element is an object with exactly two string fields:\n'
      '- "caption": the key term, phrase, or question, kept in the language '
      'of the material\n'
      '- "translation": its equivalent or concise explanation; use English '
      'when the material is in another language, otherwise restate it '
      'briefly\n'
      'Example:\n'
      '[{"caption":"hola","translation":"hello"},'
      '{"caption":"¿Cómo estás?","translation":"How are you?"}]';

  @override
  Future<List<Flashcard>> generateFlashcards(String source) async {
    final trimmedSource = source.trim();
    if (trimmedSource.isEmpty) {
      throw ArgumentError.value(source, 'source', 'must not be blank');
    }

    try {
      final completion = await _collectCompletion(trimmedSource);
      return _parseFlashcards(completion);
    } on ArgumentError {
      rethrow;
    } on FlashcardGenerationException {
      rethrow;
    } catch (error) {
      throw FlashcardGenerationException(
        'Failed to generate flashcards from the provided source.',
        cause: error,
      );
    }
  }

  Future<String> _collectCompletion(String source) async {
    final buffer = StringBuffer();
    await for (final chunk in _provider.generate(_buildRequest(source))) {
      buffer.write(chunk);
    }
    final completion = buffer.toString().trim();
    if (completion.isEmpty) {
      throw FlashcardGenerationException(
        'The model returned an empty response.',
      );
    }
    return completion;
  }

  ChatRequest _buildRequest(String source) => ChatRequest(
        messages: [
          const LlmMessage(role: LlmMessageRole.system, text: _systemPrompt),
          LlmMessage(role: LlmMessageRole.user, text: source),
        ],
        params: params,
      );

  List<Flashcard> _parseFlashcards(String completion) {
    final cards = <Flashcard>[];
    for (final entry in _decodeEntries(completion)) {
      final card = _toFlashcard(entry);
      if (card != null) cards.add(card);
    }
    if (cards.isEmpty) {
      throw FlashcardGenerationException(
        'The model response contained no valid flashcards.',
      );
    }
    return List.unmodifiable(cards);
  }

  Iterable<dynamic> _decodeEntries(String completion) sync* {
    final jsonArray = _extractJsonArray(completion);
    final Object? decoded;
    try {
      decoded = jsonDecode(jsonArray);
    } on FormatException catch (error) {
      throw FlashcardGenerationException(
        'The model response was not valid JSON.',
        cause: error,
      );
    }
    if (decoded is! List) {
      throw FlashcardGenerationException(
        'The model response was not a JSON array.',
      );
    }
    yield* decoded;
  }

  String _extractJsonArray(String completion) {
    final start = completion.indexOf('[');
    final end = completion.lastIndexOf(']');
    if (start == -1 || end <= start) {
      throw FlashcardGenerationException(
        'The model response did not contain a JSON array.',
      );
    }
    return completion.substring(start, end + 1);
  }

  Flashcard? _toFlashcard(Object? entry) {
    if (entry is! Map) return null;
    final caption = entry['caption'];
    final translation = entry['translation'];
    if (caption is! String || translation is! String) return null;
    final trimmedCaption = caption.trim();
    final trimmedTranslation = translation.trim();
    if (trimmedCaption.isEmpty || trimmedTranslation.isEmpty) return null;
    return Flashcard(
      id: _flashcardId(trimmedCaption, trimmedTranslation),
      caption: trimmedCaption,
      translation: trimmedTranslation,
    );
  }

  String _flashcardId(String caption, String translation) =>
      sha256.convert(utf8.encode('$caption\n$translation')).toString();
}
