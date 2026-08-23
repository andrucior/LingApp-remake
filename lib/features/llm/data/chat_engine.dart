import 'dart:async';

import '../domain/llm_message.dart';

/// Generation parameters for the local LLM backend.
class GenParams {
  const GenParams({
    this.temperature = 0.7,
    this.topP = 0.9,
    this.maxTokens = 256,
    this.contextSize = 2048,
  });

  final double temperature;
  final double topP;
  final int maxTokens;
  final int contextSize;
}

/// A thin abstraction over the native or stubbed model engine.
abstract class ChatEngine {
  /// Initializes native resources if needed.
  Future<void> initialize();

  /// Loads a model from a local file path.
  Future<void> loadModel(String path);

  /// Releases any resources associated with the loaded model.
  Future<void> unloadModel();

  /// Generates assistant text as a stream of token chunks for [messages].
  /// Implementations format [messages] into a prompt themselves (e.g. via a
  /// chat template) — callers pass the raw conversation, not a string.
  Stream<String> generate(List<LlmMessage> messages, GenParams params);

  /// Cancels an ongoing generation stream.
  void cancel();
}

/// A placeholder engine for early UI integration.
class StubChatEngine implements ChatEngine {
  String? _loadedModelPath;
  bool _cancelled = false;

  @override
  Future<void> initialize() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }

  @override
  Future<void> loadModel(String path) async {
    _loadedModelPath = path;
    await Future<void>.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> unloadModel() async {
    _loadedModelPath = null;
    _cancelled = false;
  }

  @override
  Stream<String> generate(List<LlmMessage> messages, GenParams params) async* {
    _cancelled = false;
    final response = <String>[
      'Przygotowuję',
      'odpowiedź',
      'dla',
      'wpisanego',
      'pytania.',
      'Ten',
      'tekst',
      'to',
      'szykowany',
      'placeholder',
      'dla',
      'całego',
      'silnika',
      'LLM.',
    ];

    if (_loadedModelPath == null) {
      yield 'Model nie jest załadowany.';
      return;
    }

    for (final chunk in response) {
      if (_cancelled) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 180));
      yield '$chunk ';
    }
  }

  @override
  void cancel() {
    _cancelled = true;
  }
}
