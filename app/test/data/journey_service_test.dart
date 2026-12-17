import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/data/repositories/auth_repository.dart';
import 'package:jornada/data/repositories/journey_repository.dart';
import 'package:jornada/data/services/auth_service.dart';
import 'package:jornada/data/services/time_zone_service.dart';
import 'package:jornada/data/services/token_storage.dart';
import 'package:jornada/data/services/journey_service.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/enums/app_error.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/shift_state.dart';

class FakeAdapter implements HttpClientAdapter {
  final int status;
  final Object body;
  RequestOptions? last;

  FakeAdapter(this.status, this.body);

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    last = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

const _todayJson = {
  'currentState': 'Working',
  'allowedActions': ['BreakStart', 'ClockOut'],
  'needsConfirmation': false,
  'workedSeconds': 3600,
  'shifts': [
    {
      'id': 'a',
      'workDate': '2026-12-10',
      'state': 'Working',
      'startedAtUtc': '2026-12-10T09:00:00Z',
      'endedAtUtc': null,
      'workedSeconds': 3600,
      'isLongShift': false,
      'entries': [
        {
          'id': 'e1',
          'type': 'ClockIn',
          'occurredAtUtc': '2026-12-10T09:00:00Z',
          'timeZoneId': 'Europe/Lisbon',
          'note': null,
        },
      ],
    },
  ],
};

JourneyService serviceWith(FakeAdapter adapter) {
  return JourneyService(
    Dio(BaseOptions(baseUrl: 'http://x'))..httpClientAdapter = adapter,
  );
}

JourneyRepository repositoryWith(FakeAdapter adapter) {
  return JourneyRepository(
    serviceWith(adapter),
    const TimeZoneService(),
    AuthRepository(AuthService(Dio()), const TokenStorage()),
  );
}

void main() {
  test('lê a situação do dia', () async {
    final adapter = FakeAdapter(200, _todayJson);

    final status = await serviceWith(adapter).today('Europe/Lisbon');

    expect(status.currentState, ShiftState.working);
    expect(status.allowedActions, [EntryType.breakStart, EntryType.clockOut]);
    expect(
      status.shifts.single.entries.single.occurredAtUtc,
      DateTime.utc(2026, 12, 10, 9),
    );
    expect(adapter.last!.queryParameters['timeZoneId'], 'Europe/Lisbon');
  });

  test('envia o tipo de registro e o fuso', () async {
    final adapter = FakeAdapter(200, _todayJson);

    await serviceWith(adapter).register(EntryType.breakStart, 'Europe/Lisbon');

    expect(adapter.last!.data, {
      'type': 'BreakStart',
      'timeZoneId': 'Europe/Lisbon',
    });
  });

  test('envia o período do histórico como data', () async {
    final adapter = FakeAdapter(200, <Object>[]);

    await serviceWith(
      adapter,
    ).history(DateTime(2026, 12, 7), DateTime(2026, 12, 13));

    expect(adapter.last!.queryParameters, {
      'from': '2026-12-07',
      'to': '2026-12-13',
    });
  });

  test('traduz o código da API em erro do app', () async {
    final adapter = FakeAdapter(409, {'code': 'invalid_sequence'});

    expect(
      repositoryWith(adapter).register(EntryType.clockOut),
      throwsA(
        isA<AppException>().having(
          (exception) => exception.error,
          'error',
          AppError.invalidSequence,
        ),
      ),
    );
  });

  test('código desconhecido vira erro inesperado', () async {
    final adapter = FakeAdapter(500, {'title': 'x'});

    expect(
      repositoryWith(adapter).today(),
      throwsA(
        isA<AppException>().having(
          (exception) => exception.error,
          'error',
          AppError.unexpected,
        ),
      ),
    );
  });
}
