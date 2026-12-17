import 'package:jornada/design_system/design_system.dart';
import 'package:jornada/enums/ds_bar_kind.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/domain/models/adjustment.dart';
import 'package:jornada/domain/models/company.dart';
import 'package:jornada/domain/models/login_response.dart';
import 'package:jornada/domain/models/team_member.dart';
import 'package:jornada/domain/models/today_status.dart';

void main() {
  test('DsBarSegment vai e volta do JSON', () {
    const segment = DsBarSegment(DsBarKind.onBreak, 900);

    expect(DsBarSegment.fromJson(segment.toJson()).toJson(), segment.toJson());
  });

  test('DsDialogAction vai e volta do JSON', () {
    const action = DsDialogAction('Confirmar', true);

    final copy = DsDialogAction<bool>.fromJson(action.toJson());

    expect(copy.toJson(), action.toJson());
  });

  test('jornada do dia faz o caminho de ida e volta', () {
    final json = {
      'currentState': 'OnBreak',
      'allowedActions': ['BreakEnd'],
      'needsConfirmation': false,
      'workedSeconds': 3600,
      'shifts': [
        {
          'id': 's1',
          'workDate': '2026-12-10',
          'state': 'OnBreak',
          'startedAtUtc': '2026-12-10T09:00:00.000Z',
          'endedAtUtc': null,
          'workedSeconds': 3600,
          'isLongShift': false,
          'entries': [
            {
              'id': 'e1',
              'type': 'ClockIn',
              'occurredAtUtc': '2026-12-10T09:00:00.000Z',
              'timeZoneId': 'Europe/Lisbon',
              'note': null,
            },
          ],
        },
      ],
    };

    expect(TodayStatus.fromJson(json).toJson(), json);
  });

  test('pedido de ajuste faz o caminho de ida e volta', () {
    final json = {
      'id': 'a1',
      'userId': 'u2',
      'userName': 'João Mendes',
      'shiftId': 's1',
      'workDate': '2026-12-09',
      'timeEntryId': null,
      'type': 'ClockOut',
      'currentAtUtc': null,
      'currentTimeZoneId': null,
      'requestedAtUtc': '2026-12-09T17:00:00.000Z',
      'timeZoneId': 'Europe/Lisbon',
      'reason': 'Esqueci',
      'status': 'Approved',
      'createdAtUtc': '2026-12-10T08:00:00.000Z',
      'decidedByName': 'Marina',
      'decidedAtUtc': '2026-12-10T09:00:00.000Z',
    };

    expect(Adjustment.fromJson(json).toJson(), json);
  });

  test('equipe e login faz o caminho de ida e volta', () {
    final member = {
      'userId': 'u2',
      'name': 'João Mendes',
      'timeZoneId': 'Europe/Lisbon',
      'currentState': 'Working',
      'workedSeconds': 60,
      'lastType': 'ClockIn',
      'lastAtUtc': '2026-12-10T09:00:00.000Z',
      'lastTimeZoneId': 'Europe/Lisbon',
      'isLongShift': false,
      'pendingAdjustments': 1,
    };
    final login = {
      'token': 'abc',
      'user': {
        'id': '1',
        'name': 'Marina Costa',
        'email': 'marina@dndgroup.example',
        'role': 'Manager',
        'timeZoneId': 'Europe/Lisbon',
      },
    };

    expect(TeamMember.fromJson(member).toJson(), member);
    expect(LoginResponse.fromJson(login).toJson(), login);
  });

  test('empresa vai e volta do JSON e gera as iniciais', () {
    final company = Company.fromJson({'name': 'Dungeons & Dragons Group'});

    expect(company.toJson(), {'name': 'Dungeons & Dragons Group'});
    expect(company.initials, 'DD');
    expect(const Company(name: 'Acme').initials, 'A');
  });
}
