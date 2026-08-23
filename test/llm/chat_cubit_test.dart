import 'dart:async';

import 'package:flutter_app/features/llm/data/chat_engine.dart';
import 'package:flutter_app/features/llm/data/local_model_provider.dart';
import 'package:flutter_app/features/llm/data/model_repository.dart';
import 'package:flutter_app/features/llm/data/provider_factory.dart';
import 'package:flutter_app/features/llm/domain/chat_model_descriptor.dart';
import 'package:flutter_app/features/llm/domain/llm_message.dart';
import 'package:flutter_app/features/llm/presentation/chat_cubit.dart';
import 'package:flutter_test/flutter_test.dart';

const _localModel = LocalChatModelDescriptor(
  id: 'gemma-3-1b-it',
  name: 'Gemma-3-1B-it',
  contextLength: 128000,
  fileUrl: 'https://example.com/model.gguf',
  sha256: '',
  sizeBytes: 1,
);

void main() {
  group('ChatCubit', () {
    test('loads available models and initializes the engine', () async {
      final statuses = <ChatStatus>[];
      final cubit = _buildCubit(availableModels: const [_localModel]);
      addTearDown(cubit.close);
      final subscription = cubit.stream.listen((state) {
        statuses.add(state.status);
      });

      await cubit.loadAvailableModels();

      expect(statuses, isNotEmpty);
      expect(statuses.first, ChatStatus.loading);
      expect(statuses.last, ChatStatus.ready);
      expect(cubit.state.availableModels, const [_localModel]);

      await subscription.cancel();
    });

    test('selects and loads a local model when already downloaded', () async {
      final cubit = _buildCubit(
        availableModels: const [_localModel],
        isDownloaded: true,
      );
      addTearDown(cubit.close);

      await cubit.loadAvailableModels();
      await cubit.selectModel(_localModel);

      expect(cubit.state.status, ChatStatus.ready);
      expect(
        (cubit.state.loadedModel as LocalChatModelDescriptor).id,
        'gemma-3-1b-it',
      );
    });

    test(
      'reports failure when selecting an unimplemented remote model',
      () async {
        const remoteModel = RemoteChatModelDescriptor(
          id: 'my-ft-model-v3',
          name: 'My fine-tuned model',
          contextLength: 8192,
          remoteModelId: 'my-ft-model-v3',
        );
        final cubit = _buildCubit(availableModels: const [remoteModel]);
        addTearDown(cubit.close);

        await cubit.loadAvailableModels();
        await cubit.selectModel(remoteModel);

        expect(cubit.state.status, ChatStatus.failure);
        expect(cubit.state.errorMessage, contains('not implemented'));
      },
    );

    test('streams assistant tokens and completes generation', () async {
      final cubit = _buildCubit(
        availableModels: const [_localModel],
        isDownloaded: true,
      );
      addTearDown(cubit.close);

      await cubit.loadAvailableModels();
      await cubit.selectModel(_localModel);
      await cubit.sendMessage('Hola');
      await _pumpEvents();

      final assistant = cubit.state.messages.lastWhere(
        (message) => message.role == LlmMessageRole.assistant,
      );
      expect(assistant.text, 'Hello there!');
      expect(cubit.state.isGenerating, isFalse);
      expect(cubit.state.status, ChatStatus.ready);
    });

    test('does not send a message without a loaded model', () async {
      final cubit = _buildCubit(availableModels: const [_localModel]);
      addTearDown(cubit.close);

      await cubit.sendMessage('Hola');

      expect(cubit.state.messages, isEmpty);
      expect(cubit.state.isGenerating, isFalse);
    });

    test('cancels generation', () async {
      final cubit = _buildCubit(
        availableModels: const [_localModel],
        isDownloaded: true,
      );
      addTearDown(cubit.close);

      await cubit.loadAvailableModels();
      await cubit.selectModel(_localModel);

      // Not awaited so the generation can be cancelled while "running".
      unawaited(cubit.sendMessage('Long prompt'));
      cubit.cancelGeneration();

      expect(cubit.state.isGenerating, isFalse);
      expect(cubit.state.status, ChatStatus.ready);
    });
  });
}

/// Builds a cubit wired to a real [LocalModelProvider] and [ProviderFactory]
/// backed by a fake engine and repository.
ChatCubit _buildCubit({
  required List<ChatModelDescriptor> availableModels,
  bool isDownloaded = false,
}) {
  final repository = _FakeModelRepository(
    availableModels: availableModels,
    isDownloaded: isDownloaded,
  );
  final localProvider = LocalModelProvider(
    engine: _FakeChatEngine(),
    repository: repository,
  );
  final factory = ProviderFactory(localProvider: localProvider);
  return ChatCubit(providerFactory: factory, repository: repository);
}

/// Flushes pending microtasks and immediate timers so stream listeners run.
Future<void> _pumpEvents() async {
  for (var i = 0; i < 20; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

class _FakeChatEngine implements ChatEngine {
  String? loadedPath;
  bool cancelled = false;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> loadModel(String path) async {
    loadedPath = path;
  }

  @override
  Future<void> unloadModel() async {
    loadedPath = null;
  }

  @override
  Stream<String> generate(List<LlmMessage> messages, GenParams params) async* {
    yield 'Hello';
    yield ' there';
    yield '!';
  }

  @override
  void cancel() {
    cancelled = true;
  }
}

class _FakeModelRepository implements ModelRepository {
  _FakeModelRepository({
    required this.availableModels,
    this.isDownloaded = false,
  });

  final List<ChatModelDescriptor> availableModels;
  final bool isDownloaded;

  @override
  Future<List<ChatModelDescriptor>> fetchAvailableModels() async =>
      availableModels;

  @override
  Future<String> localModelPath(LocalChatModelDescriptor model) async =>
      '/fake/${model.fileName}';

  @override
  Future<bool> isModelDownloaded(LocalChatModelDescriptor model) async =>
      isDownloaded;

  @override
  Future<void> downloadModel(
    LocalChatModelDescriptor model, {
    DownloadProgressCallback? onProgress,
  }) async {
    onProgress?.call(100, 100);
  }

  @override
  Future<void> removeModel(LocalChatModelDescriptor model) async {}
}
