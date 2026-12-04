import 'package:bolin_core/bolin_core.dart';
import '../core/base_view_model.dart';

/// Tela "Criar Novo Bolão".
class CreatePoolViewModel extends BaseViewModel {
  final PoolRepository _pools;
  final AuthRepository _auth;
  final DateTime Function() _clock;

  CreatePoolViewModel(this._pools, this._auth, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  String _title = '';
  String _description = '';
  DateTime? _deadline;
  bool _submitted = false;
  bool _isSubmitting = false;
  String? _formError;

  DateTime? get deadline => _deadline;
  String? get deadlineLabel =>
      _deadline == null ? null : Formatters.dateTime(_deadline!);
  bool get isSubmitting => _isSubmitting;
  String? get formError => _formError;

  /// Data inicial sugerida para o seletor.
  DateTime get suggestedDeadline =>
      _deadline ?? _clock().add(const Duration(days: 1));
  DateTime get firstSelectableDate => _clock();

  String? get titleError =>
      _submitted ? Validators.required(_title, 'o título do evento') : null;
  String? get descriptionError => _submitted
      ? Validators.required(_description, 'a descrição ou regras')
      : null;
  String? get deadlineError =>
      _submitted ? Validators.futureDate(_deadline, now: _clock()) : null;

  void setTitle(String value) => _update(() => _title = value);
  void setDescription(String value) => _update(() => _description = value);
  void setDeadline(DateTime value) => _update(() => _deadline = value);

  void _update(void Function() change) {
    change();
    _formError = null;
    notify();
  }

  bool get _isValid =>
      Validators.required(_title, '') == null &&
      Validators.required(_description, '') == null &&
      Validators.futureDate(_deadline, now: _clock()) == null;

  /// Retorna o bolão criado ou null em caso de erro.
  Future<Pool?> submit() async {
    if (_isSubmitting) return null;
    _submitted = true;
    _formError = null;
    final organizer = _auth.currentUser;
    if (organizer == null) {
      _formError = 'Sessão expirada. Entre novamente.';
      notify();
      return null;
    }
    if (!_isValid) {
      notify();
      return null;
    }

    _isSubmitting = true;
    notify();
    try {
      return await _pools.create(
        title: _title,
        description: _description,
        deadline: _deadline!,
        organizer: organizer,
      );
    } catch (e) {
      _formError = AppException.from(e).message;
      return null;
    } finally {
      _isSubmitting = false;
      notify();
    }
  }
}
