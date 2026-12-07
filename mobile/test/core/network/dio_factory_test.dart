import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/network/dio_factory.dart';

void main() {
  test('defaults to the Docker Compose API port and requests JSON', () {
    final dio = DioFactory.create();
    addTearDown(() => dio.close(force: true));

    expect(dio.options.baseUrl, 'https://localhost:8443');
    expect(dio.options.headers['Accept'], 'application/json');
  });
}
