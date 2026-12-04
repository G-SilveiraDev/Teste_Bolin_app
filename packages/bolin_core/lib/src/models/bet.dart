import '../core/formatters.dart';

class Bet {
  final String id;
  final String poolId;
  final String userId;
  final String userName;
  final String prediction;
  final double amount;
  final DateTime createdAt;

  const Bet({
    required this.id,
    required this.poolId,
    required this.userId,
    required this.userName,
    required this.prediction,
    required this.amount,
    required this.createdAt,
  });

  factory Bet.fromJson(Map<String, dynamic> json) {
    return Bet(
      id: json['id'] as String,
      poolId: json['poolId'] as String,
      userId: json['userId'] as String,
      userName: json['userName'] as String,
      prediction: json['prediction'] as String,
      amount: (json['amount'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String).toLocal(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'poolId': poolId,
        'userId': userId,
        'userName': userName,
        'prediction': prediction,
        'amount': amount,
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  String get userInitials => Formatters.initials(userName);

  Bet copyWith({String? prediction, double? amount}) {
    return Bet(
      id: id,
      poolId: poolId,
      userId: userId,
      userName: userName,
      prediction: prediction ?? this.prediction,
      amount: amount ?? this.amount,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) => other is Bet && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
