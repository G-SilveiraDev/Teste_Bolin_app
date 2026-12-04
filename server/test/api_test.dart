import 'dart:convert';

import 'package:bolin_server/bolin_server.dart';
import 'package:shelf/shelf.dart';
import 'package:test/test.dart';

void main() {
  final now = DateTime(2026, 11, 27, 20);
  late Handler handler;

  setUp(() {
    handler = createServerHandler(api: BolinApi.inMemory(clock: () => now));
  });

  Future<(int, dynamic)> call(
    String method,
    String path, {
    Map<String, dynamic>? body,
    String? token,
  }) async {
    final response = await handler(Request(
      method,
      Uri.parse('http://localhost$path'),
      body: body == null ? null : jsonEncode(body),
      headers: {
        'content-type': 'application/json',
        if (token != null) 'authorization': 'Bearer $token',
      },
    ));
    final text = await response.readAsString();
    return (response.statusCode, text.isEmpty ? null : jsonDecode(text));
  }

  Future<String> signUp(String email) async {
    final (status, json) = await call('POST', '/api/auth/signup', body: {
      'name': 'Nova Pessoa',
      'email': email,
      'password': 'segredo1',
    });
    expect(status, 201);
    return json['token'] as String;
  }

  test('health', () async {
    final (status, json) = await call('GET', '/api/health');
    expect(status, 200);
    expect(json['status'], 'ok');
  });

  test('cadastro, login e e-mail duplicado', () async {
    await signUp('nova@teste.com');

    final (loginStatus, login) = await call('POST', '/api/auth/login',
        body: {'email': 'nova@teste.com', 'password': 'segredo1'});
    expect(loginStatus, 200);
    expect(login['user']['name'], 'Nova Pessoa');

    final (dupStatus, dup) = await call('POST', '/api/auth/signup', body: {
      'name': 'Outra',
      'email': 'nova@teste.com',
      'password': 'segredo1',
    });
    expect(dupStatus, 400);
    expect(dup['error']['type'], 'validation');
  });

  test('senha incorreta retorna 401', () async {
    final (status, json) = await call('POST', '/api/auth/login',
        body: {'email': 'rafael@bolao.com', 'password': 'errada1'});
    expect(status, 401);
    expect(json['error']['message'], isNotEmpty);
  });

  test('bolões exigem sessão', () async {
    final (status, _) = await call('GET', '/api/pools');
    expect(status, 401);
  });

  test('novo usuário cria bolão e outro usuário aposta nele', () async {
    final organizer = await signUp('org@teste.com');
    final (createStatus, pool) = await call('POST', '/api/pools',
        token: organizer,
        body: {
          'title': 'Rodada final',
          'description': 'Quem vence a final? Palpite exato leva.',
          'deadline': now.add(const Duration(days: 1)).toUtc().toIso8601String(),
        });
    expect(createStatus, 201);

    final bettor = await signUp('bet@teste.com');
    final (betStatus, updated) = await call(
        'POST', '/api/pools/${pool['id']}/bets',
        token: bettor, body: {'prediction': 'Opção A', 'amount': 25});
    expect(betStatus, 200);
    expect((updated['bets'] as List).length, 1);

    final (listStatus, list) = await call('GET', '/api/pools', token: bettor);
    expect(listStatus, 200);
    expect((list as List).any((p) => p['id'] == pool['id']), isTrue);
  });

  test('apenas o organizador encerra', () async {
    final (_, login) = await call('POST', '/api/auth/login',
        body: {'email': 'marina@bolao.com', 'password': '123456'});
    final (status, json) = await call('POST', '/api/pools/p1/close',
        token: login['token'] as String, body: {'winnerBetId': 'p1-b0'});
    expect(status, 401);
    expect(json['error']['type'], 'unauthorized');
  });

  test('rota inexistente retorna JSON 404', () async {
    final (status, json) = await call('GET', '/api/nada');
    expect(status, 404);
    expect(json['error']['type'], 'notFound');
  });

  test('preflight CORS', () async {
    final response = await handler(
      Request('OPTIONS', Uri.parse('http://localhost/api/pools')),
    );
    expect(response.statusCode, 204);
    expect(response.headers['access-control-allow-origin'], '*');
  });
}
