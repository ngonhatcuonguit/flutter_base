import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_base/base/data_state.dart';
import 'package:flutter_base/core/configs/app_config.dart';
import 'package:flutter_base/services/api_client.dart';
import 'package:flutter_base/services/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

class _Adapter implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  int status = 200;
  String body = '{"count":7}';
  DioExceptionType? failure;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (failure case final type?) {
      throw DioException(requestOptions: options, type: type);
    }
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _Tokens extends Fake implements TokenStore {
  String? token;
  int reads = 0;

  @override
  Future<String?> read() async {
    reads++;
    return token;
  }
}

void main() {
  late _Adapter adapter;
  late _Tokens tokens;
  late ApiClient api;
  int decode(Object? value) => (value as Map<String, dynamic>)['count'] as int;

  setUp(() {
    adapter = _Adapter();
    tokens = _Tokens();
    api = ApiClient(
      AppConfig(
        environment: Environment.dev,
        apiBaseUrl: 'https://example.org/v1',
      ),
      tokens,
      adapter: adapter,
    );
  });
  tearDown(() => api.close());

  test('invalid settings fail before making a request', () {
    for (final url in [
      'http://example.org',
      'bad',
      'https://u@example.org',
      'https://example.org/?q=1',
      'https://example.org/#details',
    ]) {
      expect(
        () => AppConfig(environment: Environment.prod, apiBaseUrl: url),
        throwsFormatException,
      );
    }
    for (final timeout in ['abc', '0', '120001']) {
      expect(
        () => AppConfig(environment: Environment.dev, timeoutMs: timeout),
        throwsFormatException,
      );
    }
  });

  test('no API configured means no outbound requests', () async {
    final disabled = ApiClient(
      AppConfig(environment: Environment.prod, apiBaseUrl: ''),
      tokens,
      adapter: adapter,
    );
    addTearDown(disabled.close);
    final result = await disabled.request('items', decode: decode);
    expect((result as DataFailed).reason, Failure.configuration);
    expect(adapter.requests, isEmpty);
  });

  test(
    'preserves the base path, encodes query and skips token lookup by default',
    () async {
      final result = await api.request(
        'items',
        query: {'page': 2},
        decode: decode,
      );
      expect((result as DataSuccess).data, 7);
      final req = adapter.requests.single;
      expect(req.uri.toString(), 'https://example.org/v1/items?page=2');
      expect(req.headers.containsKey('Authorization'), isFalse);
      expect(tokens.reads, 0);
    },
  );

  test(
    'reads a token per authenticated request without following redirects',
    () async {
      final missing = await api.request(
        'items',
        authenticated: true,
        decode: decode,
      );
      expect((missing as DataFailed).reason, Failure.unauthorized);
      expect(adapter.requests, isEmpty);
      for (final value in ['first', 'second']) {
        tokens.token = value;
        await api.request(
          'items',
          method: HttpMethod.post,
          authenticated: true,
          body: {'count': 7},
          decode: decode,
        );
        expect(adapter.requests.last.headers['Authorization'], 'Bearer $value');
        expect(adapter.requests.last.followRedirects, isFalse);
        expect(adapter.requests.last.method, 'POST');
      }
    },
  );

  test('rejects paths outside the API before reading credentials', () async {
    for (final path in [
      'https://example.net',
      '//example.net',
      '../items',
      '/items',
      'items?query=test',
      'items#detail',
    ]) {
      final result = await api.request(
        path,
        authenticated: true,
        decode: decode,
      );
      expect(
        (result as DataFailed).reason,
        Failure.configuration,
        reason: path,
      );
    }
    expect(tokens.reads, 0);
    expect(adapter.requests, isEmpty);
  });

  for (final entry in {
    302: Failure.rejected,
    400: Failure.rejected,
    401: Failure.unauthorized,
    403: Failure.forbidden,
    404: Failure.notFound,
    429: Failure.rateLimited,
    503: Failure.server,
  }.entries) {
    test('maps HTTP ${entry.key} and retains the status', () async {
      adapter.status = entry.key;
      final result = await api.request('items', decode: decode) as DataFailed;
      expect(result.reason, entry.value);
      expect(result.statusCode, entry.key);
    });
  }

  test('classifies timeouts, cancellation and malformed data', () async {
    adapter.failure = DioExceptionType.receiveTimeout;
    final timeout = await api.request('items', decode: decode);
    expect((timeout as DataFailed).reason, Failure.timeout);
    adapter.failure = null;
    final cancelled = await api.request(
      'items',
      decode: decode,
      cancelToken: CancelToken()..cancel(),
    );
    expect((cancelled as DataFailed).reason, Failure.cancelled);
    for (final invalid in ['{}', '{']) {
      adapter.body = invalid;
      final result = await api.request('items', decode: decode);
      expect((result as DataFailed).reason, Failure.invalidData);
    }
  });
}
