import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../logging/app_logger.dart';
import 'learning_api.dart';

/// Owns the shared Dio configuration. Repositories depend on [LearningApi],
/// which keeps the transport implementation replaceable in tests.
class ApiClient {
  ApiClient({Dio? dio}) : dio = dio ?? _createDio();

  static Dio _createDio() {
    final dio = Dio(
              BaseOptions(
                baseUrl: AppConfig.backendUrl,
                connectTimeout: AppConfig.requestTimeout,
                receiveTimeout: AppConfig.requestTimeout,
                responseType: ResponseType.json,
              ),
            );
    final logger = AppLogger.feature('network');
    dio.interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          logger.warning(
            'Request failed: ${error.requestOptions.method} '
            '${error.requestOptions.path} (${error.response?.statusCode}).',
            error,
            error.stackTrace,
          );
          handler.next(error);
        },
      ),
    );
    return dio;
  }

  final Dio dio;

  LearningApi get learningApi => LearningApi(dio);
}
