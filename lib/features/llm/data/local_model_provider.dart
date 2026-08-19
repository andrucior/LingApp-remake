import '../domain/chat_model_descriptor.dart';
import '../domain/chat_provider.dart';
import 'chat_engine.dart';
import 'model_repository.dart';

/// A [ChatProvider] that downloads a GGUF model and runs it on-device.
///
/// Adapts the low-level [ChatEngine] (the FRB/llama.cpp wrapper) and the
/// [ModelRepository] download logic behind the provider contract, so the rest
/// of the app never depends on the native engine directly.
class LocalModelProvider implements ChatProvider {
  /// Creates a local provider around [_engine] and [_repository].
  LocalModelProvider({required this._engine, required this._repository});

  final ChatEngine _engine;
  final ModelRepository _repository;

  @override
  Future<void> initialize() => _engine.initialize();

  @override
  Future<void> loadModel(
    ChatModelDescriptor descriptor, {
    void Function(double progress)? onProgress,
  }) async {
    switch (descriptor) {
      case LocalChatModelDescriptor():
        await _loadLocalModel(descriptor, onProgress);
      case RemoteChatModelDescriptor():
        throw UnsupportedError(
          'LocalModelProvider cannot load a remote model: ${descriptor.id}',
        );
    }
  }

  Future<void> _loadLocalModel(
    LocalChatModelDescriptor model,
    void Function(double progress)? onProgress,
  ) async {
    final isDownloaded = await _repository.isModelDownloaded(model);
    final modelPath = isDownloaded
        ? await _repository.localModelPath(model)
        : await _downloadModel(model, onProgress);
    await _engine.loadModel(modelPath);
  }

  Future<String> _downloadModel(
    LocalChatModelDescriptor model,
    void Function(double progress)? onProgress,
  ) async {
    const zero = 0;
    await _repository.downloadModel(
      model,
      onProgress: (received, total) {
        if (onProgress != null) {
          onProgress(total <= zero ? 0 : received / total);
        }
      },
    );
    return await _repository.localModelPath(model);
  }

  @override
  Future<void> unloadModel() => _engine.unloadModel();

  @override
  Stream<String> generate(ChatRequest request) {
    final prompt = request.messages
        .where((message) => message.text.isNotEmpty)
        .map((message) => message.text)
        .join('\n');
    final params = request.params;
    return _engine.generate(
      prompt,
      GenParams(
        temperature: params.temperature,
        topP: params.topP,
        maxTokens: params.maxTokens,
        contextSize: params.contextSize,
      ),
    );
  }

  @override
  void cancel() => _engine.cancel();
}
