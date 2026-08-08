import 'package:equatable/equatable.dart';

/// Describes a local GGUF model and its metadata.
class ModelInfo extends Equatable {
  /// Creates information for a model entry.
  const ModelInfo({
    required this.name,
    required this.url,
    required this.sizeBytes,
    required this.sha256,
    required this.architecture,
    required this.contextLength,
  });

  /// The human-readable model name.
  final String name;

  /// A URL that can be used to download the model.
  final String url;

  /// Expected model file size in bytes.
  final int sizeBytes;

  /// Expected SHA-256 checksum for file validation.
  final String sha256;

  /// A short architecture identifier.
  final String architecture;

  /// The maximum context length supported by the model.
  final int contextLength;

  /// The preferred file name for this model.
  String get fileName {
    final uri = Uri.parse(url);
    final segment = uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '';
    if (segment.isNotEmpty) {
      return segment;
    }

    return name
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '')
        .trim();
  }

  factory ModelInfo.fromJson(Map<String, dynamic> json) {
    return ModelInfo(
      name: json['name'] as String,
      url: json['url'] as String,
      sizeBytes: json['sizeBytes'] as int,
      sha256: json['sha256'] as String,
      architecture: json['architecture'] as String,
      contextLength: json['contextLength'] as int,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'url': url,
        'sizeBytes': sizeBytes,
        'sha256': sha256,
        'architecture': architecture,
        'contextLength': contextLength,
      };

  @override
  List<Object?> get props => [
        name,
        url,
        sizeBytes,
        sha256,
        architecture,
        contextLength,
      ];
}
