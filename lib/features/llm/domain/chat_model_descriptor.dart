import 'package:equatable/equatable.dart';

/// The runtime backend that runs a chat model.
///
/// Local models run on-device through the native engine; remote models are
/// served over an OpenAI-compatible API.
enum ChatModelBackend { local, remote }

/// A model available to the chat engine.
///
/// This is a [sealed] base: the concrete type ([LocalChatModelDescriptor] or
/// [RemoteChatModelDescriptor]) is chosen at parse time from the manifest's
/// `backend` field. Because the two kinds expose different fields, exhaust
/// switches verify every possible model at compile time and no field is ever
/// conditionally null — local-only and remote-only data live on the subtype
/// that owns them.
sealed class ChatModelDescriptor extends Equatable {
  const ChatModelDescriptor({
    required this.id,
    required this.name,
    required this.contextLength,
    this.chatTemplate,
  });

  /// A stable identifier for the model (e.g. `gemma-3-1b-it`).
  final String id;

  /// The human-readable model name.
  final String name;

  /// The maximum context length supported by the model.
  final int contextLength;

  /// Optional chat template identifier the provider should apply.
  final String? chatTemplate;

  /// The backend that runs this model.
  ChatModelBackend get backend;

  /// Parses a descriptor from a manifest JSON object.
  ///
  /// The `backend` field selects the concrete subtype. A missing or empty
  /// value defaults to local so existing local-only manifests keep parsing.
  factory ChatModelDescriptor.fromJson(Map<String, dynamic> json) {
    return switch (json['backend'] as String?) {
      'remote' => RemoteChatModelDescriptor.fromJson(json),
      _ => LocalChatModelDescriptor.fromJson(json),
    };
  }
}

/// A model that is downloaded as a GGUF file and run on-device.
class LocalChatModelDescriptor extends ChatModelDescriptor {
  /// Creates a local model descriptor.
  const LocalChatModelDescriptor({
    required super.id,
    required super.name,
    required super.contextLength,
    super.chatTemplate,
    required this.fileUrl,
    required this.sha256,
    required this.sizeBytes,
  });

  /// The URL that can be used to download the model.
  final String fileUrl;

  /// Expected SHA-256 checksum for file validation.
  final String sha256;

  /// Expected model file size in bytes.
  final int sizeBytes;

  @override
  ChatModelBackend get backend => ChatModelBackend.local;

  /// The preferred local file name for this model, derived from [fileUrl].
  String get fileName {
    final uri = Uri.parse(fileUrl);
    final segment = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
    if (segment.isNotEmpty) {
      return segment;
    }

    return id
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '')
        .trim();
  }

  /// Parses a local descriptor from a manifest JSON object.
  factory LocalChatModelDescriptor.fromJson(Map<String, dynamic> json) {
    return LocalChatModelDescriptor(
      id: json['id'] as String? ?? json['architecture'] as String? ?? '',
      name: json['name'] as String,
      contextLength: json['contextLength'] as int,
      chatTemplate: json['chatTemplate'] as String?,
      fileUrl: json['url'] as String,
      sha256: json['sha256'] as String? ?? '',
      sizeBytes: json['sizeBytes'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'backend': backend.name,
        'contextLength': contextLength,
        'chatTemplate': chatTemplate,
        'url': fileUrl,
        'sha256': sha256,
        'sizeBytes': sizeBytes,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        contextLength,
        chatTemplate,
        fileUrl,
        sha256,
        sizeBytes,
      ];
}

/// A model served by a remote, OpenAI-compatible API.
class RemoteChatModelDescriptor extends ChatModelDescriptor {
  /// Creates a remote model descriptor.
  const RemoteChatModelDescriptor({
    required super.id,
    required super.name,
    required super.contextLength,
    super.chatTemplate,
    required this.remoteModelId,
    this.baseUrl,
    this.apiKeyEnv,
  });

  /// The model id requested from the [baseUrl] endpoint.
  final String remoteModelId;

  /// An optional override for the API base url.
  final String? baseUrl;

  /// The environment variable name that holds the API key. The key value
  /// itself is never stored or serialized.
  final String? apiKeyEnv;

  @override
  ChatModelBackend get backend => ChatModelBackend.remote;

  /// Parses a remote descriptor from a manifest JSON object.
  factory RemoteChatModelDescriptor.fromJson(Map<String, dynamic> json) {
    return RemoteChatModelDescriptor(
      id: json['id'] as String? ?? json['architecture'] as String? ?? '',
      name: json['name'] as String,
      contextLength: json['contextLength'] as int,
      chatTemplate: json['chatTemplate'] as String?,
      remoteModelId: json['remoteModelId'] as String? ?? json['name'] as String,
      baseUrl: json['baseUrl'] as String?,
      apiKeyEnv: json['apiKeyEnv'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'backend': backend.name,
        'contextLength': contextLength,
        'chatTemplate': chatTemplate,
        'remoteModelId': remoteModelId,
        'baseUrl': baseUrl,
        'apiKeyEnv': apiKeyEnv,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        contextLength,
        chatTemplate,
        remoteModelId,
        baseUrl,
        apiKeyEnv,
      ];
}