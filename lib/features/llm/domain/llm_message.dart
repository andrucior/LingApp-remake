import 'package:equatable/equatable.dart';

/// Represents a single message in the local LLM conversation.
class LlmMessage extends Equatable {
  /// Creates a message from the [role] and [text].
  const LlmMessage({required this.role, required this.text});

  /// The actor responsible for the message.
  final LlmMessageRole role;

  /// The text content of the message.
  final String text;

  /// Returns a copy of the message with optional updated fields.
  LlmMessage copyWith({LlmMessageRole? role, String? text}) {
    return LlmMessage(
      role: role ?? this.role,
      text: text ?? this.text,
    );
  }

  @override
  List<Object?> get props => [role, text];
}

/// The role of a conversation participant.
enum LlmMessageRole { user, assistant, system }
