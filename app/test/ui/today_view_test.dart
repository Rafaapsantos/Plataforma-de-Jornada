import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:jornada/core/utils/zone_time.dart';
import 'package:jornada/design_system/design_system.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/domain/models/today_status.dart';
import 'package:jornada/ui/features/journey/view_models/today_view_model.dart';
import 'package:jornada/ui/features/journey/views/today_view.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/app_error.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/shift_state.dart';

void main() {
  tearDown(GetIt.I.reset);

  late MockAuthRepository auth;
  late MockJourneyRepository journey;

  setUpAll(() {
    registerFallbackValue(EntryType.clockIn);
    ZoneTime.ensureInitialized();
  });

  setUp(() {
    auth = MockAuthRepository();
    journey = MockJourneyRepository();
    when(() => auth.user).thenReturn(null);
    when(() => journey.history(any(), any())).thenAnswer((_) async => []);
  });

  Future<void> pumpToday(
    WidgetTester tester, {
    Size size = const Size(375, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GetIt.I.registerFactory(() => TodayViewModel(auth, journey));
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: TodayView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  final clockIn = entry(EntryType.clockIn, DateTime.utc(2026, 12, 10, 9));
  TodayStatus working() {
    return today(
      state: ShiftState.working,
      workedSeconds: 3600,
      actions: [EntryType.breakStart, EntryType.clockOut],
      shifts: [
        shift([clockIn], workedSeconds: 3600),
      ],
    );
  }

  testWidgets('sem jornada oferece só registrar entrada', (tester) async {
    when(() => journey.today()).thenAnswer((_) async => today());

    await pumpToday(tester);

    expect(find.text('Registrar entrada'), findsOneWidget);
    expect(find.text('Registrar saída'), findsNothing);
    expect(find.text('Nenhum registro hoje.'), findsOneWidget);
  });

  testWidgets('trabalhando mostra pausar, saída e a linha do tempo', (
    tester,
  ) async {
    when(() => journey.today()).thenAnswer((_) async => working());

    await pumpToday(tester);

    expect(find.text('Pausar'), findsOneWidget);
    expect(find.text('Registrar saída'), findsOneWidget);
    expect(find.text('Entrada'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
  });

  testWidgets('registrar entrada mostra o snackbar de sucesso', (tester) async {
    when(() => journey.today()).thenAnswer((_) async => today());
    when(
      () => journey.register(EntryType.clockIn),
    ).thenAnswer((_) async => working());
    await pumpToday(tester);

    await tester.tap(find.text('Registrar entrada'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Entrada registrada'), findsOneWidget);
    expect(find.text('Às 09:00, horário de Lisbon.'), findsOneWidget);
  });

  testWidgets('saída pede confirmação e cancelar não registra', (tester) async {
    when(() => journey.today()).thenAnswer((_) async => working());
    await pumpToday(tester);

    await tester.tap(find.text('Registrar saída'));
    await tester.pumpAndSettle();
    expect(find.text('Registrar saída?'), findsOneWidget);

    await tester.tap(find.text('Cancelar'));
    await tester.pumpAndSettle();

    verifyNever(() => journey.register(any()));
  });

  testWidgets('confirmar a saída registra', (tester) async {
    when(() => journey.today()).thenAnswer((_) async => working());
    when(
      () => journey.register(EntryType.clockOut),
    ).thenAnswer((_) async => today());
    await pumpToday(tester);

    await tester.tap(find.text('Registrar saída'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirmar'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    verify(() => journey.register(EntryType.clockOut)).called(1);
  });

  testWidgets('erro da API mostra o snackbar de erro', (tester) async {
    when(() => journey.today()).thenAnswer((_) async => today());
    when(
      () => journey.register(any()),
    ).thenThrow(AppException(AppError.network));
    await pumpToday(tester);

    await tester.tap(find.text('Registrar entrada'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Não foi possível registrar'), findsOneWidget);
    expect(find.text('Verifique sua conexão.'), findsOneWidget);
  });

  testWidgets('jornada longa pergunta e bloqueia até responder', (
    tester,
  ) async {
    final old = entry(
      EntryType.clockIn,
      DateTime.now().toUtc().subtract(const Duration(hours: 17)),
    );
    var answered = false;
    when(() => journey.today()).thenAnswer(
      (_) async {
        return answered
            ? today()
            : today(
                state: ShiftState.working,
                needsConfirmation: true,
                actions: [],
                shifts: [
                  shift([old], workedSeconds: 61200),
                ],
              );
      },
    );
    when(() => journey.forgotClockOut()).thenAnswer((_) async {
      answered = true;
      return today();
    });

    await pumpToday(tester);

    expect(find.text('Você ainda está trabalhando?'), findsOneWidget);
    expect(find.byType(DsDialog), findsNothing);

    await tester.tap(find.text('Não, esqueci a saída'));
    await tester.pumpAndSettle();

    verify(() => journey.forgotClockOut()).called(1);
    expect(find.text('Você ainda está trabalhando?'), findsNothing);
    expect(find.text('Registrar entrada'), findsOneWidget);
  });

  testWidgets('cabe na largura de desktop com duas colunas', (tester) async {
    when(() => journey.today()).thenAnswer((_) async => working());

    await pumpToday(tester, size: const Size(1280, 800));

    expect(tester.takeException(), isNull);
    expect(find.text('Linha do tempo'), findsOneWidget);
  });
}
