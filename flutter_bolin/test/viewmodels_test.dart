import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_bolin/factory/repository_factory.dart';
import 'package:flutter_bolin/factory/viewmodel_factory.dart';

void main() {
  final now = DateTime(2026, 11, 27, 20);
  late ViewModelFactory factory;

  setUp(() async {
    factory = ViewModelFactory(
      RepositoryFactory.inMemory(latency: Duration.zero, clock: () => now),
      clock: () => now,
    );
    final auth = factory.auth()
      ..setEmail('rafael@bolao.com')
      ..setPassword('123456');
    expect(await auth.signIn(), isTrue);
  });

  test('login inválido retorna erro', () async {
    final auth = factory.auth()
      ..setEmail('rafael@bolao.com')
      ..setPassword('errada');
    expect(await auth.signIn(), isFalse);
    expect(auth.formError, isNotNull);
  });

  test('apostar soma ao prêmio e editar não duplica', () async {
    final vm = factory.poolDetails('p2');
    await vm.load();
    expect(vm.pool!.totalPrize, 240);

    vm
      ..setPrediction('Álbum Aurora')
      ..setAmount('20,00');
    expect(await vm.placeBet(), isTrue);
    expect(vm.pool!.totalPrize, 260);

    vm.setAmount('30');
    expect(await vm.placeBet(), isTrue);
    expect(vm.pool!.participantsCount, 7);
    expect(vm.pool!.totalPrize, 270);
  });

  test('não aposta após o prazo', () async {
    final vm = factory.poolDetails('p1');
    await vm.load();
    expect(vm.acceptsBets, isFalse);
    expect(vm.canManage, isTrue);
  });

  test('organizador encerra bolão após o prazo', () async {
    final vm = factory.closePool('p1');
    await vm.load();
    expect(vm.blockedReason, isNull);
    expect(vm.canConfirm, isFalse);

    vm.select(vm.bets.first.id);
    expect(await vm.confirm(), isTrue);
    expect(vm.pool!.isClosed, isTrue);
    expect(vm.pool!.winnerBet?.userName, 'Marina Costa');
  });

  test('encerramento bloqueado antes do prazo', () async {
    final vm = factory.closePool('p3');
    await vm.load();
    expect(vm.blockedReason, isNotNull);
  });

  test('criar bolão valida campos', () async {
    final vm = factory.createPool();
    expect(await vm.submit(), isNull);
    expect(vm.titleError, isNotNull);

    vm
      ..setTitle('Rodada final')
      ..setDescription('Quem vence a final? Palpite exato leva.')
      ..setDeadline(now.add(const Duration(days: 1)));
    final pool = await vm.submit();
    expect(pool, isNotNull);
    expect(pool!.summary, 'Quem vence a final?');
  });
}
