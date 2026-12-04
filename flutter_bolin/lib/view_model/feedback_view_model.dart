import 'package:flutter/foundation.dart';

enum FeedbackType { noConnection, serviceError, timeout, loading }

class FeedbackViewModel {
  final FeedbackType type;
  final String title;
  final String message;
  final String actionText;
  final VoidCallback? onRetry;

  const FeedbackViewModel({
    required this.type,
    required this.title,
    required this.message,
    this.actionText = 'Tentar novamente',
    this.onRetry,
  });
}
