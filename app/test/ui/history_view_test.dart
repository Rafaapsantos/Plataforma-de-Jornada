import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:jornada/core/utils/zone_time.dart';
import 'package:jornada/domain/models/shift.dart';
import 'package:jornada/ui/features/history/view_models/history_view_model.dart';
import 'package:jornada/ui/features/history/views/history_view.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/shift_state.dart';

void main() {
  tearDown(GetIt.I.reset);

  late MockJourneyRepository journey;

  setUpAll(() {
    registerFallbackValue(DateTime(2026));
    ZoneTime.ensureInitialized();
  });

  setUp(() => journey = MockJourneyRepository());

  Future<void> pumpHistory(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GetIt.I.registerFactory(
      () {
        return HistoryViewModel(
          journey,
          now: () => DateTime(2026, 12, 10, 12),
        );
      },
    );
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: HistoryView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  List<Shift> sample() {
    return [
      shift(
        [
          entry(EntryType.clockIn, DateTime.utc(2026, 12, 9, 8, 55)),
          entry(EntryType.clockOut, DateTime.utc(2026, 12, 9, 18, 3)),
        ],
        state: ShiftState.closed,
        workedSeconds: 8 * 3600 + 480,
        endedAtUtc: DateTime.utc(2026, 12, 9, 18, 3),
      ),
      shift([
        entry(EntryType.clockIn, DateTime.utc(2026, 12, 7, 9, 10)),
      ], state: ShiftState.incomplete),
    ];
  }

  for (final size in [const Size(375, 800), const Size(1280, 800)]) {
    testWidgets('lista as jornadas na largura ${size.width}', (tester) async {
      when(
        () => journey.history(any(), any()),
      ).thenAnswer((_) async => sample());

      await pumpHistory(tester, size);

      expect(tester.takeException(), isNull);
      expect(find.text('Completa'), findsOneWidget);
      expect(find.text('Incompleta'), findsOneWidget);
      expect(find.text('8h 08m'), findsWidgets);
      expect(find.text('08:55 – 18:03'), findsOneWidget);
    });
  }

  testWidgets('período vazio mostra o estado vazio', (tester) async {
    when(() => journey.history(any(), any())).thenAnswer((_) async => []);

    await pumpHistory(tester, const Size(375, 800));

    expect(find.text('Nenhuma jornada neste período'), findsOneWidget);
  });

  testWidgets('falha mostra erro e tentar de novo recarrega', (tester) async {
    var fail = true;
    when(() => journey.history(any(), any())).thenAnswer((_) async {
      if (fail) throw Exception('x');
      return sample();
    });
    await pumpHistory(tester, const Size(375, 800));
    expect(find.text('Tentar de novo'), findsOneWidget);

    fail = false;
    await tester.tap(find.text('Tentar de novo'));
    await tester.pumpAndSettle();

    expect(find.text('Completa'), findsOneWidget);
  });
}
