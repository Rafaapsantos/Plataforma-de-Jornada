import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:jornada/core/utils/zone_time.dart';
import 'package:jornada/ui/features/adjustments/view_models/adjustments_view_model.dart';
import 'package:jornada/ui/features/adjustments/views/adjustments_view.dart';
import 'package:jornada/ui/features/team/view_models/team_view_model.dart';
import 'package:jornada/ui/features/team/views/team_view.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/adjustment_status.dart';
import 'package:jornada/enums/user_role.dart';

void main() {
  tearDown(GetIt.I.reset);

  late MockAdjustmentRepository repository;
  late MockAuthRepository auth;

  setUpAll(ZoneTime.ensureInitialized);

  setUp(() {
    repository = MockAdjustmentRepository();
    auth = MockAuthRepository();
  });

  Future<void> pumpAdjustments(WidgetTester tester, {Size? size}) async {
    tester.view.physicalSize = size ?? const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    GetIt.I.registerFactory(() => AdjustmentsViewModel(repository, auth));
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: AdjustmentsView(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('colaborador vê só os próprios pedidos, sem abas', (
    tester,
  ) async {
    when(() => auth.user).thenReturn(testUser());
    when(() => repository.mine()).thenAnswer(
      (_) async {
        return [
          adjustment(),
          adjustment(id: 'a2', status: AdjustmentStatus.approved),
        ];
      },
    );

    await pumpAdjustments(tester);

    expect(find.text('Pendente'), findsOneWidget);
    expect(find.text('Aprovado'), findsOneWidget);
    expect(find.text('Entrada: 09:10 → 08:30'), findsNWidgets(2));
    expect(find.text('Para revisar'), findsNothing);
    expect(find.text('Aprovar'), findsNothing);
  });

  testWidgets('lista vazia explica como pedir um ajuste', (tester) async {
    when(() => auth.user).thenReturn(testUser());
    when(() => repository.mine()).thenAnswer((_) async => []);

    await pumpAdjustments(tester, size: const Size(375, 800));

    expect(find.text('Nenhum pedido por aqui'), findsOneWidget);
  });

  testWidgets('gestor aprova um pedido da equipe e vê o aviso', (tester) async {
    when(() => auth.user).thenReturn(testUser(role: UserRole.manager));
    when(() => repository.mine()).thenAnswer((_) async => []);
    var decided = false;
    when(() => repository.forReview()).thenAnswer(
      (_) async {
        return [
          decided
              ? adjustment(status: AdjustmentStatus.approved)
              : adjustment(),
        ];
      },
    );
    when(() => repository.decide('a1', approve: true)).thenAnswer((_) async {
      decided = true;
      return adjustment(status: AdjustmentStatus.approved);
    });
    await pumpAdjustments(tester);

    await tester.tap(find.text('Para revisar'));
    await tester.pumpAndSettle();
    expect(find.textContaining('João Mendes'), findsOneWidget);
    await tester.tap(find.text('Aprovar'));
    await tester.pumpAndSettle();

    verify(() => repository.decide('a1', approve: true)).called(1);
    expect(find.text('Pedido aprovado'), findsOneWidget);
    expect(find.text('Aprovar'), findsNothing);
  });

  testWidgets('recusar chama a API com approve falso', (tester) async {
    when(() => auth.user).thenReturn(testUser(role: UserRole.manager));
    when(() => repository.mine()).thenAnswer((_) async => []);
    when(() => repository.forReview()).thenAnswer((_) async => [adjustment()]);
    when(
      () => repository.decide('a1', approve: false),
    ).thenAnswer((_) async => adjustment(status: AdjustmentStatus.rejected));
    await pumpAdjustments(tester, size: const Size(375, 800));

    await tester.tap(find.text('Para revisar'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recusar'));
    await tester.pumpAndSettle();

    verify(() => repository.decide('a1', approve: false)).called(1);
    expect(find.text('Pedido recusado'), findsOneWidget);
  });

  testWidgets('equipe mostra situação, horas e pedidos pendentes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => repository.team()).thenAnswer(
      (_) async {
        return [
          member(pending: 2),
          member(name: 'Rafael Alves', state: null),
        ];
      },
    );

    GetIt.I.registerFactory(() => TeamViewModel(repository));
    await tester.pumpWidget(
      testApp(
        Scaffold(
          body: TeamView(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('João Mendes'), findsOneWidget);
    expect(find.text('Trabalhando'), findsOneWidget);
    expect(find.text('Fora'), findsOneWidget);
    expect(find.text('Último: Entrada às 09:00 · Lisbon'), findsOneWidget);
    expect(find.text('Sem registros hoje'), findsOneWidget);
    expect(find.text('2 pedido(s) pendente(s)'), findsOneWidget);
    expect(find.text('2 pedido(s) esperando sua decisão'), findsOneWidget);
  });
}
