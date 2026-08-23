import 'package:flutter_app/features/llm/domain/chat_model_descriptor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ChatModelDescriptor.fromJson', () {
    test('parses a local model without a backend field as local', () {
      final descriptor = ChatModelDescriptor.fromJson({
        'name': 'Gemma-3-1B-it',
        'url': 'https://example.com/gemma-3-1b-it-Q4_K_M.gguf',
        'sha256': 'abcd1234',
        'sizeBytes': 806058496,
        'contextLength': 128000,
      });

      expect(descriptor, isA<LocalChatModelDescriptor>());
      final local = descriptor as LocalChatModelDescriptor;
      expect(local.backend, ChatModelBackend.local);
      expect(local.name, 'Gemma-3-1B-it');
      expect(local.fileUrl, 'https://example.com/gemma-3-1b-it-Q4_K_M.gguf');
      expect(local.sha256, 'abcd1234');
      expect(local.sizeBytes, 806058496);
      expect(local.contextLength, 128000);
    });

    test('parses a remote model with a backend field', () {
      final descriptor = ChatModelDescriptor.fromJson({
        'id': 'my-ft-model-v3',
        'name': 'My fine-tuned model',
        'backend': 'remote',
        'remoteModelId': 'my-ft-model-v3',
        'contextLength': 8192,
      });

      expect(descriptor, isA<RemoteChatModelDescriptor>());
      final remote = descriptor as RemoteChatModelDescriptor;
      expect(remote.backend, ChatModelBackend.remote);
      expect(remote.remoteModelId, 'my-ft-model-v3');
      expect(remote.baseUrl, isNull);
      expect(remote.apiKeyEnv, isNull);
    });

    test('falls back to architecture when id is absent', () {
      final descriptor = ChatModelDescriptor.fromJson({
        'name': 'Gemma-3-1B-it',
        'architecture': 'gemma-3-1b-it',
        'url': 'https://example.com/model.gguf',
        'sha256': '',
        'sizeBytes': 1,
        'contextLength': 2048,
      });

      expect(descriptor.id, 'gemma-3-1b-it');
    });
  });

  group('LocalChatModelDescriptor.fileName', () {
    test('derives the file name from the last URL segment', () {
      const local = LocalChatModelDescriptor(
        id: 'gemma-3-1b-it',
        name: 'Gemma-3-1B-it',
        contextLength: 128000,
        fileUrl: 'https://example.com/models/gemma-3-1b-it-Q4_K_M.gguf',
        sha256: '',
        sizeBytes: 1,
      );

      expect(local.fileName, 'gemma-3-1b-it-Q4_K_M.gguf');
    });
  });

  group('ChatModelDescriptor.toJson', () {
    test('round-trips a local model', () {
      const original = LocalChatModelDescriptor(
        id: 'gemma-3-1b-it',
        name: 'Gemma-3-1B-it',
        contextLength: 128000,
        fileUrl: 'https://example.com/model.gguf',
        sha256: 'deadbeef',
        sizeBytes: 42,
      );

      final roundTripped =
          ChatModelDescriptor.fromJson(original.toJson()) as LocalChatModelDescriptor;

      expect(roundTripped, original);
    });

    test('round-trips a remote model', () {
      const original = RemoteChatModelDescriptor(
        id: 'my-ft-model-v3',
        name: 'My fine-tuned model',
        contextLength: 8192,
        remoteModelId: 'my-ft-model-v3',
        baseUrl: 'https://api.example.com',
        apiKeyEnv: 'LLM_API_KEY',
      );

      final roundTripped = ChatModelDescriptor.fromJson(original.toJson())
          as RemoteChatModelDescriptor;

      expect(roundTripped, original);
    });
  });
}