import 'bet.dart';

enum PoolStatus {
  open,
  closed;

  factory PoolStatus.fromJson(String value) => PoolStatus.values.firstWhere(
        (s) => s.name == value,
        orElse: () => PoolStatus.open,
      );
}

class Pool {
  final String id;
  final String title;
  final String description;
  final DateTime deadline;
  final String organizerId;
  final String organizerName;
  final PoolStatus status;
  final List<Bet> bets;
  final String? winnerBetId;
  final DateTime createdAt;

  Pool({
    required this.id,
    required this.title,
    required this.description,
    required this.deadline,
    required this.organizerId,
    required this.organizerName,
    required this.createdAt,
    this.status = PoolStatus.open,
    List<Bet> bets = const [],
    this.winnerBetId,
  }) : bets = List.unmodifiable(bets);

  factory Pool.fromJson(Map<String, dynamic> json) {
    return Pool(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String,
      deadline: DateTime.parse(json['deadline'] as String).toLocal(),
      organizerId: json['organizerId'] as String,
      organizerName: json['organizerName'] as String,
      status: PoolStatus.fromJson(json['status'] as String),
      winnerBetId: json['winnerBetId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
      bets: (json['bets'] as List<dynamic>? ?? const [])
          .map((e) => Bet.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'deadline': deadline.toUtc().toIso8601String(),
        'organizerId': organizerId,
        'organizerName': organizerName,
        'status': status.name,
        'winnerBetId': winnerBetId,
        'createdAt': createdAt.toUtc().toIso8601String(),
        'bets': bets.map((b) => b.toJson()).toList(),
      };

  /// Prêmio total = soma das apostas.
  double get totalPrize => bets.fold<double>(0, (sum, b) => sum + b.amount);

  int get participantsCount => bets.length;

  bool get isClosed => status == PoolStatus.closed;

  bool isDeadlinePassed([DateTime? now]) =>
      !(now ?? DateTime.now()).isBefore(deadline);

  /// Aberto e dentro do prazo.
  bool acceptsBets([DateTime? now]) => !isClosed && !isDeadlinePassed(now);

  /// Aberto, prazo encerrado e aguardando o organizador definir o vencedor.
  bool awaitingWinner([DateTime? now]) => !isClosed && isDeadlinePassed(now);

  bool isOrganizer(String userId) => organizerId == userId;

  Bet? betOf(String userId) {
    for (final bet in bets) {
      if (bet.userId == userId) return bet;
    }
    return null;
  }

  Bet? get winnerBet {
    if (winnerBetId == null) return null;
    for (final bet in bets) {
      if (bet.id == winnerBetId) return bet;
    }
    return null;
  }

  /// Primeira frase da descrição, usada como subtítulo
  /// (ex.: "Equipe Azul × Equipe Laranja" ou "Quem vence a disputa?").
  String get summary {
    final firstLine = description.trim().split('\n').first.trim();
    final match = RegExp(r'^(.+?[.?!])(?=\s|$)').firstMatch(firstLine);
    var text = match?.group(1) ?? firstLine;
    if (text.endsWith('.')) text = text.substring(0, text.length - 1);
    return text;
  }

  Pool copyWith({
    PoolStatus? status,
    List<Bet>? bets,
    String? winnerBetId,
  }) {
    return Pool(
      id: id,
      title: title,
      description: description,
      deadline: deadline,
      organizerId: organizerId,
      organizerName: organizerName,
      createdAt: createdAt,
      status: status ?? this.status,
      bets: bets ?? this.bets,
      winnerBetId: winnerBetId ?? this.winnerBetId,
    );
  }
}
