import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_app/features/flashcards/data/flashcard_generation_service.dart';
import 'package:flutter_app/features/flashcards/domain/flashcard.dart';
import 'package:flutter_app/features/llm/domain/chat_model_descriptor.dart';
import 'package:flutter_app/features/llm/domain/chat_provider.dart';
import 'package:flutter_app/features/llm/domain/llm_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LlmFlashcardGenerationService', () {
    test('generates flashcards from a streamed model response', () async {
      final provider = _FakeChatProvider(chunks: [
        '[{"caption":"hola",',
        '"translation":"hello"}]',
      ]);
      final service = LlmFlashcardGenerationService(provider: provider);

      final cards = await service.generateFlashcards('  hola means hello  ');

      expect(cards, [
        Flashcard(
          id: sha256.convert(utf8.encode('hola\nhello')).toString(),
          caption: 'hola',
          translation: 'hello',
        ),
      ]);
    });

    test(
      'sends the trimmed source with a system prompt and structured-output '
      'parameters',
      () async {
        final provider = _FakeChatProvider(chunks: ['[]']);
        final service = LlmFlashcardGenerationService(provider: provider);

        await expectLater(
          service.generateFlashcards('  hola means hello  '),
          throwsA(isA<FlashcardGenerationException>()),
        );

        final request = provider.requests.single;
        expect(request.messages, hasLength(2));
        expect(request.messages.first.role, LlmMessageRole.system);
        expect(request.messages.first.text, contains('JSON array'));
        expect(request.messages.last.role, LlmMessageRole.user);
        expect(request.messages.last.text, 'hola means hello');
        expect(request.params.temperature, 0.2);
        expect(request.params.maxTokens, 1024);
      },
    );

    test('keeps only well-formed entries from the model output', () async {
      const completion =
          '[{"caption":"hola","translation":"hello"},'
          '"not-an-object",'
          '{"caption":"gato"},'
          '{"caption":"  ","translation":"  "},'
          '{"caption":" perro ","translation":" dog "}]';
      final provider = _FakeChatProvider(chunks: [completion]);
      final service = LlmFlashcardGenerationService(provider: provider);

      final cards = await service.generateFlashcards('cats and dogs');

      expect(
        cards.map((card) => card.caption),
        ['hola', 'perro'],
      );
      expect(
        cards.map((card) => card.translation),
        ['hello', 'dog'],
      );
    });

    test('rejects blank sources before contacting the model', () async {
      final provider = _FakeChatProvider();
      final service = LlmFlashcardGenerationService(provider: provider);

      await expectLater(
        service.generateFlashcards(''),
        throwsArgumentError,
      );
      await expectLater(
        service.generateFlashcards('   \n\t '),
        throwsArgumentError,
      );
      expect(provider.requests, isEmpty);
    });

    test('propagates model failures wrapped in a generation exception',
        () async {
      final provider = _FakeChatProvider(error: StateError('engine crashed'));
      final service = LlmFlashcardGenerationService(provider: provider);

      await expectLater(
        service.generateFlashcards('hola means hello'),
        throwsA(
          isA<FlashcardGenerationException>()
              .having(
                (exception) => exception.message,
                'message',
                contains('Failed to generate flashcards'),
              )
              .having(
                (exception) => exception.cause,
                'cause',
                isA<StateError>(),
              ),
        ),
      );
    });

    test('reports an empty model response as a generation exception',
        () async {
      final provider = _FakeChatProvider(chunks: ['   \n']);
      final service = LlmFlashcardGenerationService(provider: provider);

      await expectLater(
        service.generateFlashcards('hola means hello'),
        throwsA(
          isA<FlashcardGenerationException>().having(
            (exception) => exception.message,
            'message',
            contains('empty response'),
          ),
        ),
      );
    });

    test('reports malformed JSON as a generation exception', () async {
      final provider = _FakeChatProvider(
        chunks: ['[{"caption": "hola" "translation": "hello"}]'],
      );
      final service = LlmFlashcardGenerationService(provider: provider);

      await expectLater(
        service.generateFlashcards('hola means hello'),
        throwsA(
          isA<FlashcardGenerationException>().having(
            (exception) => exception.message,
            'message',
            contains('not valid JSON'),
          ),
        ),
      );
    });

    test('reports a response without a JSON array as a generation exception',
        () async {
      final provider = _FakeChatProvider(chunks: ['Here are your cards.']);
      final service = LlmFlashcardGenerationService(provider: provider);

      await expectLater(
        service.generateFlashcards('hola means hello'),
        throwsA(
          isA<FlashcardGenerationException>().having(
            (exception) => exception.message,
            'message',
            contains('did not contain a JSON array'),
          ),
        ),
      );
    });

    test('parses arrays embedded in markdown fences', () async {
      const completion =
          '```json\n[{"caption":"hola","translation":"hello"}]\n```';
      final provider = _FakeChatProvider(chunks: [completion]);
      final service = LlmFlashcardGenerationService(provider: provider);

      final cards = await service.generateFlashcards('hola means hello');

      expect(cards.single.caption, 'hola');
      expect(cards.single.translation, 'hello');
    });

    test(
      'reports an array without usable flashcards as a generation exception',
      () async {
        const completion =
            '[{"caption":"","translation":""},{"question":"what?"}]';
        final provider = _FakeChatProvider(chunks: [completion]);
        final service = LlmFlashcardGenerationService(provider: provider);

        await expectLater(
          service.generateFlashcards('hola means hello'),
          throwsA(
            isA<FlashcardGenerationException>().having(
              (exception) => exception.message,
              'message',
              contains('no valid flashcards'),
            ),
          ),
        );
      },
    );
  });
}

class _FakeChatProvider extends ChatProvider {
  _FakeChatProvider({this.chunks = const [], this.error});

  final List<String> chunks;

  /// When set, the provider fails instead of streaming [chunks].
  final Object? error;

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
  Stream<String> generate(ChatRequest request) async* {
    requests.add(request);
    final failure = error;
    if (failure != null) throw failure;
    for (final chunk in chunks) {
      yield chunk;
    }
  }

  @override
  void cancel() {}
}
