import 'dart:async';
import 'dart:convert';

import 'package:bolin_core/bolin_core.dart';
import 'package:http/http.dart' as http;

/// Cliente HTTP da API do Bolin. Converte falhas de rede e respostas
/// de erro em [AppException], mantendo o contrato dos repositórios.
class ApiClient {
  final String _baseUrl;
  final http.Client _http;
  final Duration timeout;

  /// Token da sessão atual (enviado como Bearer).
  String? token;

  ApiClient({
    required Uri baseUrl,
    http.Client? client,
    this.timeout = const Duration(seconds: 15),
  })  : _baseUrl = baseUrl.toString().replaceAll(RegExp(r'/+$'), ''),
        _http = client ?? http.Client();

  Future<dynamic> get(String path) => _send('GET', path);

  Future<dynamic> post(String path, [Map<String, dynamic>? body]) =>
      _send('POST', path, body);

  Future<dynamic> _send(
    String method,
    String path, [
    Map<String, dynamic>? body,
  ]) async {
    final request = http.Request(method, Uri.parse('$_baseUrl$path'));
    request.headers['accept'] = 'application/json';
    final currentToken = token;
    if (currentToken != null) {
      request.headers['authorization'] = 'Bearer $currentToken';
    }
    if (body != null) {
      request.headers['content-type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final response = await _execute(request);
    final text = utf8.decode(response.bodyBytes);
    final Object? decoded = text.isEmpty ? null : _tryDecode(text);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }
    throw _toException(response.statusCode, decoded);
  }

  Future<http.Response> _execute(http.Request request) async {
    try {
      final streamed = await _http.send(request).timeout(timeout);
      return await http.Response.fromStream(streamed).timeout(timeout);
    } on TimeoutException {
      throw AppException.timeout();
    } on http.ClientException {
      throw AppException.noConnection();
    }
  }

  Object? _tryDecode(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  AppException _toException(int status, Object? body) {
    if (body is Map<String, dynamic> && body['error'] is Map) {
      final error = body['error'] as Map;
      final message = error['message'] as String? ?? '';
      final type = AppErrorType.values.firstWhere(
        (t) => t.name == error['type'],
        orElse: () => AppErrorType.service,
      );
      return AppException(type, message);
    }
    if (status == 401) {
      return AppException.unauthorized('Sessão expirada. Entre novamente.');
    }
    if (status == 404) return AppException.notFound('Recurso não encontrado.');
    return AppException.service();
  }

  void close() => _http.close();
}
