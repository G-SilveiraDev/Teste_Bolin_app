import '../viewmodels/auth_view_model.dart';
import '../viewmodels/close_pool_view_model.dart';
import '../viewmodels/create_pool_view_model.dart';
import '../viewmodels/pool_details_view_model.dart';
import '../viewmodels/pools_view_model.dart';
import 'repository_factory.dart';

/// Ponto único de criação dos ViewModels com suas dependências.
/// As Views nunca instanciam repositórios diretamente.
class ViewModelFactory {
  final RepositoryFactory _repositories;
  final DateTime Function()? _clock;

  const ViewModelFactory._(this._repositories, this._clock);

  factory ViewModelFactory(
    RepositoryFactory repositories, {
    DateTime Function()? clock,
  }) {
    return ViewModelFactory._(repositories, clock);
  }

  AuthViewModel auth() => AuthViewModel(_repositories.auth);

  PoolsViewModel pools() => PoolsViewModel(
        _repositories.pools,
        _repositories.auth,
        clock: _clock,
      );

  CreatePoolViewModel createPool() => CreatePoolViewModel(
        _repositories.pools,
        _repositories.auth,
        clock: _clock,
      );

  PoolDetailsViewModel poolDetails(String poolId) => PoolDetailsViewModel(
        poolId,
        _repositories.pools,
        _repositories.auth,
        clock: _clock,
      );

  ClosePoolViewModel closePool(String poolId) => ClosePoolViewModel(
        poolId,
        _repositories.pools,
        _repositories.auth,
        clock: _clock,
      );
}
