import 'package:dio/dio.dart';
import 'package:flutter_base/base/data_state.dart';
import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/services/token_store.dart';

enum HttpMethod { get, post, put, patch, delete }

/// Only relative paths within the configured API are accepted.
/// Authentication is opt-in. Session policy belongs to the consuming app.
final class ApiClient {
  ApiClient(AppConfig config, this._tokens, {HttpClientAdapter? adapter})
    : _base = config.apiBaseUrl,
      _dio = Dio(
        BaseOptions(
          connectTimeout: config.timeout,
          receiveTimeout: config.timeout,
          sendTimeout: config.timeout,
          followRedirects: false,
          headers: {'Accept': 'application/json'},
        ),
      ) {
    if (adapter != null) _dio.httpClientAdapter = adapter;
  }

  final Uri? _base;
  final Dio _dio;
  final TokenStore _tokens;

  Future<DataState<T>> request<T>(
    String path, {
    required T Function(Object? body) decode,
    HttpMethod method = HttpMethod.get,
    Map<String, dynamic>? query,
    Object? body,
    bool authenticated = false,
    CancelToken? cancelToken,
  }) async {
    final base = _base;
    final relative = Uri.tryParse(path);
    if (base == null ||
        relative == null ||
        relative.hasScheme ||
        relative.hasAuthority ||
        relative.hasFragment ||
        relative.hasQuery ||
        relative.path.startsWith('/') ||
        relative.pathSegments.contains('..')) {
      return DataFailed<T>(Failure.configuration);
    }
    final uri = base.resolveUri(relative);
    if (uri.origin != base.origin || !uri.path.startsWith(base.path)) {
      return DataFailed<T>(Failure.configuration);
    }

    final headers = <String, String>{};
    if (authenticated) {
      final String? token;
      try {
        token = await _tokens.read();
      } on Exception {
        return DataFailed<T>(Failure.storage);
      }
      if (token == null || token.trim().isEmpty) {
        return DataFailed<T>(Failure.unauthorized);
      }
      headers['Authorization'] = 'Bearer $token';
    }

    try {
      final response = await _dio.request<Object?>(
        uri.toString(),
        data: body,
        queryParameters: query,
        options: Options(method: method.name.toUpperCase(), headers: headers),
        cancelToken: cancelToken,
      );
      return DataSuccess<T>(decode(response.data));
    } on DioException catch (error) {
      return DataFailed<T>(
        _classify(error),
        statusCode: error.response?.statusCode,
      );
    } on FormatException {
      return DataFailed<T>(Failure.invalidData);
    } on TypeError {
      return DataFailed<T>(Failure.invalidData);
    }
  }

  Failure _classify(DioException error) => switch (error.type) {
    DioExceptionType.connectionTimeout ||
    DioExceptionType.sendTimeout ||
    DioExceptionType.receiveTimeout ||
    DioExceptionType.transformTimeout => Failure.timeout,
    DioExceptionType.cancel => Failure.cancelled,
    DioExceptionType.connectionError ||
    DioExceptionType.badCertificate => Failure.unavailable,
    DioExceptionType.badResponse => switch (error.response?.statusCode ?? 0) {
      401 => Failure.unauthorized,
      403 => Failure.forbidden,
      404 => Failure.notFound,
      429 => Failure.rateLimited,
      >= 500 => Failure.server,
      _ => Failure.rejected,
    },
    DioExceptionType.unknown =>
      error.error is FormatException ? Failure.invalidData : Failure.unexpected,
  };

  void close() => _dio.close(force: true);
}
