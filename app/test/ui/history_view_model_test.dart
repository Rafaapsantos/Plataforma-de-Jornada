import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/ui/features/history/view_models/history_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/app_error.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/history_range.dart';
import 'package:jornada/enums/load_state.dart';
import 'package:jornada/enums/shift_state.dart';

void main() {
  late MockJourneyRepository journey;

  final now = DateTime(2026, 12, 10, 12);

  setUp(() {
    journey = MockJourneyRepository();
    when(() => journey.history(any(), any())).thenAnswer((_) async => []);
  });

  HistoryViewModel create() => HistoryViewModel(journey, now: () => now);

  setUpAll(() => registerFallbackValue(DateTime(2026)));

  test('a semana vai de segunda a domingo', () async {
    final viewModel = create();
    await viewModel.load();

    expect(viewModel.from, DateTime(2026, 12, 7));
    expect(viewModel.to, DateTime(2026, 12, 13));
    verify(
      () => journey.history(DateTime(2026, 12, 7), DateTime(2026, 12, 13)),
    ).called(1);
    viewModel.dispose();
  });

  test('o mês vai do dia 1 ao último dia', () async {
    final viewModel = create();
    await viewModel.setRange(HistoryRange.month);

    expect(viewModel.from, DateTime(2026, 12, 1));
    expect(viewModel.to, DateTime(2026, 12, 31));
    viewModel.dispose();
  });

  test('navega para o período anterior e não passa do atual', () async {
    final viewModel = create();
    await viewModel.load();
    expect(viewModel.canGoNext, isFalse);

    await viewModel.previous();

    expect(viewModel.from, DateTime(2026, 11, 30));
    expect(viewModel.canGoNext, isTrue);

    await viewModel.next();
    expect(viewModel.from, DateTime(2026, 12, 7));
    viewModel.dispose();
  });

  test(
    'mostra os mais recentes primeiro e soma só jornadas completas',
    () async {
      final monday = entry(EntryType.clockIn, DateTime.utc(2026, 12, 7, 9));
      final tuesday = entry(EntryType.clockIn, DateTime.utc(2026, 12, 8, 9));
      final wednesday = entry(EntryType.clockIn, DateTime.utc(2026, 12, 9, 9));
      when(() => journey.history(any(), any())).thenAnswer(
        (_) async {
          return [
            shift([monday], state: ShiftState.incomplete, workedSeconds: 99999),
            shift([wednesday], state: ShiftState.closed, workedSeconds: 3600),
            shift([tuesday], state: ShiftState.closed, workedSeconds: 7200),
          ];
        },
      );
      final viewModel = create();

      await viewModel.load();

      expect(viewModel.shifts.first.startedAtUtc, DateTime.utc(2026, 12, 9, 9));
      expect(viewModel.totalSeconds, 10800);
      viewModel.dispose();
    },
  );

  test('erro ao carregar vira estado de erro', () async {
    when(
      () => journey.history(any(), any()),
    ).thenThrow(AppException(AppError.network));
    final viewModel = create();

    await viewModel.load();

    expect(viewModel.state, LoadState.error);
    expect(viewModel.error, AppError.network);
    viewModel.dispose();
  });
}
