import 'package:flutter/foundation.dart';

import 'package:bolin_core/bolin_core.dart';

enum ViewStatus { idle, loading, success, error }

/// Base dos ViewModels de tela: estado de carregamento da página
/// e proteção contra notificações após o dispose.
abstract class BaseViewModel extends ChangeNotifier {
  ViewStatus _status = ViewStatus.idle;
  AppException? _error;
  bool _disposed = false;

  ViewStatus get status => _status;
  AppException? get error => _error;
  bool get isLoading => _status == ViewStatus.loading;
  bool get hasError => _status == ViewStatus.error;
  bool get isReady => _status == ViewStatus.success;

  /// Executa o carregamento principal da tela, atualizando [status].
  /// Com [silent], mantém o conteúdo atual visível durante a atualização.
  @protected
  Future<T?> runLoad<T>(
    Future<T> Function() task, {
    bool silent = false,
  }) async {
    if (!(silent && _status == ViewStatus.success)) {
      _status = ViewStatus.loading;
      _error = null;
      notify();
    }
    try {
      final result = await task();
      _status = ViewStatus.success;
      notify();
      return result;
    } catch (e) {
      _error = AppException.from(e);
      _status = ViewStatus.error;
      notify();
      return null;
    }
  }

  @protected
  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
