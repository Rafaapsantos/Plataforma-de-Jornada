import 'package:flutter/foundation.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/shift_utils.dart';
import '../../../../core/utils/zone_time.dart';
import '../../../../data/repositories/journey_repository.dart';
import '../../../../domain/models/history_period.dart';
import '../../../../domain/models/app_exception.dart';
import '../../../../domain/models/shift.dart';
import '../../../../domain/models/shift_segment.dart';
import '../../../../enums/app_error.dart';
import '../../../../enums/history_range.dart';
import '../../../../enums/load_state.dart';
import '../../../../enums/shift_state.dart';

class HistoryViewModel extends ChangeNotifier {
  HistoryViewModel(this._journey, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final JourneyRepository _journey;
  final DateTime Function() _now;
  HistoryRange _range = HistoryRange.week;
  int _offset = 0;
  LoadState _state = LoadState.loading;
  AppError? _error;
  List<Shift> _shifts = const [];
  bool _disposed = false;
  int _requestId = 0;

  HistoryRange get range => _range;

  LoadState get state => _state;

  AppError? get error => _error;

  List<Shift> get shifts => _shifts;

  bool get canGoNext => _offset < 0;

  int get totalSeconds {
    return _shifts
        .where((shift) => shift.state != ShiftState.incomplete)
        .fold(0, (sum, shift) => sum + shift.workedSeconds);
  }

  DateTime get now => _now();

  String get totalText => ZoneTime.duration(totalSeconds);

  String period(String languageCode) {
    return Formatters.period(
      languageCode,
      HistoryPeriod(range: _range, from: from, to: to),
    );
  }

  String placeOf(Shift shift) {
    return ShiftUtils.timeZoneIds(shift).map(ZoneTime.city).join(' → ');
  }

  String totalOf(Shift shift) {
    return shift.state == ShiftState.incomplete
        ? '—'
        : ZoneTime.duration(shift.workedSeconds);
  }

  List<ShiftSegment> segmentsOf(Shift shift) {
    return ShiftUtils.segments(shift, now.toUtc());
  }

  int idleSecondsOf(Shift shift) {
    return shift.state == ShiftState.incomplete ? 4 * 3600 : 0;
  }

  DateTime get from {
    final now = _now();
    switch (_range) {
      case HistoryRange.week:
        final monday = DateTime(
          now.year,
          now.month,
          now.day - (now.weekday - 1),
        );
        return DateTime(monday.year, monday.month, monday.day + 7 * _offset);
      case HistoryRange.month:
        return DateTime(now.year, now.month + _offset, 1);
    }
  }

  DateTime get to {
    final start = from;
    return _range == HistoryRange.week
        ? DateTime(start.year, start.month, start.day + 6)
        : DateTime(start.year, start.month + 1, 0);
  }

  Future<void> setRange(HistoryRange range) {
    if (range == _range) return Future.value();
    _range = range;
    _offset = 0;
    return load();
  }

  Future<void> previous() {
    _offset--;
    return load();
  }

  Future<void> next() {
    if (!canGoNext) return Future.value();
    _offset++;
    return load();
  }

  Future<void> init() => load();

  Future<void> load() async {
    final id = ++_requestId;
    _state = LoadState.loading;
    notifyListeners();
    try {
      final result = await _journey.history(from, to);
      if (id != _requestId) return;
      _shifts = [...result]
        ..sort(
          (first, second) => second.startedAtUtc.compareTo(first.startedAtUtc),
        );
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

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
