import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

import '../domain/model_info.dart';

/// Reports download progress in bytes received and total bytes.
typedef DownloadProgressCallback = void Function(int received, int total);

/// Manages model metadata, downloads, and local storage.
class ModelRepository {
  ModelRepository(this._dio);

  final Dio _dio;

  /// Reads the model manifest from the local application assets.
  Future<List<ModelInfo>> fetchAvailableModels() async {
    final jsonString =
        await rootBundle.loadString('assets/llm/model_manifest.json');
    final raw = jsonDecode(jsonString) as List<dynamic>;
    return raw
        .cast<Map<String, dynamic>>()
        .map(ModelInfo.fromJson)
        .toList(growable: false);
  }

  Future<Directory> _modelsDirectory() async {
    final baseDir = await getApplicationSupportDirectory();
    final directory = Directory(path.join(baseDir.path, 'llm_models'));

    if (!directory.existsSync()) {
      await directory.create(recursive: true);
    }

    return directory;
  }

  /// The local path for a downloaded model file.
  Future<String> localModelPath(ModelInfo model) async {
    final directory = await _modelsDirectory();
    return path.join(directory.path, model.fileName);
  }

  /// Returns true when a model file already exists locally.
  Future<bool> isModelDownloaded(ModelInfo model) async {
    final file = File(await localModelPath(model));
    return file.existsSync();
  }

  /// Downloads a model from its URL and verifies the SHA-256 checksum.
  Future<void> downloadModel(
    ModelInfo model, {
    DownloadProgressCallback? onProgress,
  }) async {
    final destinationPath = await localModelPath(model);
    final temporaryPath = '$destinationPath.download';
    final temporaryFile = File(temporaryPath);
    await temporaryFile.parent.create(recursive: true);

    try {
      await _dio.download(
        model.url,
        temporaryPath,
        onReceiveProgress: (received, total) {
          if (onProgress != null) {
            onProgress(received, total < 0 ? 0 : total);
          }
        },
        options:
            Options(responseType: ResponseType.bytes, followRedirects: true),
      );

      final bytes = await temporaryFile.readAsBytes();
      final actualChecksum = sha256.convert(bytes).toString();
      if (model.sha256.isNotEmpty && actualChecksum != model.sha256) {
        throw Exception(
          'Model checksum mismatch for ${model.name}. expected=${model.sha256} actual=$actualChecksum',
        );
      }

      await temporaryFile.rename(destinationPath);
    } catch (error) {
      if (temporaryFile.existsSync()) {
        await temporaryFile.delete();
      }
      rethrow;
    }
  }

  /// Deletes the local model file for the provided model.
  Future<void> removeModel(ModelInfo model) async {
    final localPath = await localModelPath(model);
    final file = File(localPath);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
