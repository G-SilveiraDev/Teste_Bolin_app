import '../models/app_user.dart';
import '../models/bet.dart';
import '../models/pool.dart';

/// Dados de demonstração baseados nos wireframes.
/// Login: rafael@bolao.com / 123456
class MockData {
  MockData._();

  static const rafael = AppUser(
    id: 'u1',
    name: 'Rafael Souza',
    email: 'rafael@bolao.com',
  );
  static const marina = AppUser(
    id: 'u2',
    name: 'Marina Costa',
    email: 'marina@bolao.com',
  );
  static const lucas = AppUser(
    id: 'u3',
    name: 'Lucas Almeida',
    email: 'lucas@bolao.com',
  );
  static const beatriz = AppUser(
    id: 'u4',
    name: 'Beatriz Lima',
    email: 'beatriz@bolao.com',
  );
  static const pedro = AppUser(
    id: 'u5',
    name: 'Pedro Rocha',
    email: 'pedro@bolao.com',
  );
  static const ana = AppUser(
    id: 'u6',
    name: 'Ana Martins',
    email: 'ana@bolao.com',
  );
  static const carla = AppUser(
    id: 'u7',
    name: 'Carla Dias',
    email: 'carla@bolao.com',
  );
  static const joao = AppUser(
    id: 'u8',
    name: 'João Pereira',
    email: 'joao@bolao.com',
  );

  static const List<AppUser> users = [
    rafael, marina, lucas, beatriz, pedro, ana, carla, joao,
  ];

  static List<Pool> pools(DateTime now) {
    DateTime at(int days, int hour) {
      final d = now.add(Duration(days: days));
      return DateTime(d.year, d.month, d.day, hour);
    }

    List<Bet> bets(String poolId, List<(AppUser, String, double)> data) {
      return [
        for (var i = 0; i < data.length; i++)
          Bet(
            id: '$poolId-b$i',
            poolId: poolId,
            userId: data[i].$1.id,
            userName: data[i].$1.name,
            prediction: data[i].$2,
            amount: data[i].$3,
            createdAt: now.subtract(Duration(days: 3, hours: i)),
          ),
      ];
    }

    return [
      // Prazo encerrado, Rafael é o organizador: fluxo "Encerrar Bolão".
      Pool(
        id: 'p1',
        title: 'Grande Final',
        description: 'Equipe Azul × Equipe Laranja. Acerte o resultado '
            'exato da disputa. O organizador confirma o vencedor após o '
            'resultado oficial.',
        deadline: now.subtract(const Duration(hours: 2)),
        organizerId: rafael.id,
        organizerName: rafael.name,
        createdAt: now.subtract(const Duration(days: 7)),
        bets: bets('p1', [
          (marina, 'Azul 2 × 1 Laranja', 50.0),
          (lucas, 'Azul 1 × 0 Laranja', 40.0),
          (beatriz, 'Azul 0 × 1 Laranja', 35.0),
          (rafael, 'Azul 2 × 0 Laranja', 25.0),
        ]),
      ),
      // Aberto, Rafael ainda não apostou: fluxo "Fazer aposta".
      Pool(
        id: 'p2',
        title: 'Prêmio da Música',
        description: 'Qual álbum vence a categoria principal? Palpite no '
            'grande vencedor da noite.',
        deadline: at(2, 18),
        organizerId: marina.id,
        organizerName: marina.name,
        createdAt: now.subtract(const Duration(days: 4)),
        bets: bets('p2', [
          (marina, 'Álbum Aurora', 50.0),
          (lucas, 'Álbum Maré', 45.0),
          (beatriz, 'Álbum Neon', 40.0),
          (pedro, 'Álbum Aurora', 40.0),
          (ana, 'Álbum Horizonte', 35.0),
          (carla, 'Álbum Maré', 30.0),
        ]),
      ),
      // Aberto, Rafael organiza e já apostou: edição de aposta.
      Pool(
        id: 'p3',
        title: 'Corrida de Kart do Grupo',
        description: 'Quem cruza a linha primeiro? Palpite no piloto '
            'vencedor da corrida.',
        deadline: at(9, 14),
        organizerId: rafael.id,
        organizerName: rafael.name,
        createdAt: now.subtract(const Duration(days: 2)),
        bets: bets('p3', [
          (rafael, 'Kart 7', 40.0),
          (marina, 'Kart 3', 40.0),
          (lucas, 'Kart 12', 40.0),
          (beatriz, 'Kart 7', 40.0),
          (pedro, 'Kart 5', 40.0),
          (ana, 'Kart 3', 40.0),
          (carla, 'Kart 9', 40.0),
          (joao, 'Kart 12', 40.0),
        ]),
      ),
      // Encerrado.
      Pool(
        id: 'p4',
        title: 'Bolão do Bebê',
        description: 'Qual será o peso do bebê ao nascer? Vence o palpite '
            'mais próximo.',
        deadline: now.subtract(const Duration(days: 12)),
        organizerId: lucas.id,
        organizerName: lucas.name,
        createdAt: now.subtract(const Duration(days: 20)),
        status: PoolStatus.closed,
        winnerBetId: 'p4-b1',
        bets: bets('p4', [
          (lucas, '3,1 kg', 30.0),
          (rafael, '3,4 kg', 30.0),
          (joao, '3,8 kg', 30.0),
        ]),
      ),
    ];
  }
}
