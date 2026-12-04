import 'dart:async';

enum AppErrorType {
  noConnection,
  service,
  timeout,
  validation,
  unauthorized,
  notFound,
}

class AppException implements Exception {
  final AppErrorType type;
  final String message;

  const AppException(this.type, this.message);

  factory AppException.noConnection() => const AppException(
        AppErrorType.noConnection,
        'Sem conexão com a internet.',
      );

  factory AppException.service([
    String message = 'Serviço indisponível. Tente novamente em instantes.',
  ]) =>
      AppException(AppErrorType.service, message);

  factory AppException.timeout() => const AppException(
        AppErrorType.timeout,
        'A solicitação demorou mais que o esperado.',
      );

  factory AppException.validation(String message) =>
      AppException(AppErrorType.validation, message);

  factory AppException.unauthorized(String message) =>
      AppException(AppErrorType.unauthorized, message);

  factory AppException.notFound(String message) =>
      AppException(AppErrorType.notFound, message);

  /// Normaliza qualquer erro recebido em um [AppException].
  factory AppException.from(Object error) {
    if (error is AppException) return error;
    if (error is TimeoutException) return AppException.timeout();
    return AppException.service();
  }

  /// Erros de infraestrutura são exibidos com o FeedbackComponent;
  /// os demais aparecem como mensagem inline no formulário.
  bool get isInfrastructure =>
      type == AppErrorType.noConnection ||
      type == AppErrorType.service ||
      type == AppErrorType.timeout;

  @override
  String toString() => message;
}
