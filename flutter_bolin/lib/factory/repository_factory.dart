import 'package:bolin_core/bolin_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../repositories/api_client.dart';
import '../repositories/firebase_auth_repository.dart';
import '../repositories/firestore_pool_repository.dart';
import '../repositories/http_auth_repository.dart';
import '../repositories/http_pool_repository.dart';

/// Cria e mantém as instâncias dos repositórios do aplicativo.
class RepositoryFactory {
  final AuthRepository auth;
  final PoolRepository pools;

  const RepositoryFactory._({required this.auth, required this.pools});

  /// Repositórios em memória com os dados de demonstração (sem servidor).
  factory RepositoryFactory.inMemory({
    Duration latency = const Duration(milliseconds: 600),
    DateTime Function()? clock,
  }) {
    final now = (clock ?? DateTime.now)();
    return RepositoryFactory._(
      auth: InMemoryAuthRepository(
        latency: latency,
        users: MockData.users,
      ),
      pools: InMemoryPoolRepository(
        latency: latency,
        seed: MockData.pools(now),
        clock: clock,
      ),
    );
  }

  /// Firebase Authentication + Cloud Firestore.
  /// Exige `Firebase.initializeApp` antes (ver main.dart).
  factory RepositoryFactory.firebase() {
    return RepositoryFactory._(
      auth: FirebaseAuthRepository(FirebaseAuth.instance),
      pools: FirestorePoolRepository(FirebaseFirestore.instance),
    );
  }

  /// Repositórios que consomem a API do servidor Bolin.
  factory RepositoryFactory.http({required Uri baseUrl}) {
    final api = ApiClient(baseUrl: baseUrl);
    return RepositoryFactory._(
      auth: HttpAuthRepository(api),
      pools: HttpPoolRepository(api),
    );
  }

  /// Permite injetar implementações próprias (testes, outra API).
  factory RepositoryFactory.custom({
    required AuthRepository auth,
    required PoolRepository pools,
  }) {
    return RepositoryFactory._(auth: auth, pools: pools);
  }
}
