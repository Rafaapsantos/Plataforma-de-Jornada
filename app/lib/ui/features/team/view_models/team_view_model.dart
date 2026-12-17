import 'package:flutter/foundation.dart';

import '../../../../data/repositories/adjustment_repository.dart';
import '../../../../domain/models/team_member.dart';
import '../../../../domain/models/app_exception.dart';
import '../../../../enums/app_error.dart';
import '../../../../enums/load_state.dart';

class TeamViewModel extends ChangeNotifier {
  TeamViewModel(this._adjustments);

  final AdjustmentRepository _adjustments;
  LoadState _state = LoadState.loading;
  AppError? _error;
  List<TeamMember> _members = const [];
  bool _disposed = false;

  LoadState get state => _state;

  AppError? get error => _error;

  List<TeamMember> get members => _members;

  bool get showPendingSummary => _state == LoadState.ready && pendingTotal > 0;

  int get pendingTotal =>
      _members.fold(0, (total, member) => total + member.pendingAdjustments);

  Future<void> init() => load();

  Future<void> load() async {
    _state = LoadState.loading;
    notifyListeners();
    try {
      _members = await _adjustments.team();
      _error = null;
      _state = LoadState.ready;
    } on AppException catch (exception) {
      _error = exception.error;
      _state = LoadState.error;
    } catch (_) {
      _error = AppError.unexpected;
      _state = LoadState.error;
    }
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
