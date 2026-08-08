import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/injection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/glass_app_bar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_scaffold.dart';
import '../domain/llm_message.dart';
import 'chat_cubit.dart';

/// A screen that hosts the local LLM chat experience.
class ChatScreen extends StatelessWidget {
  const ChatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: locator.get<ChatCubit>()..loadAvailableModels(),
      child: const _ChatView(),
    );
  }
}

class _ChatView extends StatefulWidget {
  const _ChatView();

  @override
  State<_ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends State<_ChatView> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        return GlassScaffold(
          appBar: const GlassAppBar(
            title: Text('LLM Chat'),
          ),
          body: Padding(
            padding: const EdgeInsets.all(AppDimens.md),
            child: Column(
              children: [
                _buildModelStatus(context, state),
                const SizedBox(height: AppDimens.md),
                Expanded(child: _buildMessageList(state)),
                const SizedBox(height: AppDimens.sm),
                _buildInputRow(context, state),
                if (state.isGenerating)
                  Padding(
                    padding: const EdgeInsets.only(top: AppDimens.sm),
                    child: Row(
                      children: [
                        const Expanded(child: LinearProgressIndicator()),
                        const SizedBox(width: AppDimens.sm),
                        ElevatedButton(
                          onPressed: context.read<ChatCubit>().cancelGeneration,
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModelStatus(BuildContext context, ChatState state) {
    final selectedModel = state.selectedModel;
    final loadedLabel = state.loadedModel?.name ?? 'Brak';

    return GlassCard(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Model',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: AppDimens.sm),
          Text('Załadowany model: $loadedLabel'),
          const SizedBox(height: AppDimens.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  selectedModel != null
                      ? 'Wybrano: ${selectedModel.name}'
                      : 'Wybierz model do użycia',
                ),
              ),
              ElevatedButton(
                onPressed: state.status == ChatStatus.loading
                    ? null
                    : () => _showModelSelection(context),
                child: const Text('Wybierz model'),
              ),
            ],
          ),
          if (state.status == ChatStatus.downloading)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.sm),
              child: LinearProgressIndicator(value: state.downloadProgress),
            ),
          if (state.errorMessage != null)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.sm),
              child: Text(
                state.errorMessage!,
                style: const TextStyle(color: Colors.red),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMessageList(ChatState state) {
    if (state.messages.isEmpty) {
      return const Center(
        child: Text('Wprowadź tekst, aby rozpocząć rozmowę.'),
      );
    }

    return ListView.builder(
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];
        final isUser = message.role == LlmMessageRole.user;
        return Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: AppDimens.xs),
            padding: const EdgeInsets.all(AppDimens.md),
            decoration: BoxDecoration(
              color: isUser
                  ? AppColors.primary.withValues(alpha: 0.15)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              message.text,
              style: TextStyle(
                color: isUser ? AppColors.textPrimary : AppColors.textSecondary,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildInputRow(BuildContext context, ChatState state) {
    final isReady = state.loadedModel != null && !state.isGenerating;
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _messageController,
            enabled: isReady,
            minLines: 1,
            maxLines: 5,
            decoration: InputDecoration(
              hintText: state.loadedModel == null
                  ? 'Załaduj model, aby pisać...'
                  : 'Wpisz wiadomość...',
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _sendMessage(context),
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        ElevatedButton(
          onPressed: isReady ? () => _sendMessage(context) : null,
          child: const Text('Wyślij'),
        ),
      ],
    );
  }

  Future<void> _sendMessage(BuildContext context) async {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }

    await context.read<ChatCubit>().sendMessage(text);
    _messageController.clear();
  }

  Future<void> _showModelSelection(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return BlocProvider<ChatCubit>.value(
          value: locator.get<ChatCubit>(),
          child: BlocBuilder<ChatCubit, ChatState>(
            builder: (context, state) {
              if (state.availableModels.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(AppDimens.md),
                  child: Center(child: Text('Brak dostępnych modeli.')),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.all(AppDimens.md),
                itemCount: state.availableModels.length,
                separatorBuilder: (_, __) =>
                    const Divider(height: AppDimens.md),
                itemBuilder: (context, index) {
                  final model = state.availableModels[index];
                  final isSelected = state.selectedModel == model;
                  return ListTile(
                    title: Text(model.name),
                    subtitle: Text(
                        '${model.architecture} • ${model.contextLength} tokenów'),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle, color: Colors.green)
                        : null,
                    onTap: () {
                      Navigator.of(context).pop();
                      context.read<ChatCubit>().selectModel(model);
                    },
                  );
                },
              );
            },
          ),
        );
      },
    );
  }
}
