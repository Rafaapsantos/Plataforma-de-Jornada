import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/core/utils/zone_time.dart';

void main() {
  setUpAll(ZoneTime.ensureInitialized);

  test('horário de parede vira UTC conforme o fuso e a época do ano', () {
    expect(
      ZoneTime.fromWall(DateTime(2026, 12, 9, 8, 30), 'Europe/Lisbon'),
      DateTime.utc(2026, 12, 9, 8, 30),
    );
    expect(
      ZoneTime.fromWall(DateTime(2026, 7, 9, 8, 30), 'Europe/Lisbon'),
      DateTime.utc(2026, 7, 9, 7, 30),
    );
    expect(
      ZoneTime.fromWall(DateTime(2026, 12, 9, 8, 30), 'America/Sao_Paulo'),
      DateTime.utc(2026, 12, 9, 11, 30),
    );
  });

  test('ida e volta mantém o mesmo horário', () {
    final utc = ZoneTime.fromWall(
      DateTime(2026, 12, 9, 17, 45),
      'America/Sao_Paulo',
    );
    final wall = ZoneTime.inZone(utc, 'America/Sao_Paulo');
    expect((wall.hour, wall.minute), (17, 45));
  });
}
