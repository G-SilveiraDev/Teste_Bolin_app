import 'package:flutter/widgets.dart';

import '../factory/viewmodel_factory.dart';

/// Injeção de dependência sem pacotes externos:
/// expõe o [ViewModelFactory] para toda a árvore de widgets.
class AppScope extends InheritedWidget {
  final ViewModelFactory viewModels;

  const AppScope({
    super.key,
    required this.viewModels,
    required super.child,
  });

  /// Pode ser chamado em initState (não registra dependência).
  static ViewModelFactory read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope não encontrado na árvore de widgets.');
    return scope!.viewModels;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      viewModels != oldWidget.viewModels;
}
