import 'dart:io';

import 'package:bolin_server/bolin_server.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;

/// Variáveis de ambiente:
///   PORT         porta HTTP (padrão 8080; definida pelos serviços de nuvem)
///   PUBLIC_DIR   pasta com o build web do app (padrão "public")
///   SEED_DEMO    "false" para iniciar sem os dados de demonstração
///   CORS_ORIGIN  origem permitida para chamadas de outra origem (padrão "*")
Future<void> main() async {
  final env = Platform.environment;
  final port = int.tryParse(env['PORT'] ?? '') ?? 8080;
  final publicDir = env['PUBLIC_DIR'] ?? 'public';
  final hasWebApp = File('$publicDir/index.html').existsSync();

  final api = BolinApi.inMemory(seedDemoData: env['SEED_DEMO'] != 'false');
  final handler = const Pipeline()
      .addMiddleware(logRequests())
      .addHandler(createServerHandler(
        api: api,
        publicDir: hasWebApp ? publicDir : null,
        corsOrigin: env['CORS_ORIGIN'] ?? '*',
      ));

  final server = await shelf_io.serve(handler, InternetAddress.anyIPv4, port);
  server.autoCompress = true;

  stdout.writeln('Bolin server ouvindo na porta ${server.port}');
  stdout.writeln(hasWebApp
      ? 'App web servido a partir de "$publicDir".'
      : 'Somente API (pasta "$publicDir" sem index.html).');
}
