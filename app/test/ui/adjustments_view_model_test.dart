import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/domain/models/app_exception.dart';
import 'package:jornada/ui/features/adjustments/view_models/adjustments_view_model.dart';
import 'package:mocktail/mocktail.dart';

import '../helpers.dart';
import 'package:jornada/enums/adjustment_scope.dart';
import 'package:jornada/enums/adjustment_status.dart';
import 'package:jornada/enums/app_error.dart';
import 'package:jornada/enums/load_state.dart';
import 'package:jornada/enums/user_role.dart';

void main() {
  late MockAdjustmentRepository repository;
  late MockAuthRepository auth;

  setUp(() {
    repository = MockAdjustmentRepository();
    auth = MockAuthRepository();
    when(() => auth.user).thenReturn(testUser());
  });

  test('pendentes vêm primeiro, depois os mais novos', () async {
    when(() => repository.mine()).thenAnswer(
      (_) async {
        return [
          adjustment(
            id: 'old-approved',
            status: AdjustmentStatus.approved,
            createdAtUtc: DateTime.utc(2026, 12, 12),
          ),
          adjustment(
            id: 'old-pending',
            createdAtUtc: DateTime.utc(2026, 12, 1),
          ),
          adjustment(
            id: 'new-pending',
            createdAtUtc: DateTime.utc(2026, 12, 5),
          ),
        ];
      },
    );
    final viewModel = AdjustmentsViewModel(repository, auth);

    await viewModel.load();

    expect(viewModel.state, LoadState.ready);
    expect(viewModel.items.map((adjustment) => adjustment.id), [
      'new-pending',
      'old-pending',
      'old-approved',
    ]);
    viewModel.dispose();
  });

  test('só gestor tem a aba de revisão e ela busca outra lista', () async {
    when(() => auth.user).thenReturn(testUser(role: UserRole.manager));
    when(() => repository.mine()).thenAnswer((_) async => []);
    when(
      () => repository.forReview(),
    ).thenAnswer((_) async => [adjustment(id: 'r1')]);
    final viewModel = AdjustmentsViewModel(repository, auth);

    await viewModel.setScope(AdjustmentScope.review);

    expect(viewModel.isManager, isTrue);
    expect(viewModel.items.single.id, 'r1');
    verify(() => repository.forReview()).called(1);
    verifyNever(() => repository.mine());
    viewModel.dispose();
  });

  test('decidir recarrega a lista', () async {
    when(() => auth.user).thenReturn(testUser(role: UserRole.manager));
    when(() => repository.forReview()).thenAnswer((_) async => [adjustment()]);
    when(
      () => repository.decide('a1', approve: true),
    ).thenAnswer((_) async => adjustment(status: AdjustmentStatus.approved));
    final viewModel = AdjustmentsViewModel(repository, auth);
    await viewModel.setScope(AdjustmentScope.review);

    final error = await viewModel.decide(viewModel.items.single, approve: true);

    expect(error, isNull);
    verify(() => repository.decide('a1', approve: true)).called(1);
    verify(() => repository.forReview()).called(2);
    viewModel.dispose();
  });

  test('erro ao decidir é devolvido e a lista continua', () async {
    when(() => repository.mine()).thenAnswer((_) async => [adjustment()]);
    when(
      () => repository.decide(any(), approve: any(named: 'approve')),
    ).thenThrow(AppException(AppError.adjustmentAlreadyDecided));
    final viewModel = AdjustmentsViewModel(repository, auth);
    await viewModel.load();

    final error = await viewModel.decide(
      viewModel.items.single,
      approve: false,
    );

    expect(error, AppError.adjustmentAlreadyDecided);
    expect(viewModel.state, LoadState.ready);
    expect(viewModel.decidingId, isNull);
    viewModel.dispose();
  });

  test('falha ao carregar mostra o erro', () async {
    when(
      () => repository.mine(),
    ).thenThrow(AppException(AppError.network));
    final viewModel = AdjustmentsViewModel(repository, auth);

    await viewModel.load();

    expect(viewModel.state, LoadState.error);
    expect(viewModel.error, AppError.network);
    viewModel.dispose();
  });
}
