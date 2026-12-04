import '../core/base_view_model.dart';
import 'package:bolin_core/bolin_core.dart';

/// Tela "Meus Bolões".
class PoolsViewModel extends BaseViewModel {
  final PoolRepository _pools;
  final AuthRepository _auth;
  final DateTime Function() _clock;

  PoolsViewModel(this._pools, this._auth, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  List<Pool> _items = const [];

  AppUser? get user => _auth.currentUser;
  String get greetingName => user?.firstName ?? '';
  String get userInitials => user?.initials ?? '?';
  DateTime get now => _clock();

  List<Pool> get activePools =>
      _items.where((p) => !p.isClosed).toList(growable: false);

  List<Pool> get closedPools =>
      _items.where((p) => p.isClosed).toList(growable: false);

  bool get isEmpty => _items.isEmpty;

  Future<void> load() => _fetch(silent: false);

  /// Atualiza sem substituir a lista pelo indicador de carregamento.
  Future<void> refresh() => _fetch(silent: true);

  Future<void> _fetch({required bool silent}) async {
    final result = await runLoad(_pools.fetchAll, silent: silent);
    if (result != null) {
      _items = result;
      notify();
    }
  }

  Future<void> signOut() => _auth.signOut();
}
