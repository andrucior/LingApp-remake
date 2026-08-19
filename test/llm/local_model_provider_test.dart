import 'package:flutter_app/features/llm/data/chat_engine.dart';
import 'package:flutter_app/features/llm/data/local_model_provider.dart';
import 'package:flutter_app/features/llm/data/model_repository.dart';
import 'package:flutter_app/features/llm/domain/chat_model_descriptor.dart';
import 'package:flutter_app/features/llm/domain/chat_provider.dart';
import 'package:flutter_app/features/llm/domain/llm_message.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockChatEngine extends Mock implements ChatEngine {}

class MockModelRepository extends Mock implements ModelRepository {}

void main() {
  late MockChatEngine mockEngine;
  late MockModelRepository mockRepository;
  late LocalModelProvider provider;

  const localModel = LocalChatModelDescriptor(
    id: 'gemma-1b',
    name: 'Gemma 1B',
    contextLength: 2048,
    fileUrl: 'https://example.com/gemma.gguf',
    sha256: 'hash',
    sizeBytes: 1024,
  );

  setUpAll(() {
    registerFallbackValue(const GenParams());
    registerFallbackValue(localModel);
  });

  setUp(() {
    mockEngine = MockChatEngine();
    mockRepository = MockModelRepository();
    provider = LocalModelProvider(
      engine: mockEngine,
      repository: mockRepository,
    );
  });

  group('LocalModelProvider', () {
    test('loadModel downloads model if not present', () async {
      when(() => mockRepository.isModelDownloaded(localModel))
          .thenAnswer((_) async => false);
      when(
        () => mockRepository.downloadModel(
          localModel,
          onProgress: any(named: 'onProgress'),
        ),
      ).thenAnswer((_) async {});
      when(() => mockRepository.localModelPath(localModel))
          .thenAnswer((_) async => '/path/to/model.gguf');
      when(() => mockEngine.loadModel(any())).thenAnswer((_) async {});

      await provider.loadModel(localModel);

      verify(
        () => mockRepository.downloadModel(
          localModel,
          onProgress: any(named: 'onProgress'),
        ),
      ).called(1);
      verify(() => mockEngine.loadModel('/path/to/model.gguf')).called(1);
    });

    test('loadModel skips download if already present', () async {
      when(() => mockRepository.isModelDownloaded(localModel))
          .thenAnswer((_) async => true);
      when(() => mockRepository.localModelPath(localModel))
          .thenAnswer((_) async => '/path/to/model.gguf');
      when(() => mockEngine.loadModel(any())).thenAnswer((_) async {});

      await provider.loadModel(localModel);

      verifyNever(
        () => mockRepository.downloadModel(
          any(),
          onProgress: any(named: 'onProgress'),
        ),
      );
      verify(() => mockEngine.loadModel('/path/to/model.gguf')).called(1);
    });

    test('generate joins messages into a prompt', () async {
      final messages = [
        const LlmMessage(role: LlmMessageRole.user, text: 'Hello'),
        const LlmMessage(role: LlmMessageRole.assistant, text: 'Hi'),
        const LlmMessage(role: LlmMessageRole.user, text: 'How are you?'),
      ];
      final request = ChatRequest(
        messages: messages,
        params: const ChatParams(),
      );

      when(() => mockEngine.generate(any<String>(), any<GenParams>()))
          .thenAnswer((_) => Stream.fromIterable(['Fine', ' thank', ' you']));

      final result = await provider.generate(request).toList();

      expect(result.join(), 'Fine thank you');
      final expectedPrompt = 'Hello\nHi\nHow are you?';
      verify(() => mockEngine.generate(expectedPrompt, any<GenParams>()))
          .called(1);
    });
  });
}
