import 'package:flutter/foundation.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/utils/zone_time.dart';
import '../../../../data/repositories/adjustment_repository.dart';
import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/journey_repository.dart';
import '../../../../domain/models/adjustment_request.dart';
import '../../../../domain/models/app_exception.dart';
import '../../../../domain/models/shift.dart';
import '../../../../domain/models/time_entry.dart';
import '../../../../enums/app_error.dart';
import '../../../../enums/entry_type.dart';
import '../../../../enums/load_state.dart';

class NewAdjustmentViewModel extends ChangeNotifier {
  NewAdjustmentViewModel(
    this._journey,
    this._adjustments,
    this._auth, {
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  static const _lookbackDays = 31;
  final JourneyRepository _journey;
  final AdjustmentRepository _adjustments;
  final AuthRepository _auth;
  final DateTime Function() _now;
  LoadState _state = LoadState.loading;
  AppError? _error;
  List<Shift> _shifts = const [];
  Shift? _shift;
  TimeEntry? _entry;
  EntryType? _missingType;
  DateTime _date = DateTime(2000);
  int _hour = 9;
  int _minute = 0;
  String _reason = '';
  bool _submitting = false;
  bool _disposed = false;

  LoadState get state => _state;

  AppError? get error => _error;

  List<Shift> get shifts => _shifts;

  Shift? get shift => _shift;

  TimeEntry? get entry => _entry;

  EntryType? get missingType => _missingType;

  bool get isMissing => _missingType != null;

  DateTime get date => _date;

  int get hour => _hour;

  int get minute => _minute;

  bool get submitting => _submitting;

  DateTime get today => _now();

  String get timeZoneId {
    return _entry?.timeZoneId ??
        _shift?.entries.lastOrNull?.timeZoneId ??
        _auth.user?.timeZoneId ??
        'UTC';
  }

  String get timeLabel {
    return '${Formatters.clock(_hour, _minute)} · ${ZoneTime.city(timeZoneId)}';
  }

  List<EntryType> get missingTypes => EntryType.values;

  DateTime get firstDate {
    final now = _now();
    return DateTime(now.year, now.month, now.day - 62);
  }

  DateTime get lastDate => _now();

  DateTime get initialDate => _date.isAfter(lastDate) ? lastDate : _date;

  bool get hasTarget => _entry != null || _missingType != null;

  bool get canSubmit {
    return !_submitting &&
        _shift != null &&
        hasTarget &&
        Validators.isValidReason(_reason);
  }

  Future<void> init() => load();

  Future<void> load() async {
    _state = LoadState.loading;
    notifyListeners();
    try {
      final end = _now();
      final start = DateTime(end.year, end.month, end.day - _lookbackDays);
      final result = await _journey.history(start, end);
      _shifts = [...result]
        ..sort(
          (first, second) => second.startedAtUtc.compareTo(first.startedAtUtc),
        );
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

  void selectShift(Shift shift) {
    _shift = shift;
    _entry = null;
    _missingType = null;
    _date = shift.workDate;
    notifyListeners();
  }

  void selectEntry(TimeEntry entry) {
    _entry = entry;
    _missingType = null;
    final wall = ZoneTime.inZone(entry.occurredAtUtc, entry.timeZoneId);
    _date = DateTime(wall.year, wall.month, wall.day);
    _hour = wall.hour;
    _minute = wall.minute;
    notifyListeners();
  }

  void selectMissing(EntryType type) {
    _entry = null;
    _missingType = type;
    final shift = _shift;
    if (shift != null) _date = shift.workDate;
    notifyListeners();
  }

  void setDate(DateTime date) {
    _date = DateTime(date.year, date.month, date.day);
    notifyListeners();
  }

  void setTime(int hour, int minute) {
    _hour = hour;
    _minute = minute;
    notifyListeners();
  }

  void setReason(String reason) {
    _reason = reason;
    notifyListeners();
  }

  Future<AppError?> submit() async {
    final shift = _shift;
    if (!canSubmit || shift == null) return null;
    _submitting = true;
    notifyListeners();

    AppError? failure;
    try {
      await _adjustments.request(
        AdjustmentRequest(
          shiftId: shift.id,
          entryId: _entry?.id,
          type: _entry?.type ?? _missingType!,
          requestedAtUtc: ZoneTime.fromWall(
            DateTime(_date.year, _date.month, _date.day, _hour, _minute),
            timeZoneId,
          ),
          timeZoneId: timeZoneId,
          reason: _reason.trim(),
        ),
      );
    } on AppException catch (exception) {
      failure = exception.error;
    } catch (_) {
      failure = AppError.unexpected;
    }

    _submitting = false;
    if (!_disposed) notifyListeners();
    return failure;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
