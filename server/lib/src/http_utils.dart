import 'dart:convert';

import 'package:bolin_core/bolin_core.dart';
import 'package:shelf/shelf.dart';

const _jsonHeaders = {'content-type': 'application/json; charset=utf-8'};
const _maxBodyBytes = 64 * 1024;

Response jsonResponse(Object? body, {int status = 200}) {
  return Response(status, body: jsonEncode(body), headers: _jsonHeaders);
}

Response noContent() => Response(204);

int statusFor(AppErrorType type) {
  switch (type) {
    case AppErrorType.validation:
      return 400;
    case AppErrorType.unauthorized:
      return 401;
    case AppErrorType.notFound:
      return 404;
    case AppErrorType.timeout:
      return 504;
    case AppErrorType.noConnection:
    case AppErrorType.service:
      return 503;
  }
}

/// Formato de erro consumido pelo ApiClient do app.
Response errorResponse(AppException error, {int? status}) {
  return jsonResponse(
    {
      'error': {'type': error.type.name, 'message': error.message},
    },
    status: status ?? statusFor(error.type),
  );
}

Future<Map<String, dynamic>> readJsonObject(Request request) async {
  final length = request.contentLength;
  if (length != null && length > _maxBodyBytes) {
    throw AppException.validation('Requisição muito grande.');
  }
  final text = await request.readAsString();
  if (text.length > _maxBodyBytes) {
    throw AppException.validation('Requisição muito grande.');
  }
  if (text.trim().isEmpty) return <String, dynamic>{};
  Object? decoded;
  try {
    decoded = jsonDecode(text);
  } on FormatException {
    throw AppException.validation('JSON inválido.');
  }
  if (decoded is! Map<String, dynamic>) {
    throw AppException.validation('O corpo deve ser um objeto JSON.');
  }
  return decoded;
}

String requireString(
  Map<String, dynamic> body,
  String field, {
  required int maxLength,
}) {
  final value = body[field];
  if (value is! String) {
    throw AppException.validation('Campo "$field" é obrigatório.');
  }
  if (value.length > maxLength) {
    throw AppException.validation(
      'Campo "$field" deve ter no máximo $maxLength caracteres.',
    );
  }
  return value;
}

num requireNumber(Map<String, dynamic> body, String field) {
  final value = body[field];
  if (value is! num) {
    throw AppException.validation('Campo "$field" deve ser numérico.');
  }
  return value;
}

/// Lança a primeira mensagem de erro de validação, se houver.
void ensureValid(List<String?> errors) {
  for (final error in errors) {
    if (error != null) throw AppException.validation(error);
  }
}

String? bearerToken(Request request) {
  final header = request.headers['authorization'];
  if (header == null || !header.startsWith('Bearer ')) return null;
  final token = header.substring(7).trim();
  return token.isEmpty ? null : token;
}
