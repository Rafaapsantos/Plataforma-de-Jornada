import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/ui/features/journey/view_models/today_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/app_error.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/load_state.dart';
import 'package:jornada/enums/shift_state.dart';

void main() {
  late MockAuthRepository auth;
  late MockJourneyRepository journey;
  var now = DateTime(2026, 12, 10, 10);

  setUpAll(() => registerFallbackValue(EntryType.clockIn));

  setUp(() {
    now = DateTime(2026, 12, 10, 10);
    auth = MockAuthRepository();
    journey = MockJourneyRepository();
    when(() => journey.history(any(), any())).thenAnswer((_) async => []);
  });

  TodayViewModel create() => TodayViewModel(auth, journey, now: () => now);

  test('carrega a situação do dia', () async {
    when(() => journey.today()).thenAnswer((_) async => today());
    final viewModel = create();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.allowedActions, [EntryType.clockIn]);
    viewModel.dispose();
  });

  test('falha ao carregar mostra o erro e permite tentar de novo', () async {
    when(() => journey.today()).thenThrow(AppException(AppError.network));
    final viewModel = create();

    await viewModel.load();

    expect(viewModel.state, LoadState.error);
    expect(viewModel.loadError, AppError.network);
    viewModel.dispose();
  });

  test('falha no total da semana não derruba a tela', () async {
    when(() => journey.today()).thenAnswer((_) async => today());
    when(
      () => journey.history(any(), any()),
    ).thenThrow(AppException(AppError.network));
    final viewModel = create();

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    viewModel.dispose();
  });

  test('o tempo trabalhado anda enquanto a pessoa trabalha', () async {
    final clockIn = entry(EntryType.clockIn, DateTime.utc(2026, 12, 10, 9));
    when(() => journey.today()).thenAnswer(
      (_) async {
        return today(
          state: ShiftState.working,
          workedSeconds: 3600,
          actions: [EntryType.breakStart, EntryType.clockOut],
          shifts: [
            shift([clockIn], workedSeconds: 3600),
          ],
        );
      },
    );
    final viewModel = create();
    await viewModel.load();

    now = now.add(const Duration(minutes: 10));

    expect(viewModel.workedSeconds, 3600 + 600);
    viewModel.dispose();
  });

  test('em pausa o tempo não anda', () async {
    final clockIn = entry(EntryType.clockIn, DateTime.utc(2026, 12, 10, 9));
    when(() => journey.today()).thenAnswer(
      (_) async {
        return today(
          state: ShiftState.onBreak,
          workedSeconds: 3600,
          actions: [EntryType.breakEnd],
          shifts: [
            shift([clockIn], state: ShiftState.onBreak, workedSeconds: 3600),
          ],
        );
      },
    );
    final viewModel = create();
    await viewModel.load();

    now = now.add(const Duration(minutes: 10));

    expect(viewModel.workedSeconds, 3600);
    viewModel.dispose();
  });

  test('registrar devolve nulo e guarda o registro feito', () async {
    when(() => journey.today()).thenAnswer((_) async => today());
    final clockIn = entry(EntryType.clockIn, DateTime.utc(2026, 12, 10, 9));
    when(() => journey.register(EntryType.clockIn)).thenAnswer(
      (_) async {
        return today(
          state: ShiftState.working,
          actions: [EntryType.breakStart, EntryType.clockOut],
          shifts: [
            shift([clockIn]),
          ],
        );
      },
    );
    final viewModel = create();
    await viewModel.load();

    final error = await viewModel.register(EntryType.clockIn);

    expect(error, isNull);
    expect(viewModel.lastEntry?.type, EntryType.clockIn);
    expect(viewModel.allowedActions, [
      EntryType.breakStart,
      EntryType.clockOut,
    ]);
    viewModel.dispose();
  });

  test('registrar a saída atualiza o total da semana', () async {
    final clockIn = entry(EntryType.clockIn, DateTime.utc(2026, 12, 10, 9));
    var weekSeconds = 3600;
    when(() => journey.history(any(), any())).thenAnswer(
      (_) async {
        return [
          shift([clockIn], workedSeconds: weekSeconds),
        ];
      },
    );
    when(() => journey.today()).thenAnswer((_) async => today());
    when(() => journey.register(EntryType.clockOut)).thenAnswer((_) async {
      weekSeconds = 4380;
      return today();
    });
    final viewModel = create();
    await viewModel.load();

    await viewModel.register(EntryType.clockOut);

    expect(viewModel.weekSeconds, 4380);
    viewModel.dispose();
  });

  test('ordem inválida devolve o erro e atualiza a tela', () async {
    var calls = 0;
    when(() => journey.today()).thenAnswer(
      (_) async {
        return ++calls == 1
            ? today()
            : today(state: ShiftState.working, actions: [EntryType.clockOut]);
      },
    );
    when(
      () => journey.register(any()),
    ).thenThrow(AppException(AppError.invalidSequence));
    final viewModel = create();
    await viewModel.load();

    final error = await viewModel.register(EntryType.clockIn);

    expect(error, AppError.invalidSequence);
    expect(viewModel.allowedActions, [EntryType.clockOut]);
    viewModel.dispose();
  });

  test('clique duplo não envia dois pedidos', () async {
    when(() => journey.today()).thenAnswer((_) async => today());
    when(() => journey.register(any())).thenAnswer((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return today();
    });
    final viewModel = create();
    await viewModel.load();

    await Future.wait([
      viewModel.register(EntryType.clockIn),
      viewModel.register(EntryType.clockIn),
    ]);

    verify(() => journey.register(EntryType.clockIn)).called(1);
    viewModel.dispose();
  });

  test('jornada longa: continuar ou esqueci a saída', () async {
    when(
      () => journey.today(),
    ).thenAnswer((_) async => today(needsConfirmation: true));
    when(() => journey.continueWorking()).thenAnswer((_) async => today());
    final viewModel = create();
    await viewModel.load();
    expect(viewModel.needsConfirmation, isTrue);

    final error = await viewModel.resolveLongShift(stillWorking: true);

    expect(error, isNull);
    expect(viewModel.needsConfirmation, isFalse);
    verify(() => journey.continueWorking()).called(1);
    verifyNever(() => journey.forgotClockOut());
    viewModel.dispose();
  });
}
