import 'package:jornada/domain/models/adjustment_request.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/core/utils/zone_time.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/domain/models/shift.dart';
import 'package:jornada/ui/features/adjustments/view_models/new_adjustment_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/app_error.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/load_state.dart';
import 'package:jornada/enums/shift_state.dart';

void main() {
  late MockAdjustmentRepository adjustments;
  late MockJourneyRepository journey;
  late MockAuthRepository auth;
  late Shift sample;

  setUpAll(() {
    ZoneTime.ensureInitialized();
    registerFallbackValue(
      AdjustmentRequest(
        shiftId: '',
        entryId: null,
        type: EntryType.clockIn,
        requestedAtUtc: DateTime(2026),
        timeZoneId: 'UTC',
        reason: '',
      ),
    );
    registerFallbackValue(DateTime(2026));
  });

  setUp(() {
    adjustments = MockAdjustmentRepository();
    journey = MockJourneyRepository();
    auth = MockAuthRepository();
    when(() => auth.user).thenReturn(testUser());
    sample = shift(
      [
        entry(EntryType.clockIn, DateTime.utc(2026, 12, 9, 9, 10)),
        entry(EntryType.clockOut, DateTime.utc(2026, 12, 9, 17)),
      ],
      state: ShiftState.closed,
      endedAtUtc: DateTime.utc(2026, 12, 9, 17),
    );
    when(() => journey.history(any(), any())).thenAnswer((_) async => [sample]);
  });

  NewAdjustmentViewModel create() {
    return NewAdjustmentViewModel(
      journey,
      adjustments,
      auth,
      now: () => DateTime(2026, 12, 10, 12),
    );
  }

  test('busca as jornadas dos últimos 31 dias', () async {
    final viewModel = create();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.shifts, [sample]);
    verify(
      () => journey.history(DateTime(2026, 11, 9), DateTime(2026, 12, 10, 12)),
    ).called(1);
    viewModel.dispose();
  });

  test(
    'só envia com jornada, alvo e justificativa de 5 letras ou mais',
    () async {
      final viewModel = create();
      await viewModel.load();
      expect(viewModel.canSubmit, isFalse);

      viewModel.selectShift(sample);
      viewModel.setReason('Esqueci de registrar');
      expect(viewModel.canSubmit, isFalse);

      viewModel.selectEntry(sample.entries.first);
      expect(viewModel.canSubmit, isTrue);

      viewModel.setReason('  ok ');
      expect(viewModel.canSubmit, isFalse);
      viewModel.dispose();
    },
  );

  test(
    'corrigir um registro começa com o horário dele, no fuso dele',
    () async {
      final viewModel = create();
      await viewModel.load();
      viewModel.selectShift(sample);

      viewModel.selectEntry(sample.entries.first);

      expect((viewModel.hour, viewModel.minute), (9, 10));
      expect(viewModel.date, DateTime(2026, 12, 9));
      expect(viewModel.timeZoneId, 'Europe/Lisbon');
      expect(viewModel.isMissing, isFalse);
      viewModel.dispose();
    },
  );

  test('envia o horário de parede e o fuso do registro', () async {
    when(
      () {
        return adjustments.request(any());
      },
    ).thenAnswer((_) async => adjustment());
    final viewModel = create();
    await viewModel.load();
    viewModel.selectShift(sample);
    viewModel.selectEntry(sample.entries.first);
    viewModel.setTime(8, 30);
    viewModel.setReason('Cheguei mais cedo');

    final error = await viewModel.submit();

    expect(error, isNull);
    final sent =
        verify(() => adjustments.request(captureAny())).captured.single
            as AdjustmentRequest;
    expect(sent.shiftId, sample.id);
    expect(sent.entryId, sample.entries.first.id);
    expect(sent.type, EntryType.clockIn);
    expect(sent.requestedAtUtc, DateTime.utc(2026, 12, 9, 8, 30));
    expect(sent.timeZoneId, 'Europe/Lisbon');
    expect(sent.reason, 'Cheguei mais cedo');
    viewModel.dispose();
  });

  test('registro esquecido leva o tipo escolhido e nenhum registro', () async {
    when(
      () {
        return adjustments.request(any());
      },
    ).thenAnswer((_) async => adjustment(entryId: null));
    final viewModel = create();
    await viewModel.load();
    viewModel.selectShift(sample);
    viewModel.selectMissing(EntryType.breakStart);
    viewModel.setTime(12, 0);
    viewModel.setReason('Esqueci da pausa');

    await viewModel.submit();

    final sent =
        verify(() => adjustments.request(captureAny())).captured.single
            as AdjustmentRequest;
    expect(sent.shiftId, sample.id);
    expect(sent.entryId, null);
    expect(sent.type, EntryType.breakStart);
    expect(sent.requestedAtUtc, DateTime.utc(2026, 12, 9, 12));
    expect(sent.timeZoneId, 'Europe/Lisbon');
    expect(sent.reason, 'Esqueci da pausa');
    viewModel.dispose();
  });

  test('erro da API é devolvido e o formulário continua preenchido', () async {
    when(
      () {
        return adjustments.request(any());
      },
    ).thenThrow(AppException(AppError.noApprover));
    final viewModel = create();
    await viewModel.load();
    viewModel.selectShift(sample);
    viewModel.selectEntry(sample.entries.first);
    viewModel.setReason('Cheguei mais cedo');

    final error = await viewModel.submit();

    expect(error, AppError.noApprover);
    expect(viewModel.submitting, isFalse);
    expect(viewModel.canSubmit, isTrue);
    viewModel.dispose();
  });
}
