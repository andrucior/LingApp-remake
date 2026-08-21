import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Routes every outgoing request to a canned [ResponseBody] so the
/// retrofit-generated API can be exercised without real sockets.
class FakeHttpClientAdapter implements HttpClientAdapter {
  FakeHttpClientAdapter(this.handler);

  ResponseBody Function(RequestOptions request) handler;

  final List<RequestOptions> requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}

  static ResponseBody jsonResponse(Object? body, {int statusCode = 200}) =>
      ResponseBody.fromString(
        jsonEncode(body),
        statusCode,
        headers: const <String, List<String>>{
          Headers.contentTypeHeader: <String>[Headers.jsonContentType],
        },
      );

  static ResponseBody plainResponse(String body, {int statusCode = 200}) =>
      ResponseBody.fromString(
        body,
        statusCode,
        headers: const <String, List<String>>{
          Headers.contentTypeHeader: <String>['text/plain'],
        },
      );
}
