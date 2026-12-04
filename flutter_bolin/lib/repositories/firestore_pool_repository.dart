import 'package:bolin_core/bolin_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

/// [PoolRepository] com Cloud Firestore.
///
/// Estrutura: coleção `pools`, um documento por bolão. As apostas ficam
/// no mapa `bets`, com a chave = uid do apostador (uma aposta por usuário).
/// As regras de negócio são garantidas no servidor por `firestore.rules`;
/// as verificações aqui só antecipam mensagens amigáveis.
class FirestorePoolRepository implements PoolRepository {
  final FirebaseFirestore _db;

  FirestorePoolRepository(this._db);

  CollectionReference<Map<String, dynamic>> get _pools =>
      _db.collection('pools');

  @override
  Future<List<Pool>> fetchAll() {
    return _guard(() async {
      final snapshot = await _pools.orderBy('deadline').get();
      return snapshot.docs.map(_fromDoc).toList();
    });
  }

  @override
  Future<Pool> fetchById(String id) => _guard(() => _get(id));

  @override
  Future<Pool> create({
    required String title,
    required String description,
    required DateTime deadline,
    required AppUser organizer,
  }) {
    return _guard(() async {
      if (!deadline.isAfter(DateTime.now())) {
        throw AppException.validation('O prazo deve ser uma data futura.');
      }
      final ref = _pools.doc();
      await ref.set({
        'title': title.trim(),
        'description': description.trim(),
        'deadline': Timestamp.fromDate(deadline),
        'organizerId': organizer.id,
        'organizerName': organizer.name,
        'status': PoolStatus.open.name,
        'winnerBetId': null,
        'createdAt': FieldValue.serverTimestamp(),
        'bets': <String, dynamic>{},
      });
      return _get(ref.id);
    });
  }

  @override
  Future<Pool> placeBet({
    required String poolId,
    required AppUser user,
    required String prediction,
    required double amount,
  }) {
    return _guard(() async {
      // Cada usuário grava apenas a própria chave em `bets`, então a
      // atualização por caminho de campo é atômica e não conflita com
      // apostas simultâneas de outras pessoas.
      final pool = await _get(poolId);
      if (!pool.acceptsBets()) {
        throw AppException.validation(
          'As apostas deste bolão estão encerradas.',
        );
      }
      final existing = pool.betOf(user.id);
      await _pools.doc(poolId).update({
        'bets.${user.id}': {
          'userId': user.id,
          'userName': user.name,
          'prediction': prediction.trim(),
          'amount': amount,
          'createdAt': existing == null
              ? Timestamp.now()
              : Timestamp.fromDate(existing.createdAt),
        },
      });
      return _get(poolId);
    });
  }

  @override
  Future<Pool> close({
    required String poolId,
    required String requesterId,
    required String winnerBetId,
  }) {
    return _guard(() async {
      final pool = await _get(poolId);
      if (!pool.isOrganizer(requesterId)) {
        throw AppException.unauthorized(
          'Apenas o organizador pode encerrar o bolão.',
        );
      }
      if (pool.isClosed) {
        throw AppException.validation('Este bolão já foi encerrado.');
      }
      if (!pool.isDeadlinePassed()) {
        throw AppException.validation(
          'O bolão só pode ser encerrado após o prazo das apostas.',
        );
      }
      if (!pool.bets.any((b) => b.id == winnerBetId)) {
        throw AppException.validation('Aposta vencedora inválida.');
      }
      await _pools.doc(poolId).update({
        'status': PoolStatus.closed.name,
        'winnerBetId': winnerBetId,
      });
      return _get(poolId);
    });
  }

  // ------------------------------------------------------------ conversão

  Future<Pool> _get(String id) async {
    final snapshot = await _pools.doc(id).get();
    if (!snapshot.exists) throw AppException.notFound('Bolão não encontrado.');
    return _fromDoc(snapshot);
  }

  Pool _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final rawBets = Map<String, dynamic>.from(
      (data['bets'] as Map?) ?? const <String, dynamic>{},
    );

    final bets = rawBets.entries.map((entry) {
      final bet = Map<String, dynamic>.from(entry.value as Map);
      return Bet(
        id: entry.key,
        poolId: doc.id,
        userId: bet['userId'] as String? ?? entry.key,
        userName: bet['userName'] as String? ?? '',
        prediction: bet['prediction'] as String? ?? '',
        amount: (bet['amount'] as num? ?? 0).toDouble(),
        createdAt: _date(bet['createdAt']),
      );
    }).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    return Pool(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      deadline: _date(data['deadline']),
      organizerId: data['organizerId'] as String? ?? '',
      organizerName: data['organizerName'] as String? ?? '',
      status: PoolStatus.fromJson(data['status'] as String? ?? 'open'),
      winnerBetId: data['winnerBetId'] as String?,
      createdAt: _date(data['createdAt']),
      bets: bets,
    );
  }

  /// `serverTimestamp` pode chegar nulo até o servidor confirmar.
  DateTime _date(Object? value) =>
      value is Timestamp ? value.toDate() : DateTime.now();

  // -------------------------------------------------------------- erros

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on FirebaseException catch (e) {
      throw _map(e);
    }
  }

  AppException _map(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return AppException.validation(
          'Operação não permitida. Verifique o prazo do bolão e suas '
          'permissões.',
        );
      case 'unauthenticated':
        return AppException.unauthorized('Sessão expirada. Entre novamente.');
      case 'not-found':
        return AppException.notFound('Bolão não encontrado.');
      case 'unavailable':
        return AppException.noConnection();
      case 'deadline-exceeded':
        return AppException.timeout();
      default:
        return AppException.service();
    }
  }
}
