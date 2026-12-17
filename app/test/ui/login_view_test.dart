import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:jornada/design_system/design_system.dart';
import 'package:jornada/domain/models/company.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/ui/core/view_models/preferences_view_model.dart';
import 'package:jornada/ui/core/view_models/session_view_model.dart';
import 'package:jornada/ui/features/auth/view_models/login_view_model.dart';
import 'package:jornada/ui/features/auth/views/login_view.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/app_error.dart';

void main() {
  tearDown(GetIt.I.reset);

  late MockAuthRepository auth;
  late MockCompanyRepository company;

  Future<void> pumpLogin(
    WidgetTester tester, {
    Size size = const Size(375, 780),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    auth = MockAuthRepository();
    company = MockCompanyRepository();
    when(
      () => company.current(),
    ).thenAnswer((_) async => const Company(name: 'Dungeons & Dragons Group'));
    GetIt.I.registerFactory(
      () {
        return LoginViewModel(
          SessionViewModel(auth),
          PreferencesViewModel(MockSettingsRepository()),
          company,
        );
      },
    );
    await tester.pumpWidget(
      testApp(
        LoginView(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('não envia com campos inválidos', (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.byType(DsButton));
    await tester.pump();

    expect(find.text('Informe um e-mail válido'), findsOneWidget);
    expect(find.text('Informe a senha'), findsOneWidget);
    verifyNever(() => auth.signIn(any(), any()));
  });

  testWidgets('mostra o snackbar quando a senha está errada', (tester) async {
    await pumpLogin(tester);
    when(
      () => auth.signIn(any(), any()),
    ).thenThrow(AppException(AppError.invalidCredentials));

    await tester.enterText(find.byType(TextFormField).first, 'a@b.com');
    await tester.enterText(find.byType(TextFormField).last, 'errada');
    await tester.tap(find.byType(DsButton));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('E-mail ou senha inválidos.'), findsOneWidget);
  });

  testWidgets('cabe na largura de desktop', (tester) async {
    await pumpLogin(tester, size: const Size(1280, 800));

    expect(tester.takeException(), isNull);
    expect(find.text('Sua jornada, em qualquer fuso.'), findsOneWidget);
  });

  testWidgets('mostra o nome da empresa vindo da API', (tester) async {
    await pumpLogin(tester);

    expect(find.text('Dungeons & Dragons Group'), findsOneWidget);
    expect(find.text('DD'), findsOneWidget);
  });
}
