import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../../../data/repositories/journey_repository.dart';
import '../../../../domain/models/app_exception.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/shift_utils.dart';
import '../../../../core/utils/zone_time.dart';
import '../../../../domain/models/shift.dart';
import '../../../../domain/models/shift_segment.dart';
import '../../../../domain/models/time_entry.dart';
import '../../../../domain/models/today_status.dart';
import '../../../../enums/app_error.dart';
import '../../../../enums/entry_type.dart';
import '../../../../enums/load_state.dart';
import '../../../../enums/shift_state.dart';

class TodayViewModel extends ChangeNotifier {
  TodayViewModel(this._auth, this._journey, {DateTime Function()? now})
    : _now = now ?? DateTime.now;
  static const weekReferenceHours = 40;
  static const _dayReferenceSeconds = 8 * 3600;
  final AuthRepository _auth;
  final JourneyRepository _journey;
  final DateTime Function() _now;
  LoadState _state = LoadState.loading;
  AppError? _loadError;
  TodayStatus? _status;
  int _weekSeconds = 0;
  DateTime _loadedAt = DateTime.now();
  bool _isBusy = false;
  bool _disposed = false;
  bool _askingLongShift = false;
  TimeEntry? _lastEntry;
  Timer? _ticker;
  static const weekReferenceSeconds = weekReferenceHours * 3600;

  LoadState get state => _state;

  AppError? get loadError => _loadError;

  TodayStatus? get status => _status;

  bool get isBusy => _isBusy;

  String get userName => Formatters.firstName(_auth.user?.name ?? '');

  DateTime get today => _now();

  TimeEntry? get lastEntry => _lastEntry;

  List<EntryType> get allowedActions => _status?.allowedActions ?? const [];

  bool get needsConfirmation => _status?.needsConfirmation ?? false;

  Shift? get openShift {
    final status = _status;
    return status == null ? null : ShiftUtils.openShift(status);
  }

  List<TimeEntry> get entries {
    final status = _status;
    return status == null ? const [] : ShiftUtils.entries(status);
  }

  int get _liveExtra {
    return _status?.currentState == ShiftState.working
        ? _now().difference(_loadedAt).inSeconds.clamp(0, 1 << 31)
        : 0;
  }

  int get workedSeconds => (_status?.workedSeconds ?? 0) + _liveExtra;

  int get weekSeconds => _weekSeconds + _liveExtra;

  int get dayReferenceSeconds => _dayReferenceSeconds;

  List<ShiftSegment> get segments {
    final now = _now().toUtc();
    return [
      for (final shift in _status?.shifts ?? const <Shift>[])
        ...ShiftUtils.segments(shift, now),
    ];
  }

  String get workedText => ZoneTime.duration(workedSeconds);

  String get weekText => ZoneTime.duration(weekSeconds);

  List<EntryType> get orderedActions {
    return [
      ...allowedActions.where((action) => action == EntryType.breakStart),
      ...allowedActions.where((action) => action != EntryType.breakStart),
    ];
  }

  String? get currentCity {
    final all = entries;
    return all.isEmpty ? null : ZoneTime.city(all.last.timeZoneId);
  }

  TimeEntry? get firstClockIn {
    return entries
        .where((entry) => entry.type == EntryType.clockIn)
        .firstOrNull;
  }

  String? get clockedInTime {
    final first = firstClockIn;
    return first == null
        ? null
        : ZoneTime.time(first.occurredAtUtc, first.timeZoneId);
  }

  int get dayIdleSeconds {
    final used = segments.fold<int>(0, (sum, segment) => sum + segment.seconds);
    return (dayReferenceSeconds - used).clamp(0, 1 << 31);
  }

  int get weekBarSeconds => weekSeconds.clamp(1, weekReferenceSeconds);

  int get weekIdleSeconds {
    return (weekReferenceSeconds - weekSeconds).clamp(0, weekReferenceSeconds);
  }

  ({String zone, DateTime startedAtUtc, int openSeconds}) get longShift {
    final shift = openShift;
    if (shift == null) {
      return (zone: 'UTC', startedAtUtc: today.toUtc(), openSeconds: 0);
    }
    return (
      zone: ShiftUtils.firstZone(shift),
      startedAtUtc: shift.startedAtUtc,
      openSeconds: today.toUtc().difference(shift.startedAtUtc).inSeconds,
    );
  }

  bool startLongShiftPrompt() {
    if (!needsConfirmation || _askingLongShift) return false;
    _askingLongShift = true;
    return true;
  }

  void cancelLongShiftPrompt() => _askingLongShift = false;

  Future<void> init() => load();

  Future<void> load() async {
    if (_status == null) {
      _state = LoadState.loading;
      notifyListeners();
    }
    try {
      final results = await Future.wait([
        _journey.today(),
        _weekShifts(),
      ]);
      _apply(results[0] as TodayStatus);
      _applyWeek(results[1] as List<Shift>?);
      _loadError = null;
      _state = LoadState.ready;
    } on AppException catch (exception) {
      _fail(exception.error);
    } catch (_) {
      _fail(AppError.unexpected);
    }
    _notify();
  }

  Future<List<Shift>?> _weekShifts() async {
    final now = _now();
    final monday = DateTime(now.year, now.month, now.day - (now.weekday - 1));
    try {
      return await _journey.history(
        monday,
        monday.add(const Duration(days: 6)),
      );
    } catch (_) {
      return null;
    }
  }

  void _applyWeek(List<Shift>? week) {
    if (week == null) return;
    _weekSeconds = week.fold(0, (sum, shift) => sum + shift.workedSeconds);
  }

  Future<void> _applyWithWeek(TodayStatus status) async {
    final week = await _weekShifts();
    _apply(status);
    _applyWeek(week);
  }

  void _fail(AppError error) {
    if (_status == null) {
      _loadError = error;
      _state = LoadState.error;
    }
  }

  Future<AppError?> register(EntryType type) {
    return _act(() async {
      final status = await _journey.register(type);
      await _applyWithWeek(status);
      final all = ShiftUtils.entries(status);
      _lastEntry = all.isEmpty
          ? null
          : all.lastWhere(
              (entry) => entry.type == type,
              orElse: () => all.last,
            );
    });
  }

  Future<AppError?> resolveLongShift({required bool stillWorking}) {
    return _act(() async {
      final status = stillWorking
          ? await _journey.continueWorking()
          : await _journey.forgotClockOut();
      await _applyWithWeek(status);
    }).whenComplete(() => _askingLongShift = false);
  }

  Future<AppError?> _act(Future<void> Function() action) async {
    if (_isBusy) return null;
    _isBusy = true;
    notifyListeners();
    try {
      await action();
      return null;
    } on AppException catch (exception) {
      await _refreshAfter(exception.error);
      return exception.error;
    } catch (_) {
      return AppError.unexpected;
    } finally {
      _isBusy = false;
      _notify();
    }
  }

  Future<void> _refreshAfter(AppError error) async {
    if (error == AppError.invalidSequence ||
        error == AppError.concurrentUpdate ||
        error == AppError.longShiftConfirmationRequired) {
      try {
        final status = await _journey.today();
        await _applyWithWeek(status);
      } catch (_) {}
    }
  }

  void _apply(TodayStatus status) {
    _status = status;
    _loadedAt = _now();
    _ticker ??= Timer.periodic(const Duration(seconds: 30), (_) => _notify());
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker?.cancel();
    super.dispose();
  }
}
