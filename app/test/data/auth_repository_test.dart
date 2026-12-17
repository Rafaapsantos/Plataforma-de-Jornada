import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/data/repositories/auth_repository.dart';
import 'package:jornada/data/services/auth_service.dart';
import 'package:jornada/data/services/token_storage.dart';
import 'package:jornada/domain/models/login_response.dart';
import 'package:jornada/domain/models/user.dart';
import 'package:mocktail/mocktail.dart';
import 'package:jornada/enums/user_role.dart';

class MockAuthService extends Mock implements AuthService {}

class FakeTokenStorage implements TokenStorage {
  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String value) async => token = value;

  @override
  Future<void> delete() async => token = null;
}

const user = User(
  id: '1',
  name: 'Marina Costa',
  email: 'marina@dndgroup.example',
  role: UserRole.manager,
  timeZoneId: 'Europe/Lisbon',
);

void main() {
  late MockAuthService service;
  late FakeTokenStorage tokens;
  late AuthRepository repository;

  setUp(() {
    service = MockAuthService();
    tokens = FakeTokenStorage();
    repository = AuthRepository(service, tokens);
    when(() => service.logout()).thenAnswer((_) async {});
  });

  test('entrar guarda o token e avisa quem escuta', () async {
    when(
      () => service.login(any(), any()),
    ).thenAnswer((_) async => const LoginResponse(token: 'abc', user: user));

    await repository.signIn(user.email, 'senha');

    expect(tokens.token, 'abc');
    expect(repository.user, user);
  });

  test('sair apaga o token', () async {
    tokens.token = 'abc';

    await repository.signOut();

    expect(tokens.token, isNull);
    expect(repository.user, isNull);
  });

  test('token recusado é apagado ao restaurar a sessão', () async {
    tokens.token = 'vencido';
    when(
      () => service.me(),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/me'),
        response: Response(
          requestOptions: RequestOptions(path: '/me'),
          statusCode: 401,
        ),
      ),
    );

    await repository.restoreSession();

    expect(tokens.token, isNull);
  });

  test('sem internet o token é mantido', () async {
    tokens.token = 'abc';
    when(() => service.me()).thenThrow(
      DioException.connectionError(
        requestOptions: RequestOptions(path: '/me'),
        reason: 'offline',
      ),
    );

    await repository.restoreSession();

    expect(tokens.token, 'abc');
    expect(repository.user, isNull);
  });
}
