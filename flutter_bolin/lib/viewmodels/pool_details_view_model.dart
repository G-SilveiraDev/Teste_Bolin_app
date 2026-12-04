import 'package:bolin_core/bolin_core.dart';
import '../core/base_view_model.dart';

/// Tela de detalhes do bolão + formulário de aposta.
class PoolDetailsViewModel extends BaseViewModel {
  final String poolId;
  final PoolRepository _pools;
  final AuthRepository _auth;
  final DateTime Function() _clock;

  PoolDetailsViewModel(
    this.poolId,
    this._pools,
    this._auth, {
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  Pool? _pool;
  String _prediction = '';
  String _amount = '';
  bool _submitted = false;
  bool _isSubmitting = false;
  String? _formError;

  Pool? get pool => _pool;
  bool get isSubmitting => _isSubmitting;
  String? get formError => _formError;
  String? get _userId => _auth.currentUser?.id;

  bool get isOrganizer => _pool != null && _pool!.isOrganizer(_userId ?? '');
  bool get acceptsBets => _pool?.acceptsBets(_clock()) ?? false;
  bool get awaitingWinner => _pool?.awaitingWinner(_clock()) ?? false;
  bool get isClosed => _pool?.isClosed ?? false;

  /// O organizador só gerencia (encerra) após o prazo.
  bool get canManage => isOrganizer && awaitingWinner;
  bool get showManageHint => isOrganizer && acceptsBets;

  Bet? get myBet => _userId == null ? null : _pool?.betOf(_userId!);
  bool get hasBet => myBet != null;
  bool isMine(Bet bet) => bet.userId == _userId;

  /// Apostas ordenadas por valor (maior primeiro), como no wireframe.
  List<Bet> get bets {
    final list = List<Bet>.of(_pool?.bets ?? const []);
    list.sort((a, b) => b.amount.compareTo(a.amount));
    return list;
  }

  String get initialPrediction => myBet?.prediction ?? '';
  String get initialAmount => myBet == null
      ? ''
      : Formatters.currency(myBet!.amount).replaceAll('R\$ ', '');

  String? get predictionError =>
      _submitted ? Validators.required(_prediction, 'seu palpite') : null;
  String? get amountError => _submitted ? Validators.amount(_amount) : null;

  Future<void> load() async {
    final result = await runLoad(() => _pools.fetchById(poolId));
    if (result != null) {
      _pool = result;
      _prediction = initialPrediction;
      _amount = initialAmount;
      _submitted = false;
      notify();
    }
  }

  void setPrediction(String value) => _update(() => _prediction = value);
  void setAmount(String value) => _update(() => _amount = value);

  void _update(void Function() change) {
    change();
    _formError = null;
    notify();
  }

  /// Retorna true se a aposta foi registrada.
  Future<bool> placeBet() async {
    final user = _auth.currentUser;
    if (_isSubmitting || _pool == null) return false;
    _submitted = true;
    _formError = null;

    if (user == null) {
      _formError = 'Sessão expirada. Entre novamente.';
      notify();
      return false;
    }
    if (!acceptsBets) {
      _formError = 'As apostas deste bolão estão encerradas.';
      notify();
      return false;
    }
    if (Validators.required(_prediction, '') != null ||
        Validators.amount(_amount) != null) {
      notify();
      return false;
    }

    _isSubmitting = true;
    notify();
    try {
      _pool = await _pools.placeBet(
        poolId: poolId,
        user: user,
        prediction: _prediction,
        amount: Formatters.parseAmount(_amount)!,
      );
      _submitted = false;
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
