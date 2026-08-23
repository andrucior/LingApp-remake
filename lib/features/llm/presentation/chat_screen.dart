import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/di/injection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/widgets/glass_app_bar.dart';
import '../../../core/widgets/glass_card.dart';
import '../../../core/widgets/glass_scaffold.dart';
import '../../../l10n/app_localizations.dart';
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
    final l10n = AppLocalizations.of(context)!;

    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        return GlassScaffold(
          appBar: GlassAppBar(
            title: Text(l10n.llmChatTitle),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: AppDimens.sm),
                child: IconButton.filledTonal(
                  onPressed: () => context.push('/lessons'),
                  tooltip: l10n.chatGenerateLessonTooltip,
                  icon: const Icon(Icons.auto_stories_rounded),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.6),
                    foregroundColor: AppColors.primaryDark,
                  ),
                ),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(AppDimens.md),
            child: Column(
              children: [
                _buildModelStatus(context, state, l10n),
                const SizedBox(height: AppDimens.md),
                Expanded(child: _buildMessageList(state)),
                const SizedBox(height: AppDimens.sm),
                _buildInputRow(context, state, l10n),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildModelStatus(
    BuildContext context,
    ChatState state,
    AppLocalizations l10n,
  ) {
    final selectedModel = state.selectedModel;
    final loadedLabel = state.loadedModel?.name ?? l10n.llmNoModelLoaded;

    return GlassCard(
      padding: const EdgeInsets.all(AppDimens.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.llmModelSectionTitle,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
          ),
          const SizedBox(height: AppDimens.sm),
          Text(l10n.llmLoadedModelLabel(loadedLabel)),
          const SizedBox(height: AppDimens.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  selectedModel != null
                      ? l10n.llmSelectedModelLabel(selectedModel.name)
                      : l10n.llmChooseModelPrompt,
                ),
              ),
              ElevatedButton(
                onPressed: state.status == ChatStatus.loading
                    ? null
                    : () => _showModelSelection(context, l10n),
                child: Text(l10n.llmChooseModelButton),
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
      return Center(
        child: Text(AppLocalizations.of(context)!.llmEmptyConversationHint),
      );
    }

    return ListView.builder(
      itemCount: state.messages.length,
      itemBuilder: (context, index) {
        final message = state.messages[index];
        final isUser = message.role == LlmMessageRole.user;
        final isPendingAssistantReply =
            !isUser &&
            message.text.isEmpty &&
            state.isGenerating &&
            index == state.messages.length - 1;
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
            child: isPendingAssistantReply
                ? const _TypingIndicator()
                : Text(
                    message.text,
                    style: TextStyle(
                      color: isUser
                          ? AppColors.textPrimary
                          : AppColors.textSecondary,
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildInputRow(
    BuildContext context,
    ChatState state,
    AppLocalizations l10n,
  ) {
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
                  ? l10n.llmLoadModelHint
                  : l10n.llmMessageHint,
              border: const OutlineInputBorder(),
            ),
            onSubmitted: (_) => _sendMessage(context),
          ),
        ),
        const SizedBox(width: AppDimens.sm),
        state.isGenerating
            ? IconButton.filled(
                onPressed: context.read<ChatCubit>().cancelGeneration,
                tooltip: l10n.cancel,
                icon: const Icon(Icons.stop_rounded),
              )
            : ElevatedButton(
                onPressed: isReady ? () => _sendMessage(context) : null,
                child: Text(l10n.llmSendButton),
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

  Future<void> _showModelSelection(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      builder: (BuildContext sheetContext) {
        return BlocProvider<ChatCubit>.value(
          value: locator.get<ChatCubit>(),
          child: BlocBuilder<ChatCubit, ChatState>(
            builder: (context, state) {
              if (state.availableModels.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppDimens.md),
                  child: Center(child: Text(l10n.llmNoModelsAvailable)),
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
                      '${model.id} • '
                      '${l10n.llmContextTokensLabel(model.contextLength)}',
                    ),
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

/// Pulsing dots shown while an assistant bubble awaits its first token.
class _TypingIndicator extends StatefulWidget {
  const _TypingIndicator();

  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 8,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (index) => _buildDot(index)),
          );
        },
      ),
    );
  }

  Widget _buildDot(int index) {
    final t = (_controller.value - index * 0.2) % 1.0;
    final opacity = 0.3 + 0.7 * (t < 0.5 ? t * 2 : (1 - t) * 2);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Opacity(
        opacity: opacity.clamp(0.3, 1.0),
        child: Container(
          width: 8,
          height: 8,
          decoration: const BoxDecoration(
            color: AppColors.textSecondary,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
