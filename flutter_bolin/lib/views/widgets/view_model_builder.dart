import 'package:flutter/material.dart';

import '../../core/app_scope.dart';
import '../../factory/viewmodel_factory.dart';

/// Cria o ViewModel via [ViewModelFactory], escuta suas mudanças
/// e o descarta junto com a tela.
class ViewModelBuilder<T extends ChangeNotifier> extends StatefulWidget {
  final T Function(ViewModelFactory factory) create;
  final void Function(T viewModel)? onReady;
  final Widget Function(BuildContext context, T viewModel) builder;

  const ViewModelBuilder({
    super.key,
    required this.create,
    required this.builder,
    this.onReady,
  });

  @override
  State<ViewModelBuilder<T>> createState() => _ViewModelBuilderState<T>();
}

class _ViewModelBuilderState<T extends ChangeNotifier>
    extends State<ViewModelBuilder<T>> {
  late final T _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = widget.create(AppScope.read(context));
    widget.onReady?.call(_viewModel);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) => widget.builder(context, _viewModel),
    );
  }
}
