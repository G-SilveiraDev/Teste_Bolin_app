import 'package:bolin_core/bolin_core.dart';
import '../core/base_view_model.dart';

/// Tela "Encerrar Bolão" (somente organizador).
class ClosePoolViewModel extends BaseViewModel {
  final String poolId;
  final PoolRepository _pools;
  final AuthRepository _auth;
  final DateTime Function() _clock;

  ClosePoolViewModel(
    this.poolId,
    this._pools,
    this._auth, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  Pool? _pool;
  String? _selectedBetId;
  bool _isSubmitting = false;
  String? _formError;

  Pool? get pool => _pool;
  bool get isSubmitting => _isSubmitting;
  String? get formError => _formError;
  String? get selectedBetId => _selectedBetId;

  List<Bet> get bets {
    final list = List<Bet>.of(_pool?.bets ?? const []);
    list.sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  Bet? get selectedBet {
    for (final bet in bets) {
      if (bet.id == _selectedBetId) return bet;
    }
    return null;
  }

  /// Motivo pelo qual o encerramento não é permitido (null = permitido).
  String? get blockedReason {
    final pool = _pool;
    if (pool == null) return null;
    final userId = _auth.currentUser?.id ?? '';
    if (!pool.isOrganizer(userId)) {
      return 'Apenas o organizador pode encerrar o bolão.';
    }
    if (pool.isClosed) return 'Este bolão já foi encerrado.';
    if (!pool.isDeadlinePassed(_clock())) {
      return 'O bolão só pode ser encerrado após o prazo das apostas.';
    }
    if (pool.bets.isEmpty) return 'Nenhuma aposta foi registrada.';
    return null;
  }

  bool get canConfirm =>
      blockedReason == null && _selectedBetId != null && !_isSubmitting;

  Future<void> load() async {
    final result = await runLoad(() => _pools.fetchById(poolId));
    if (result != null) {
      _pool = result;
      notify();
    }
  }

  void select(String betId) {
    if (_isSubmitting || blockedReason != null) return;
    _selectedBetId = betId;
    _formError = null;
    notify();
  }

  /// Retorna true se o bolão foi encerrado.
  Future<bool> confirm() async {
    final userId = _auth.currentUser?.id;
    if (!canConfirm || userId == null) return false;

    _isSubmitting = true;
    _formError = null;
    notify();
    try {
      _pool = await _pools.close(
        poolId: poolId,
        requesterId: userId,
        winnerBetId: _selectedBetId!,
      );
      return true;
    } catch (e) {
      _formError = AppException.from(e).message;
      return false;
    } finally {
      _isSubmitting = false;
      notify();
    }
  }
}
