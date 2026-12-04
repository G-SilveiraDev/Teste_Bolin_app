/// Configuração de build via --dart-define.
///
///   BACKEND  "memory" (padrão, dados locais) ou "http" (servidor Bolin)
///   API_URL  endereço do servidor. Vazio = mesma origem da página web,
///            que é o caso quando o próprio servidor publica o app.
class AppConfig {
  AppConfig._();

  static const String backend =
      String.fromEnvironment('BACKEND', defaultValue: 'memory');
  static const String _apiUrl = String.fromEnvironment('API_URL');

  static bool get useHttp => backend == 'http';

  static Uri get apiBaseUrl {
    if (_apiUrl.isNotEmpty) return Uri.parse(_apiUrl);
    final base = Uri.base;
    if (base.scheme == 'http' || base.scheme == 'https') {
      return Uri.parse(base.origin);
    }
    throw StateError(
      'Defina API_URL (--dart-define=API_URL=https://seu-servidor) '
      'para executar fora do navegador.',
    );
  }
}
