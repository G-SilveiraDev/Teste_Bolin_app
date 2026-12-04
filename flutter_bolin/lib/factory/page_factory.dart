import 'package:flutter/material.dart';

import 'package:bolin_core/bolin_core.dart';
import '../views/close_pool_view.dart';
import '../views/create_pool_view.dart';
import '../views/forgot_password_view.dart';
import '../views/login_view.dart';
import '../views/pool_details_view.dart';
import '../views/pools_view.dart';
import '../views/register_view.dart';

/// Cria as rotas e centraliza a navegação do aplicativo.
class PageFactory {
  PageFactory._();

  static Route<T> _route<T>(Widget page) =>
      MaterialPageRoute<T>(builder: (_) => page);

  static Widget initial() => const LoginView();

  static Future<void> toPools(BuildContext context) {
    return Navigator.of(context).pushAndRemoveUntil<void>(
      _route(const PoolsView()),
      (_) => false,
    );
  }

  static Future<void> toLogin(BuildContext context) {
    return Navigator.of(context).pushAndRemoveUntil<void>(
      _route(const LoginView()),
      (_) => false,
    );
  }

  static Future<void> toRegister(BuildContext context) =>
      Navigator.of(context).push<void>(_route(const RegisterView()));

  static Future<void> toForgotPassword(BuildContext context) =>
      Navigator.of(context).push<void>(_route(const ForgotPasswordView()));

  /// Retorna o bolão criado, se houver.
  static Future<Pool?> toCreatePool(BuildContext context) =>
      Navigator.of(context).push<Pool>(_route(const CreatePoolView()));

  static Future<void> toPoolDetails(BuildContext context, String poolId) =>
      Navigator.of(context).push<void>(_route(PoolDetailsView(poolId: poolId)));

  /// Retorna true se o bolão foi encerrado.
  static Future<bool?> toClosePool(BuildContext context, String poolId) =>
      Navigator.of(context).push<bool>(_route(ClosePoolView(poolId: poolId)));
}
