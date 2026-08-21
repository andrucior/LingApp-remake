import 'package:dio/dio.dart';
import 'package:flutter_app/core/config/app_config.dart';
import 'package:flutter_app/core/network/api_client.dart';
import 'package:flutter_app/core/network/learning_api.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('builds a Dio bound to the configured backend with timeouts', () {
    final client = ApiClient();
    addTearDown(client.dio.close);

    expect(client.dio.options.baseUrl, AppConfig.backendUrl);
    expect(client.dio.options.connectTimeout, AppConfig.requestTimeout);
    expect(client.dio.options.receiveTimeout, AppConfig.requestTimeout);
    expect(client.dio.options.responseType, ResponseType.json);
  });

  test('exposes a learning API bound to its Dio instance', () {
    final client = ApiClient();
    addTearDown(client.dio.close);

    expect(client.learningApi, isA<LearningApi>());
  });
}
