import '../core/app_exception.dart';
import '../models/app_user.dart';
import '../models/bet.dart';
import '../models/pool.dart';

abstract class PoolRepository {
  Future<List<Pool>> fetchAll();

  Future<Pool> fetchById(String id);

  Future<Pool> create({
    required String title,
    required String description,
    required DateTime deadline,
    required AppUser organizer,
  });

  /// Cria a aposta do usuário ou atualiza a existente (uma por usuário).
  Future<Pool> placeBet({
    required String poolId,
    required AppUser user,
    required String prediction,
    required double amount,
  });

  /// Define o vencedor e encerra o bolão. Ação irreversível.
  Future<Pool> close({
    required String poolId,
    required String requesterId,
    required String winnerBetId,
  });
}

/// Implementação em memória. As regras de negócio ficam aqui também
/// para simular a validação do servidor.
class InMemoryPoolRepository implements PoolRepository {
  final Duration latency;
  final DateTime Function() _clock;
  final Map<String, Pool> _pools;
  int _sequence = 1000;

  InMemoryPoolRepository._(this._pools, this.latency, this._clock);

  factory InMemoryPoolRepository({
    Duration latency = const Duration(milliseconds: 600),
    List<Pool> seed = const [],
    DateTime Function()? clock,
  }) {
    return InMemoryPoolRepository._(
      {for (final p in seed) p.id: p},
      latency,
      clock ?? DateTime.now,
    );
  }

  int get poolCount => _pools.length;

  Future<void> _delay() =>
      latency == Duration.zero ? Future<void>.value() : Future<void>.delayed(latency);

  String _nextId(String prefix) => '$prefix${_sequence++}';

  Pool _require(String id) {
    final pool = _pools[id];
    if (pool == null) throw AppException.notFound('Bolão não encontrado.');
    return pool;
  }

  @override
  Future<List<Pool>> fetchAll() async {
    await _delay();
    final list = _pools.values.toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    return list;
  }

  @override
  Future<Pool> fetchById(String id) async {
    await _delay();
    return _require(id);
  }

  @override
  Future<Pool> create({
    required String title,
    required String description,
    required DateTime deadline,
    required AppUser organizer,
  }) async {
    await _delay();
    if (!deadline.isAfter(_clock())) {
      throw AppException.validation('O prazo deve ser uma data futura.');
    }
    final pool = Pool(
      id: _nextId('p'),
      title: title.trim(),
      description: description.trim(),
      deadline: deadline,
      organizerId: organizer.id,
      organizerName: organizer.name,
      createdAt: _clock(),
    );
    _pools[pool.id] = pool;
    return pool;
  }

  @override
  Future<Pool> placeBet({
    required String poolId,
    required AppUser user,
    required String prediction,
    required double amount,
  }) async {
    await _delay();
    final pool = _require(poolId);
    if (!pool.acceptsBets(_clock())) {
      throw AppException.validation('As apostas deste bolão estão encerradas.');
    }
    if (amount <= 0) {
      throw AppException.validation('O valor deve ser maior que zero.');
    }

    final existing = pool.betOf(user.id);
    final bets = List<Bet>.of(pool.bets);
    if (existing != null) {
      final index = bets.indexOf(existing);
      bets[index] = existing.copyWith(
        prediction: prediction.trim(),
        amount: amount,
      );
    } else {
      bets.add(Bet(
        id: _nextId('b'),
        poolId: pool.id,
        userId: user.id,
        userName: user.name,
        prediction: prediction.trim(),
        amount: amount,
        createdAt: _clock(),
      ));
    }

    final updated = pool.copyWith(bets: bets);
    _pools[pool.id] = updated;
    return updated;
  }

  @override
  Future<Pool> close({
    required String poolId,
    required String requesterId,
    required String winnerBetId,
  }) async {
    await _delay();
    final pool = _require(poolId);
    if (!pool.isOrganizer(requesterId)) {
      throw AppException.unauthorized(
        'Apenas o organizador pode encerrar o bolão.',
      );
    }
    if (pool.isClosed) {
      throw AppException.validation('Este bolão já foi encerrado.');
    }
    if (!pool.isDeadlinePassed(_clock())) {
      throw AppException.validation(
        'O bolão só pode ser encerrado após o prazo das apostas.',
      );
    }
    if (!pool.bets.any((b) => b.id == winnerBetId)) {
      throw AppException.validation('Aposta vencedora inválida.');
    }

    final updated = pool.copyWith(
      status: PoolStatus.closed,
      winnerBetId: winnerBetId,
    );
    _pools[pool.id] = updated;
    return updated;
  }
}
