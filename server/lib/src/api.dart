import 'package:bolin_core/bolin_core.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'http_utils.dart';
import 'sessions.dart';

/// API REST do Bolin. Reaproveita os repositórios em memória do bolin_core,
/// então as regras de negócio são as mesmas do app.
///
/// Rotas (todas JSON, prefixo /api):
///   GET  /health
///   POST /auth/signup            {name, email, password} -> {token, user}
///   POST /auth/login             {email, password}       -> {token, user}
///   POST /auth/logout            (autenticado)           -> 204
///   POST /auth/password-reset    {email}                 -> 204
///   GET  /auth/me                (autenticado)           -> user
///   GET  /pools                  (autenticado)           -> [pool]
///   GET  /pools/<id>             (autenticado)           -> pool
///   POST /pools                  {title, description, deadline}
///   POST /pools/<id>/bets        {prediction, amount}
///   POST /pools/<id>/close       {winnerBetId}
class BolinApi {
  final InMemoryAuthRepository auth;
  final InMemoryPoolRepository pools;
  final SessionStore sessions;

  /// Limites de proteção do ambiente de teste (dados ficam em memória).
  final int maxUsers;
  final int maxPools;

  BolinApi({
    required this.auth,
    required this.pools,
    SessionStore? sessions,
    this.maxUsers = 2000,
    this.maxPools = 1000,
  }) : sessions = sessions ?? SessionStore();

  factory BolinApi.inMemory({
    bool seedDemoData = true,
    DateTime Function()? clock,
  }) {
    final now = (clock ?? DateTime.now)();
    return BolinApi(
      auth: InMemoryAuthRepository(
        latency: Duration.zero,
        users: seedDemoData ? MockData.users : const [],
      ),
      pools: InMemoryPoolRepository(
        latency: Duration.zero,
        seed: seedDemoData ? MockData.pools(now) : const [],
        clock: clock,
      ),
    );
  }

  late final Router router = Router(
    notFound: (Request _) =>
        errorResponse(AppException.notFound('Rota não encontrada.')),
  )
    ..get('/api/health', _health)
    ..post('/api/auth/signup', _signUp)
    ..post('/api/auth/login', _signIn)
    ..post('/api/auth/logout', _signOut)
    ..post('/api/auth/password-reset', _passwordReset)
    ..get('/api/auth/me', _me)
    ..get('/api/pools', _listPools)
    ..post('/api/pools', _createPool)
    ..get('/api/pools/<id>', _getPool)
    ..post('/api/pools/<id>/bets', _placeBet)
    ..post('/api/pools/<id>/close', _closePool);

  // ---------------------------------------------------------------- auth

  Response _health(Request request) => jsonResponse({'status': 'ok'});

  Future<Response> _signUp(Request request) async {
    if (auth.userCount >= maxUsers) {
      throw AppException.service(
        'Limite de cadastros do ambiente de teste atingido.',
      );
    }
    final body = await readJsonObject(request);
    final name = requireString(body, 'name', maxLength: 60);
    final email = requireString(body, 'email', maxLength: 120);
    final password = requireString(body, 'password', maxLength: 128);
    ensureValid([
      Validators.name(name),
      Validators.email(email),
      Validators.password(password),
    ]);

    final user = await auth.signUp(
      name: name,
      email: email,
      password: password,
    );
    return _sessionResponse(user, status: 201);
  }

  Future<Response> _signIn(Request request) async {
    final body = await readJsonObject(request);
    final email = requireString(body, 'email', maxLength: 120);
    final password = requireString(body, 'password', maxLength: 128);
    ensureValid([Validators.email(email), Validators.password(password)]);

    final user = await auth.signIn(email: email, password: password);
    return _sessionResponse(user);
  }

  Response _signOut(Request request) {
    final token = bearerToken(request);
    if (token != null) sessions.revoke(token);
    return noContent();
  }

  Future<Response> _passwordReset(Request request) async {
    final body = await readJsonObject(request);
    final email = requireString(body, 'email', maxLength: 120);
    ensureValid([Validators.email(email)]);
    await auth.sendPasswordReset(email);
    return noContent();
  }

  Response _me(Request request) => jsonResponse(_requireUser(request).toJson());

  // --------------------------------------------------------------- pools

  Future<Response> _listPools(Request request) async {
    _requireUser(request);
    final list = await pools.fetchAll();
    return jsonResponse(list.map((p) => p.toJson()).toList());
  }

  Future<Response> _getPool(Request request, String id) async {
    _requireUser(request);
    return jsonResponse((await pools.fetchById(id)).toJson());
  }

  Future<Response> _createPool(Request request) async {
    final user = _requireUser(request);
    if (pools.poolCount >= maxPools) {
      throw AppException.service(
        'Limite de bolões do ambiente de teste atingido.',
      );
    }
    final body = await readJsonObject(request);
    final title = requireString(body, 'title', maxLength: 80);
    final description = requireString(body, 'description', maxLength: 500);
    final deadlineText = requireString(body, 'deadline', maxLength: 40);
    final deadline = DateTime.tryParse(deadlineText);
    ensureValid([
      Validators.required(title, 'o título do evento'),
      Validators.required(description, 'a descrição ou regras'),
      deadline == null ? 'Prazo inválido.' : null,
    ]);

    final pool = await pools.create(
      title: title,
      description: description,
      deadline: deadline!,
      organizer: user,
    );
    return jsonResponse(pool.toJson(), status: 201);
  }

  Future<Response> _placeBet(Request request, String id) async {
    final user = _requireUser(request);
    final body = await readJsonObject(request);
    final prediction = requireString(body, 'prediction', maxLength: 60);
    final amount = requireNumber(body, 'amount').toDouble();
    ensureValid([
      Validators.required(prediction, 'seu palpite'),
      amount <= 0 ? 'O valor deve ser maior que zero.' : null,
      amount > 100000 ? 'Valor acima do limite permitido.' : null,
    ]);

    final pool = await pools.placeBet(
      poolId: id,
      user: user,
      prediction: prediction,
      amount: amount,
    );
    return jsonResponse(pool.toJson());
  }

  Future<Response> _closePool(Request request, String id) async {
    final user = _requireUser(request);
    final body = await readJsonObject(request);
    final winnerBetId = requireString(body, 'winnerBetId', maxLength: 60);

    final pool = await pools.close(
      poolId: id,
      requesterId: user.id,
      winnerBetId: winnerBetId,
    );
    return jsonResponse(pool.toJson());
  }

  // ------------------------------------------------------------- helpers

  Response _sessionResponse(AppUser user, {int status = 200}) {
    return jsonResponse(
      {'token': sessions.create(user.id), 'user': user.toJson()},
      status: status,
    );
  }

  AppUser _requireUser(Request request) {
    final token = bearerToken(request);
    final userId = token == null ? null : sessions.userIdFor(token);
    final user = userId == null ? null : auth.userById(userId);
    if (user == null) {
      throw AppException.unauthorized('Sessão expirada. Entre novamente.');
    }
    return user;
  }
}
