import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_config.dart';
import 'core/app_info.dart';
import 'core/app_scope.dart';
import 'factory/page_factory.dart';
import 'factory/repository_factory.dart';
import 'factory/viewmodel_factory.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final repositories = AppConfig.useHttp
      ? RepositoryFactory.http(baseUrl: AppConfig.apiBaseUrl)
      : RepositoryFactory.inMemory();
  final viewModels = ViewModelFactory(repositories);
  runApp(BolinApp(viewModels: viewModels));
}

class BolinApp extends StatelessWidget {
  final ViewModelFactory viewModels;

  const BolinApp({super.key, required this.viewModels});

  @override
  Widget build(BuildContext context) {
    return AppScope(
      viewModels: viewModels,
      child: MaterialApp(
        title: AppInfo.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: PageFactory.initial(),
      ),
    );
  }
}
