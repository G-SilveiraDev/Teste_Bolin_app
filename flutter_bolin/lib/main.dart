import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/app_config.dart';
import 'core/app_info.dart';
import 'core/app_scope.dart';
import 'factory/page_factory.dart';
import 'factory/repository_factory.dart';
import 'factory/viewmodel_factory.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repositories = await _createRepositories();
  runApp(BolinApp(viewModels: ViewModelFactory(repositories)));
}

Future<RepositoryFactory> _createRepositories() async {
  if (AppConfig.useFirebase) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    return RepositoryFactory.firebase();
  }
  if (AppConfig.useHttp) {
    return RepositoryFactory.http(baseUrl: AppConfig.apiBaseUrl);
  }
  return RepositoryFactory.inMemory();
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
