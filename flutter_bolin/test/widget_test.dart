import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_bolin/factory/repository_factory.dart';
import 'package:flutter_bolin/factory/viewmodel_factory.dart';
import 'package:flutter_bolin/main.dart';

void main() {
  testWidgets('abre na tela de login', (tester) async {
    final viewModels = ViewModelFactory(
      RepositoryFactory.inMemory(latency: Duration.zero),
    );
    await tester.pumpWidget(BolinApp(viewModels: viewModels));
    await tester.pumpAndSettle();

    expect(find.text('Bem-vindo de volta'), findsOneWidget);
    expect(find.text('Entrar'), findsOneWidget);
  });
}
