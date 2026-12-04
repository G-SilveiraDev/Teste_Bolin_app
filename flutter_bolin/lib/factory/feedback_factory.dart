import 'package:flutter/foundation.dart';

import '../components/feedback/feedback_component.dart';
import '../view_model/feedback_view_model.dart';

class FeedbackFactory {
  static FeedbackComponent create({
    required FeedbackType type,
    required String title,
    required String message,
    String actionText = 'Tentar novamente',
    VoidCallback? onRetry,
  }) {
    return FeedbackComponent(
      viewModel: FeedbackViewModel(
        type: type,
        title: title,
        message: message,
        actionText: actionText,
        onRetry: onRetry,
      ),
    );
  }

  static FeedbackComponent noConnection({
    String title = 'Sem conexão com a internet',
    String message = 'Verifique sua conexão e tente novamente.',
    String actionText = 'Tentar novamente',
    VoidCallback? onRetry,
  }) {
    return create(
      type: FeedbackType.noConnection,
      title: title,
      message: message,
      actionText: actionText,
      onRetry: onRetry,
    );
  }

  static FeedbackComponent serviceError({
    String title = 'Serviço indisponível',
    String message = 'Não foi possível carregar as informações. '
        'Tente novamente em instantes.',
    String actionText = 'Tentar novamente',
    VoidCallback? onRetry,
  }) {
    return create(
      type: FeedbackType.serviceError,
      title: title,
      message: message,
      actionText: actionText,
      onRetry: onRetry,
    );
  }

  static FeedbackComponent timeout({
    String title = 'Tempo esgotado',
    String message = 'A solicitação demorou mais que o esperado. '
        'Tente novamente.',
    String actionText = 'Tentar novamente',
    VoidCallback? onRetry,
  }) {
    return create(
      type: FeedbackType.timeout,
      title: title,
      message: message,
      actionText: actionText,
      onRetry: onRetry,
    );
  }

  static FeedbackComponent loading({
    String title = 'Carregando...',
    String message = 'Aguarde enquanto buscamos as informações.',
  }) {
    return create(
      type: FeedbackType.loading,
      title: title,
      message: message,
    );
  }
}
