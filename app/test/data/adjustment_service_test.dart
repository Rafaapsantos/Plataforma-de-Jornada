import 'package:jornada/domain/models/adjustment_request.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/data/repositories/adjustment_repository.dart';
import 'package:jornada/data/services/adjustment_service.dart';
import 'package:jornada/domain/models/app_exception.dart';

import 'journey_service_test.dart' show FakeAdapter;
import 'package:jornada/enums/adjustment_status.dart';
import 'package:jornada/enums/app_error.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/shift_state.dart';

const _adjustmentJson = {
  'id': 'a1',
  'userId': 'u2',
  'userName': 'João Mendes',
  'shiftId': 's1',
  'workDate': '2026-12-09',
  'timeEntryId': null,
  'type': 'ClockOut',
  'currentAtUtc': null,
  'currentTimeZoneId': null,
  'requestedAtUtc': '2026-12-09T17:00:00Z',
  'timeZoneId': 'Europe/Lisbon',
  'reason': 'Esqueci de registrar a saída',
  'status': 'Pending',
  'createdAtUtc': '2026-12-10T08:00:00Z',
  'decidedByName': null,
  'decidedAtUtc': null,
};

AdjustmentService serviceWith(FakeAdapter adapter) {
  return AdjustmentService(
    Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = adapter,
  );
}

void main() {
  test('pedido de registro esquecido não envia timeEntryId', () async {
    final adapter = FakeAdapter(200, _adjustmentJson);

    final result = await serviceWith(adapter).request(
      AdjustmentRequest(
        shiftId: 's1',
        entryId: null,
        type: EntryType.clockOut,
        requestedAtUtc: DateTime.utc(2026, 12, 9, 17),
        timeZoneId: 'Europe/Lisbon',
        reason: 'Esqueci de registrar a saída',
      ),
    );

    final body = adapter.last!.data as Map;
    expect(body.containsKey('timeEntryId'), isFalse);
    expect(body['type'], 'ClockOut');
    expect(body['requestedAtUtc'], '2026-12-09T17:00:00.000Z');
    expect(result.timeEntryId, isNull);
    expect(result.status, AdjustmentStatus.pending);
    expect(result.workDate, DateTime(2026, 12, 9));
  });

  test('decisão envia approve e lê o resultado', () async {
    final adapter = FakeAdapter(200, {
      ..._adjustmentJson,
      'status': 'Approved',
      'decidedByName': 'Marina Costa',
      'decidedAtUtc': '2026-12-10T09:00:00Z',
    });

    final result = await serviceWith(adapter).decide('a1', approve: true);

    expect(adapter.last!.path, '/adjustments/a1/decision');
    expect(adapter.last!.data, {'approve': true});
    expect(result.status, AdjustmentStatus.approved);
    expect(result.decidedAtUtc, DateTime.utc(2026, 12, 10, 9));
  });

  test('lê a equipe de hoje', () async {
    final adapter = FakeAdapter(200, [
      {
        'userId': 'u2',
        'name': 'João Mendes',
        'timeZoneId': 'Europe/Lisbon',
        'currentState': 'OnBreak',
        'workedSeconds': 3600,
        'lastType': 'BreakStart',
        'lastAtUtc': '2026-12-10T12:00:00Z',
        'lastTimeZoneId': 'Europe/Lisbon',
        'isLongShift': false,
        'pendingAdjustments': 2,
      },
      {
        'userId': 'u3',
        'name': 'Rafael Alves',
        'timeZoneId': 'America/Sao_Paulo',
        'currentState': null,
        'workedSeconds': 0,
        'lastType': null,
        'lastAtUtc': null,
        'lastTimeZoneId': null,
        'isLongShift': false,
        'pendingAdjustments': 0,
      },
    ]);

    final team = await serviceWith(adapter).team();

    expect(team.first.currentState, ShiftState.onBreak);
    expect(team.first.lastType, EntryType.breakStart);
    expect(team.first.pendingAdjustments, 2);
    expect(team.last.currentState, isNull);
    expect(team.last.lastAtUtc, isNull);
  });

  test('traduz o código de erro da API', () async {
    final adapter = FakeAdapter(409, {'code': 'duplicate_adjustment'});

    expect(
      AdjustmentRepository(serviceWith(adapter)).mine(),
      throwsA(
        isA<AppException>().having(
          (exception) => exception.error,
          'error',
          AppError.duplicateAdjustment,
        ),
      ),
    );
  });
}
