import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quraaa/core/network/http_helper.dart';

class _FlakyAdapter implements HttpClientAdapter {
  _FlakyAdapter(this.failures, {this.status = 200});

  int failures;
  final int status;
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    if (failures-- > 0) {
      throw const HttpException('Software caused connection abort');
    }
    return ResponseBody.fromString('ok', status);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  (HttpHelper, _FlakyAdapter) build(int failures, {int status = 200}) {
    final _FlakyAdapter adapter = _FlakyAdapter(failures, status: status);
    final Dio dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = adapter;
    return (HttpHelper(dio), adapter);
  }

  test('a read is repeated after a dropped connection', () async {
    final (HttpHelper http, _FlakyAdapter adapter) = build(1);
    expect((await http.get('/books')).data, 'ok');
    expect(adapter.calls, 2);
  });

  test('a read gives up after three attempts', () async {
    final (HttpHelper http, _FlakyAdapter adapter) = build(9);
    await expectLater(http.get('/books'), throwsA(isA<DioException>()));
    expect(adapter.calls, 3);
  });

  test('server errors and writes are not repeated', () async {
    final (HttpHelper http, _FlakyAdapter adapter) = build(0, status: 500);
    await expectLater(http.get('/books'), throwsA(isA<DioException>()));
    expect(adapter.calls, 1);

    final (HttpHelper writer, _FlakyAdapter writes) = build(1);
    await expectLater(writer.post('/orders'), throwsA(isA<DioException>()));
    expect(writes.calls, 1);
  });
}
