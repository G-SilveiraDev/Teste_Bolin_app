import 'package:bolin_core/bolin_core.dart';

import 'api_client.dart';

/// [PoolRepository] que fala com o servidor do Bolin.
/// As regras (prazo, organizador, aposta única) são validadas no servidor.
class HttpPoolRepository implements PoolRepository {
  final ApiClient _api;

  HttpPoolRepository(this._api);

  String _poolPath(String id) => '/api/pools/${Uri.encodeComponent(id)}';

  Pool _pool(dynamic json) => Pool.fromJson(json as Map<String, dynamic>);

  @override
  Future<List<Pool>> fetchAll() async {
    final json = await _api.get('/api/pools') as List<dynamic>;
    return json.map(_pool).toList();
  }

  @override
  Future<Pool> fetchById(String id) async => _pool(await _api.get(_poolPath(id)));

  @override
  Future<Pool> create({
    required String title,
    required String description,
    required DateTime deadline,
    required AppUser organizer,
  }) async {
    // O organizador é definido pelo servidor a partir da sessão.
    return _pool(await _api.post('/api/pools', {
      'title': title.trim(),
      'description': description.trim(),
      'deadline': deadline.toUtc().toIso8601String(),
    }));
  }

  @override
  Future<Pool> placeBet({
    required String poolId,
    required AppUser user,
    required String prediction,
    required double amount,
  }) async {
    return _pool(await _api.post('${_poolPath(poolId)}/bets', {
      'prediction': prediction.trim(),
      'amount': amount,
    }));
  }

  @override
  Future<Pool> close({
    required String poolId,
    required String requesterId,
    required String winnerBetId,
  }) async {
    return _pool(await _api.post('${_poolPath(poolId)}/close', {
      'winnerBetId': winnerBetId,
    }));
  }
}
