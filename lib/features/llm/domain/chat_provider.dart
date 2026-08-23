import 'chat_model_descriptor.dart';
import 'llm_message.dart';

/// Generation parameters, kept provider-agnostic so the same request works
/// for the local native engine and remote APIs.
class ChatParams {
  const ChatParams({
    this.temperature = 0.7,
    this.topP = 0.9,
    this.maxTokens = 256,
    this.contextSize = 2048,
  });

  /// Sampling temperature.
  final double temperature;

  /// Nucleus-sampling probability mass.
  final double topP;

  /// Maximum number of tokens to generate.
  final int maxTokens;

  /// Maximum context length used for the conversation.
  final int contextSize;
}

/// A complete generation request: the conversation plus parameters.
class ChatRequest {
  const ChatRequest({required this.messages, required this.params});

  /// The conversation history in order. [LlmMessageRole.system] entries are
  /// accepted by providers that support them.
  final List<LlmMessage> messages;

  /// Generation parameters.
  final ChatParams params;
}

/// Backend-agnostic chat backend.
///
/// One implementation exists per [ChatModelBackend] (local native engine,
/// remote OpenAI-compatible API). The presentation layer only depends on this
/// interface, so switching models never touches the UI.
abstract class ChatProvider {
  /// Initializes any native or transport resources needed by the backend.
  Future<void> initialize();

  /// Loads (and, for local models, prepares the file for) [descriptor].
  ///
  /// [onProgress] reports download/load progress in `0..1` and is only used by
  /// backends that perform a long-running preparation (e.g. downloading a
  /// local model).
  Future<void> loadModel(
    ChatModelDescriptor descriptor, {
    void Function(double progress)? onProgress,
  });

  /// Releases resources associated with the currently loaded model.
  Future<void> unloadModel();

  /// Generates assistant text as a stream of token chunks for [request].
  Stream<String> generate(ChatRequest request);

  /// Cancels an ongoing generation stream.
  void cancel();
}