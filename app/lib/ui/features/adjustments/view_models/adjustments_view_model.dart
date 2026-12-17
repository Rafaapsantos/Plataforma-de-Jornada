import 'package:flutter/foundation.dart';

import '../../../../data/repositories/adjustment_repository.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../domain/models/adjustment.dart';
import '../../../../domain/models/app_exception.dart';
import '../../../../enums/adjustment_scope.dart';
import '../../../../enums/adjustment_status.dart';
import '../../../../enums/app_error.dart';
import '../../../../enums/load_state.dart';
import '../../../../enums/user_role.dart';

class AdjustmentsViewModel extends ChangeNotifier {
  final AdjustmentRepository _adjustments;
  final AuthRepository _auth;
  AdjustmentScope _scope = AdjustmentScope.mine;
  LoadState _state = LoadState.loading;
  AppError? _error;
  List<Adjustment> _items = const [];
  String? _decidingId;
  bool _disposed = false;
  int _requestId = 0;

  AdjustmentsViewModel(this._adjustments, this._auth);

  bool get isManager => _auth.user?.role == UserRole.manager;

  AdjustmentScope get scope => _scope;

  bool get isReviewing => _scope == AdjustmentScope.review;

  bool get isDeciding => _decidingId != null;

  bool canDecide(Adjustment adjustment) {
    return isReviewing && adjustment.status == AdjustmentStatus.pending;
  }

  LoadState get state => _state;

  AppError? get error => _error;

  List<Adjustment> get items => _items;

  String? get decidingId => _decidingId;

  Future<void> setScope(AdjustmentScope scope) {
    if (scope == _scope) return Future.value();
    _scope = scope;
    return load();
  }

  Future<void> init() => load();

  Future<void> load() async {
    final id = ++_requestId;
    _state = LoadState.loading;
    notifyListeners();
    try {
      final result = _scope == AdjustmentScope.review
          ? await _adjustments.forReview()
          : await _adjustments.mine();
      if (id != _requestId) return;

      _items = [...result]
        ..sort((first, second) {
          final aPending = first.status == AdjustmentStatus.pending;
          if (aPending != (second.status == AdjustmentStatus.pending)) {
            return aPending ? -1 : 1;
          }
          return second.createdAtUtc.compareTo(first.createdAtUtc);
        });
      _error = null;
      _state = LoadState.ready;
    } on AppException catch (exception) {
      if (id != _requestId) return;
      _error = exception.error;
      _state = LoadState.error;
    } catch (_) {
      if (id != _requestId) return;
      _error = AppError.unexpected;
      _state = LoadState.error;
    }
    if (!_disposed) notifyListeners();
  }

  Future<AppError?> decide(
    Adjustment adjustment, {
    required bool approve,
  }) async {
    if (_decidingId != null) return null;
    _decidingId = adjustment.id;
    notifyListeners();

    AppError? failure;
    try {
      await _adjustments.decide(adjustment.id, approve: approve);
    } on AppException catch (exception) {
      failure = exception.error;
    } catch (_) {
      failure = AppError.unexpected;
    }

    _decidingId = null;
    if (_disposed) return failure;
    await load();
    return failure;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
