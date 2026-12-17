import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/core/utils/validators.dart';
import 'package:jornada/domain/models/company.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/ui/core/view_models/preferences_view_model.dart';
import 'package:jornada/ui/core/view_models/session_view_model.dart';
import 'package:jornada/ui/features/auth/view_models/login_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/app_error.dart';

void main() {
  late MockAuthRepository auth;
  late MockCompanyRepository company;
  late LoginViewModel viewModel;

  setUp(() {
    auth = MockAuthRepository();
    company = MockCompanyRepository();
    viewModel = LoginViewModel(
      SessionViewModel(auth),
      PreferencesViewModel(MockSettingsRepository()),
      company,
    );
  });

  test('carrega o nome da empresa', () async {
    when(
      () => company.current(),
    ).thenAnswer((_) async => const Company(name: 'Dungeons & Dragons Group'));

    await viewModel.init();

    expect(viewModel.company?.name, 'Dungeons & Dragons Group');
    expect(viewModel.company?.initials, 'DD');
  });

  test('sem resposta da API a empresa fica vazia e o login continua', () async {
    when(() => company.current()).thenThrow(AppException(AppError.network));

    await viewModel.init();

    expect(viewModel.company, isNull);
  });

  test('mostra carregando enquanto entra', () async {
    final pending = Completer<void>();
    when(() => auth.signIn(any(), any())).thenAnswer((_) => pending.future);

    final result = viewModel.signIn(' a@b.com ', 'senha');
    expect(viewModel.isLoading, isTrue);
    pending.complete();

    expect(await result, isNull);
    expect(viewModel.isLoading, isFalse);
    verify(() => auth.signIn('a@b.com', 'senha')).called(1);
  });

  test('devolve o erro de credenciais', () async {
    when(
      () => auth.signIn(any(), any()),
    ).thenThrow(AppException(AppError.invalidCredentials));

    expect(await viewModel.signIn('a@b.com', 'x'), AppError.invalidCredentials);
    expect(viewModel.isLoading, isFalse);
  });

  test('valida o formato do e-mail', () {
    expect(Validators.isValidEmail('a@b.com'), isTrue);
    expect(Validators.isValidEmail('marina@'), isFalse);
  });
}
