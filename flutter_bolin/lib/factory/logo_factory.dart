import '../components/brand/logo_component.dart';
import '../view_model/logo_view_model.dart';

class LogoFactory {
  static LogoComponent create({
    double size = 40,
    bool showWordmark = true,
  }) {
    return LogoComponent(
      viewModel: LogoViewModel(size: size, showWordmark: showWordmark),
    );
  }

  /// Símbolo + "bolin." (telas de autenticação).
  static LogoComponent full({double size = 40}) =>
      create(size: size, showWordmark: true);

  /// Apenas o símbolo (cabeçalhos, ícones).
  static LogoComponent mark({double size = 32}) =>
      create(size: size, showWordmark: false);
}
