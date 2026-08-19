import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../data/model_repository.dart';
import '../data/provider_factory.dart';
import '../domain/chat_model_descriptor.dart';
import '../domain/chat_provider.dart';
import '../domain/llm_message.dart';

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
  final List<ChatModelDescriptor> availableModels;
  final ChatModelDescriptor? loadedModel;
  final ChatModelDescriptor? selectedModel;
  final List<LlmMessage> messages;
  final String? errorMessage;
  final double downloadProgress;
  final bool isGenerating;

  ChatState copyWith({
    ChatStatus? status,
    List<ChatModelDescriptor>? availableModels,
    ChatModelDescriptor? loadedModel,
    ChatModelDescriptor? selectedModel,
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
  ChatCubit({required this._providerFactory, required this._repository})
    : super(const ChatState());

  final ProviderFactory _providerFactory;
  final ModelRepository _repository;
  ChatProvider? _activeProvider;
  StreamSubscription<String>? _generationSubscription;

  Future<void> loadAvailableModels() async {
    emit(state.copyWith(status: ChatStatus.loading, errorMessage: null));

    try {
      final models = await _repository.fetchAvailableModels();
      emit(state.copyWith(status: ChatStatus.ready, availableModels: models));
      await _activeProvider?.initialize();
    } catch (error) {
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> selectModel(ChatModelDescriptor model) async {
    emit(
      state.copyWith(
        status: ChatStatus.downloading,
        selectedModel: model,
        errorMessage: null,
        downloadProgress: 0,
      ),
    );

    try {
      final provider = _providerFactory.forModel(model);
      _activeProvider = provider;
      await provider.initialize();
      await provider.loadModel(
        model,
        onProgress: (progress) {
          emit(state.copyWith(downloadProgress: progress));
        },
      );
      emit(
        state.copyWith(
          status: ChatStatus.ready,
          loadedModel: model,
          selectedModel: model,
          downloadProgress: 0,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          status: ChatStatus.failure,
          errorMessage: error.toString(),
        ),
      );
    }
  }

  Future<void> sendMessage(String text) async {
    final provider = _activeProvider;
    if (state.loadedModel == null || provider == null || text.trim().isEmpty) {
      return;
    }

    final userMessage = LlmMessage(
      role: LlmMessageRole.user,
      text: text.trim(),
    );
    final assistantMessage = const LlmMessage(
      role: LlmMessageRole.assistant,
      text: '',
    );
    emit(
      state.copyWith(
        messages: [...state.messages, userMessage, assistantMessage],
        isGenerating: true,
        status: ChatStatus.generating,
        errorMessage: null,
      ),
    );

    await _generationSubscription?.cancel();
    _generationSubscription = provider
        .generate(
          ChatRequest(
            messages: [...state.messages, userMessage, assistantMessage],
            params: const ChatParams(),
          ),
        )
        .listen(
          (chunk) {
            final currentMessages = [...state.messages];
            final last = currentMessages.removeLast();
            currentMessages.add(last.copyWith(text: last.text + chunk));
            emit(state.copyWith(messages: currentMessages));
          },
          onError: (error) {
            emit(
              state.copyWith(
                status: ChatStatus.failure,
                errorMessage: error.toString(),
                isGenerating: false,
              ),
            );
          },
          onDone: () {
            emit(state.copyWith(status: ChatStatus.ready, isGenerating: false));
          },
          cancelOnError: true,
        );
  }

  void cancelGeneration() {
    _activeProvider?.cancel();
    _generationSubscription?.cancel();
    emit(state.copyWith(status: ChatStatus.ready, isGenerating: false));
  }

  @override
  Future<void> close() {
    _generationSubscription?.cancel();
    return super.close();
  }
}
