/// Configuração de build via --dart-define.
///
///   BACKEND  "firebase" (padrão), "http" (servidor Dart em ../server)
///            ou "memory" (dados locais de demonstração, sem internet)
///   API_URL  endereço do servidor no modo "http". Vazio = mesma origem
///            da página web.
class AppConfig {
  AppConfig._();

  static const String backend =
      String.fromEnvironment('BACKEND', defaultValue: 'firebase');
  static const String _apiUrl = String.fromEnvironment('API_URL');

  static bool get useFirebase => backend == 'firebase';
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
