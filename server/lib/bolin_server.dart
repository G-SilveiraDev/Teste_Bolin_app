/// Servidor de teste do Bolin.
library;

import 'package:shelf/shelf.dart';
import 'package:shelf_static/shelf_static.dart';

import 'src/api.dart';
import 'src/middleware.dart';

export 'src/api.dart' show BolinApi;

/// Junta a API (/api/*) e, se informado, o build web do app ([publicDir]).
/// Servindo os dois na mesma origem, o app não precisa de CORS nem de URL
/// configurada: basta abrir o endereço do servidor no navegador.
Handler createServerHandler({
  required BolinApi api,
  String? publicDir,
  String corsOrigin = '*',
}) {
  final apiHandler = const Pipeline()
      .addMiddleware(cors(origin: corsOrigin))
      .addMiddleware(handleErrors())
      .addHandler(api.router.call);

  final Handler? staticHandler = publicDir == null
      ? null
      : createStaticHandler(publicDir, defaultDocument: 'index.html');

  return (Request request) {
    final path = request.url.path;
    if (path == 'api' || path.startsWith('api/')) return apiHandler(request);
    if (staticHandler != null) return staticHandler(request);
    return Response.notFound(
      'App web não publicado. Gere com "flutter build web" e copie '
      'build/web para a pasta public/ do servidor.',
    );
  };
}
