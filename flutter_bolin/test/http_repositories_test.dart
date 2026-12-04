import 'dart:convert';

import 'package:bolin_core/bolin_core.dart';
import 'package:flutter_bolin/repositories/api_client.dart';
import 'package:flutter_bolin/repositories/http_auth_repository.dart';
import 'package:flutter_bolin/repositories/http_pool_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  final pool = MockData.pools(DateTime(2026, 11, 27, 20))[1];
  const user = {'id': 'u1', 'name': 'Rafael Souza', 'email': 'r@b.com'};

  http.Response json(Object body, [int status = 200]) => http.Response(
        jsonEncode(body),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  test('login guarda o token e envia nas chamadas seguintes', () async {
    String? authHeader;
    final client = MockClient((request) async {
      if (request.url.path == '/api/auth/login') {
        return json({'token': 'abc', 'user': user});
      }
      authHeader = request.headers['authorization'];
      return json([pool.toJson()]);
    });
    final api = ApiClient(
      baseUrl: Uri.parse('https://bolin.test/'),
      client: client,
    );

    final auth = HttpAuthRepository(api);
    final logged = await auth.signIn(email: 'r@b.com', password: '123456');
    expect(logged.name, 'Rafael Souza');

    final pools = await HttpPoolRepository(api).fetchAll();
    expect(authHeader, 'Bearer abc');
    expect(pools.single.totalPrize, pool.totalPrize);
  });

  test('erro da API vira AppException com a mensagem do servidor', () async {
    final client = MockClient((_) async => json({
          'error': {
            'type': 'unauthorized',
            'message': 'E-mail ou senha incorretos.',
          },
        }, 401));
    final auth = HttpAuthRepository(
      ApiClient(baseUrl: Uri.parse('https://bolin.test'), client: client),
    );

    expect(
      () => auth.signIn(email: 'x@y.com', password: '123456'),
      throwsA(isA<AppException>()
          .having((e) => e.type, 'type', AppErrorType.unauthorized)
          .having((e) => e.message, 'message', 'E-mail ou senha incorretos.')),
    );
  });

  test('falha de rede vira noConnection', () async {
    final client = MockClient((_) async => throw http.ClientException('off'));
    final repo = HttpPoolRepository(
      ApiClient(baseUrl: Uri.parse('https://bolin.test'), client: client),
    );

    expect(
      repo.fetchAll,
      throwsA(isA<AppException>()
          .having((e) => e.type, 'type', AppErrorType.noConnection)),
    );
  });
}
