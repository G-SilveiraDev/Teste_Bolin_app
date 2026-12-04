class Formatters {
  Formatters._();

  static const List<String> _months = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];

  /// 1500.5 -> "R$ 1.500,50"
  static String currency(double value) {
    final negative = value < 0;
    final cents = (value.abs() * 100).round();
    final integer = (cents ~/ 100).toString();
    final decimal = (cents % 100).toString().padLeft(2, '0');

    final buffer = StringBuffer();
    for (var i = 0; i < integer.length; i++) {
      if (i > 0 && (integer.length - i) % 3 == 0) buffer.write('.');
      buffer.write(integer[i]);
    }
    return '${negative ? '-' : ''}R\$ $buffer,$decimal';
  }

  /// Aceita "50", "50,5", "1.250,00" e "50.5".
  static double? parseAmount(String input) {
    var text = input.replaceAll('R\$', '').replaceAll(' ', '').trim();
    if (text.isEmpty) return null;
    if (text.contains(',')) {
      text = text.replaceAll('.', '').replaceAll(',', '.');
    }
    return double.tryParse(text);
  }

  static String _two(int n) => n.toString().padLeft(2, '0');

  /// "22 nov 2026, 18:00"
  static String dateTime(DateTime d) =>
      '${_two(d.day)} ${_months[d.month - 1]} ${d.year}, '
      '${_two(d.hour)}:${_two(d.minute)}';

  /// "22 nov · 18:00"
  static String shortDateTime(DateTime d) =>
      '${_two(d.day)} ${_months[d.month - 1]} · '
      '${_two(d.hour)}:${_two(d.minute)}';

  /// "Rafael Souza" -> "RS"
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  static String participants(int count) =>
      count == 1 ? '1 participante' : '$count participantes';

  static String bets(int count) =>
      count == 1 ? '1 aposta' : '$count apostas';

  static String pools(int count) =>
      count == 1 ? '1 bolão' : '$count bolões';
}
