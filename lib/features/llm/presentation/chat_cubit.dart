import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/chat_engine.dart';
import '../data/model_repository.dart';
import '../domain/llm_message.dart';
import '../domain/model_info.dart';

enum ChatStatus { initial, loading, ready, downloading, generating, failure }

class ChatState extends Equatable {
  const ChatState({
    this.status = ChatStatus.initial,
    this.availableModels = const [],
    this.loadedModel,
    this.selectedModel,
    this.messages = const [],
    this.errorMessage,
    this.downloadProgress = 0,
    this.isGenerating = false,
  });

  final ChatStatus status;
  final List<ModelInfo> availableModels;
  final ModelInfo? loadedModel;
  final ModelInfo? selectedModel;
  final List<LlmMessage> messages;
  final String? errorMessage;
  final double downloadProgress;
  final bool isGenerating;

  ChatState copyWith({
    ChatStatus? status,
    List<ModelInfo>? availableModels,
    ModelInfo? loadedModel,
    ModelInfo? selectedModel,
    List<LlmMessage>? messages,
    String? errorMessage,
    double? downloadProgress,
    bool? isGenerating,
  }) {
    return ChatState(
      status: status ?? this.status,
      availableModels: availableModels ?? this.availableModels,
      loadedModel: loadedModel ?? this.loadedModel,
      selectedModel: selectedModel ?? this.selectedModel,
      messages: messages ?? this.messages,
      errorMessage: errorMessage,
      downloadProgress: downloadProgress ?? this.downloadProgress,
      isGenerating: isGenerating ?? this.isGenerating,
    );
  }

  @override
  List<Object?> get props => [
        status,
        availableModels,
        loadedModel,
        selectedModel,
        messages,
        errorMessage,
        downloadProgress,
        isGenerating,
      ];
}

class ChatCubit extends Cubit<ChatState> {
  ChatCubit({required ChatEngine engine, required ModelRepository repository})
      : _engine = engine,
        _repository = repository,
        super(const ChatState());

  final ChatEngine _engine;
  final ModelRepository _repository;
  StreamSubscription<String>? _generationSubscription;

  Future<void> loadAvailableModels() async {
    emit(state.copyWith(status: ChatStatus.loading, errorMessage: null));

    try {
      final models = await _repository.fetchAvailableModels();
      emit(state.copyWith(status: ChatStatus.ready, availableModels: models));
      await _engine.initialize();
    } catch (error) {
      emit(state.copyWith(
        status: ChatStatus.failure,
        errorMessage: error.toString(),
      ));
    }
  }

  Future<void> selectModel(ModelInfo model) async {
    emit(state.copyWith(
      status: ChatStatus.downloading,
      selectedModel: model,
      errorMessage: null,
      downloadProgress: 0,
    ));

    try {
      final isDownloaded = await _repository.isModelDownloaded(model);
      final modelPath = isDownloaded
          ? await _repository.localModelPath(model)
          : await _downloadModel(model);

      await _engine.loadModel(modelPath);
      emit(state.copyWith(
        status: ChatStatus.ready,
        loadedModel: model,
        selectedModel: model,
        downloadProgress: 0,
      ));
    } catch (error) {
      emit(state.copyWith(
        status: ChatStatus.failure,
        errorMessage: error.toString(),
      ));
    }
  }

  Future<String> _downloadModel(ModelInfo model) async {
    const zero = 0;
    await _repository.downloadModel(model, onProgress: (received, total) {
      emit(state.copyWith(
        downloadProgress: total <= zero ? 0 : received / total,
      ));
    });
    return await _repository.localModelPath(model);
  }

  Future<void> sendMessage(String text) async {
    if (state.loadedModel == null || text.trim().isEmpty) {
      return;
    }

    final userMessage =
        LlmMessage(role: LlmMessageRole.user, text: text.trim());
    final assistantMessage =
        const LlmMessage(role: LlmMessageRole.assistant, text: '');
    emit(state.copyWith(
      messages: [...state.messages, userMessage, assistantMessage],
      isGenerating: true,
      status: ChatStatus.generating,
      errorMessage: null,
    ));

    await _generationSubscription?.cancel();
    _generationSubscription =
        _engine.generate(text.trim(), const GenParams()).listen(
      (chunk) {
        final currentMessages = [
          ...state.messages,
          userMessage,
          assistantMessage
        ];
        final last = currentMessages.removeLast();
        final updated = last.copyWith(text: last.text + chunk);
        emit(state.copyWith(messages: [...currentMessages, updated]));
      },
      onError: (error) {
        emit(state.copyWith(
          status: ChatStatus.failure,
          errorMessage: error.toString(),
          isGenerating: false,
        ));
      },
      onDone: () {
        emit(state.copyWith(
          status: ChatStatus.ready,
          isGenerating: false,
        ));
      },
      cancelOnError: true,
    );
  }

  void cancelGeneration() {
    _engine.cancel();
    _generationSubscription?.cancel();
    emit(state.copyWith(
      status: ChatStatus.ready,
      isGenerating: false,
    ));
  }

  @override
  Future<void> close() {
    _generationSubscription?.cancel();
    return super.close();
  }
}
