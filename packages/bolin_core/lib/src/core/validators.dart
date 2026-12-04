import 'formatters.dart';

/// Regras de validação puras, reutilizadas por ViewModels e repositórios.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? required(String value, String field) =>
      value.trim().isEmpty ? 'Informe $field.' : null;

  static String? email(String value) {
    if (value.trim().isEmpty) return 'Informe seu e-mail.';
    if (!_email.hasMatch(value.trim())) return 'E-mail inválido.';
    return null;
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Informe sua senha.';
    if (value.length < 6) return 'A senha deve ter ao menos 6 caracteres.';
    return null;
  }

  static String? name(String value) {
    if (value.trim().isEmpty) return 'Informe seu nome.';
    if (value.trim().length < 3) return 'Nome muito curto.';
    return null;
  }

  static String? amount(String value) {
    if (value.trim().isEmpty) return 'Informe o valor.';
    final parsed = Formatters.parseAmount(value);
    if (parsed == null) return 'Valor inválido.';
    if (parsed <= 0) return 'O valor deve ser maior que zero.';
    return null;
  }

  static String? futureDate(DateTime? value, {DateTime? now}) {
    if (value == null) return 'Informe o prazo.';
    if (!value.isAfter(now ?? DateTime.now())) {
      return 'O prazo deve ser uma data futura.';
    }
    return null;
  }
}
