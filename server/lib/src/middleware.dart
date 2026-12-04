import 'dart:io';

import 'package:bolin_core/bolin_core.dart';
import 'package:shelf/shelf.dart';

import 'http_utils.dart';

/// Converte exceções em respostas JSON padronizadas.
Middleware handleErrors() {
  return (Handler inner) {
    return (Request request) async {
      try {
        return await inner(request);
      } on AppException catch (e) {
        return errorResponse(e);
      } catch (e, stack) {
        stderr.writeln('Erro inesperado em ${request.method} '
            '${request.requestedUri}: $e\n$stack');
        return errorResponse(AppException.service(), status: 500);
      }
    };
  };
}

/// CORS para quando o app web roda em outra origem (ex.: flutter run).
/// O token vai no header Authorization (sem cookies), então "*" é seguro
/// para um ambiente de teste.
Middleware cors({String origin = '*'}) {
  final headers = {
    'access-control-allow-origin': origin,
    'access-control-allow-methods': 'GET, POST, OPTIONS',
    'access-control-allow-headers': 'Authorization, Content-Type, Accept',
    'access-control-max-age': '86400',
  };

  return (Handler inner) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response(204, headers: headers);
      }
      final response = await inner(request);
      return response.change(headers: headers);
    };
  };
}
