import 'package:flutter_app/features/flashcards/data/flashcard_generation_service.dart';
import 'package:flutter_app/features/llm/domain/chat_model_descriptor.dart';
import 'package:flutter_app/features/llm/domain/chat_provider.dart';
import 'package:flutter_app/features/llm/domain/llm_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LlmFlashcardGenerationService', () {
    test('parses streamed JSON into flashcards', () async {
      final provider = _FakeChatProvider(
        chunks: ['[{"cap', 'tion":"hola","transl', 'ation":"hello"}]'],
      );
      final service = LlmFlashcardGenerationService(provider: provider);

      final cards = await service.generateFlashcards('Some transcript.');

      expect(cards, hasLength(1));
      expect(cards.first.caption, 'hola');
      expect(cards.first.translation, 'hello');
      expect(cards.first.id, isNotEmpty);
    });

    test('sends the source with a system prompt to the provider', () async {
      final provider = _FakeChatProvider(
        chunks: ['[{"caption":"a","translation":"b"}]'],
      );
      final service = LlmFlashcardGenerationService(provider: provider);

      await service.generateFlashcards('Material');

      expect(provider.requests, hasLength(1));
      final messages = provider.requests.single.messages;
      expect(messages.first.role, LlmMessageRole.system);
      expect(messages.last.role, LlmMessageRole.user);
      expect(messages.last.text, 'Material');
    });

    test('extracts the array from a markdown-fenced response', () async {
      final provider = _FakeChatProvider(chunks: [
        '```json\n'
            '[{"caption":"perro","translation":"dog"},'
            '{"caption":"gato","translation":"cat"}]\n'
            '```',
      ]);
      final service = LlmFlashcardGenerationService(provider: provider);

      final cards = await service.generateFlashcards('Vocab list');

      expect(cards.map((card) => card.caption), ['perro', 'gato']);
    });

    test('skips malformed entries but keeps valid ones', () async {
      final provider = _FakeChatProvider(chunks: [
        '['
            '{"caption":"sol","translation":"sun"},'
            '{"caption":"","translation":"empty caption"},'
            '"not-an-object",'
            '{"caption":"luna"}'
            ']',
      ]);
      final service = LlmFlashcardGenerationService(provider: provider);

      final cards = await service.generateFlashcards('Material');

      expect(cards, hasLength(1));
      expect(cards.first.caption, 'sol');
    });

    test('throws ArgumentError on blank source', () async {
      final provider = _FakeChatProvider(chunks: const []);
      final service = LlmFlashcardGenerationService(provider: provider);

      expect(
        () => service.generateFlashcards('   \n\t'),
        throwsArgumentError,
      );
      expect(provider.requests, isEmpty);
    });

    test('wraps provider failures in FlashcardGenerationException', () async {
      final provider = _FailingChatProvider();
      final service = LlmFlashcardGenerationService(provider: provider);

      await expectLater(
        service.generateFlashcards('Material'),
        throwsA(
          isA<FlashcardGenerationException>().having(
            (exception) => exception.cause,
            'cause',
            isA<StateError>(),
          ),
        ),
      );
    });

    test('throws when the response holds no valid flashcards', () async {
      final provider = _FakeChatProvider(chunks: ['I cannot do that.']);
      final service = LlmFlashcardGenerationService(provider: provider);

      await expectLater(
        service.generateFlashcards('Material'),
        throwsA(isA<FlashcardGenerationException>()),
      );
    });
  });
}

class _FakeChatProvider implements ChatProvider {
  _FakeChatProvider({required this.chunks});

  final List<String> chunks;
  final List<ChatRequest> requests = [];

  @override
  Future<void> initialize() async {}

  @override
  Future<void> loadModel(
    ChatModelDescriptor descriptor, {
    void Function(double progress)? onProgress,
  }) async {}

  @override
  Future<void> unloadModel() async {}

  @override
  Stream<String> generate(ChatRequest request) {
    requests.add(request);
    return Stream.fromIterable(chunks);
  }

  @override
  void cancel() {}
}

class _FailingChatProvider implements ChatProvider {
  @override
  Future<void> initialize() async {}

  @override
  Future<void> loadModel(
    ChatModelDescriptor descriptor, {
    void Function(double progress)? onProgress,
  }) async {}

  @override
  Future<void> unloadModel() async {}

  @override
  Stream<String> generate(ChatRequest request) =>
      Stream<String>.error(StateError('model not loaded'));

  @override
  void cancel() {}
}
