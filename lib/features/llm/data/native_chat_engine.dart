import 'dart:async';

import '../../../src/rust/api/simple.dart' as rust;
import 'chat_engine.dart';

/// A [ChatEngine] that uses the native Rust LLM backend.
class NativeChatEngine implements ChatEngine {
  NativeChatEngine();

  bool _initialized = false;
  String? _loadedModelPath;
  StreamSubscription<String>? _currentGeneration;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    try {
      rust.initializeEngine();
      _initialized = true;
    } catch (e) {
      throw Exception('Failed to initialize native engine: $e');
    }
  }

  @override
  Future<void> loadModel(String path) async {
    if (!_initialized) {
      await initialize();
    }
    try {
      rust.loadModel(path: path);
      _loadedModelPath = path;
    } catch (e) {
      throw Exception('Failed to load model from $path: $e');
    }
  }

  @override
  Future<void> unloadModel() async {
    if (!_initialized) return;
    try {
      rust.unloadModel();
      _loadedModelPath = null;
    } catch (e) {
      throw Exception('Failed to unload model: $e');
    }
  }

  @override
  Stream<String> generate(String prompt, GenParams params) async* {
    if (!_initialized || _loadedModelPath == null) {
      yield 'Model not loaded';
      return;
    }

    try {
      // Call the native generate function and subscribe to the stream
      final generationStream = await rust.generate(
        prompt: prompt,
        temperature: params.temperature.toDouble(),
        topP: params.topP.toDouble(),
        maxTokens: params.maxTokens,
        contextSize: params.contextSize,
      );

      // Forward all chunks from the native stream
      await for (final chunk in generationStream) {
        yield chunk;
      }
    } catch (e) {
      yield 'Error during generation: $e';
    }
  }

  @override
  void cancel() {
    _currentGeneration?.cancel();
  }

  void dispose() {
    _currentGeneration?.cancel();
  }
}
