// Console output is the benchmark's reporting mechanism, and logging
// frameworks add overhead that would skew TPS measurements.
// ignore_for_file: avoid_print
@Tags(['benchmark'])
library;

import 'package:flutter_app/features/llm/data/chat_engine.dart';
import 'package:flutter_app/features/llm/data/native_chat_engine.dart';
import 'package:flutter_app/features/llm/domain/llm_message.dart';
import 'package:flutter_app/src/rust/frb_generated.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // This is a performance benchmark intended to be run on-device.
  // It measures the speed of the native LLM engine.
  group('LLM Performance Benchmarks', () {
    test('Generation Speed Benchmark (TPS/TTFT)', () async {
      // In a standard flutter test environment, native libraries might not be available
      // unless running with 'flutter run test/llm/performance_bench_test.dart' on a device.

      print('--- Starting LLM Performance Benchmark ---');

      final totalStopwatch = Stopwatch()..start();

      try {
        await RustLib.init();
        print(
          'Native library initialized in ${totalStopwatch.elapsedMilliseconds}ms',
        );

        final engine = NativeChatEngine();
        await engine.initialize();

        // This test assumes a model is already loaded or uses the mock if not swapped yet.
        // To measure real TPS, a GGUF must be loaded via engine.loadModel(path).

        final messages = [
          const LlmMessage(
            role: LlmMessageRole.user,
            text: 'Explain quantum computing in simple terms.',
          ),
        ];
        final params = const GenParams(maxTokens: 50);

        int tokenCount = 0;
        int? ttft;
        final genStopwatch = Stopwatch()..start();

        final stream = engine.generate(messages, params);

        await for (final chunk in stream) {
          if (tokenCount == 0) {
            ttft = genStopwatch.elapsedMilliseconds;
            print('Time To First Token (TTFT): ${ttft}ms');
          }
          // We don't print every chunk to avoid logging overhead affecting TPS
          tokenCount++;
          if (chunk.isEmpty) continue;
        }

        final totalGenTime = genStopwatch.elapsedMilliseconds;
        final tps = (tokenCount / (totalGenTime / 1000)).toStringAsFixed(2);

        print('Total Tokens: $tokenCount');
        print('Total Generation Time: ${totalGenTime}ms');
        print('Average Tokens Per Second (TPS): $tps');
      } catch (e) {
        print('Benchmark failed: $e');
        print(
          'Note: Ensure native libraries are built and running on a supported platform.',
        );
      }

      print('--- Benchmark Finished ---');
    });
  });
}
