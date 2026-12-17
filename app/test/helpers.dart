import 'package:flutter/material.dart';
import 'package:jornada/data/repositories/adjustment_repository.dart';
import 'package:jornada/data/repositories/auth_repository.dart';
import 'package:jornada/data/repositories/company_repository.dart';
import 'package:jornada/data/repositories/journey_repository.dart';
import 'package:jornada/data/repositories/settings_repository.dart';
import 'package:jornada/design_system/design_system.dart';
import 'package:jornada/domain/models/adjustment.dart';
import 'package:jornada/domain/models/shift.dart';
import 'package:jornada/domain/models/team_member.dart';
import 'package:jornada/domain/models/time_entry.dart';
import 'package:jornada/domain/models/today_status.dart';
import 'package:jornada/domain/models/user.dart';
import 'package:jornada/l10n/app_localizations.dart';
import 'package:mocktail/mocktail.dart';
import 'package:jornada/enums/adjustment_status.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/shift_state.dart';
import 'package:jornada/enums/user_role.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockSettingsRepository extends Mock implements SettingsRepository {}

class MockCompanyRepository extends Mock implements CompanyRepository {}

Widget testApp(Widget home, {String language = 'pt'}) {
  return MaterialApp(
    theme: DsTheme.build(Brightness.light),
    locale: Locale(language),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    home: home,
  );
}

class MockJourneyRepository extends Mock implements JourneyRepository {}

TimeEntry entry(
  EntryType type,
  DateTime utc, {
  String zone = 'Europe/Lisbon',
}) {
  return TimeEntry(
    id: '${type.name}-${utc.toIso8601String()}',
    type: type,
    occurredAtUtc: utc,
    timeZoneId: zone,
  );
}

Shift shift(
  List<TimeEntry> entries, {
  ShiftState state = ShiftState.working,
  int workedSeconds = 0,
  bool isLongShift = false,
  DateTime? endedAtUtc,
}) {
  return Shift(
    id: 'shift-${entries.first.occurredAtUtc.toIso8601String()}',
    workDate: DateTime(
      entries.first.occurredAtUtc.year,
      entries.first.occurredAtUtc.month,
      entries.first.occurredAtUtc.day,
    ),
    state: state,
    startedAtUtc: entries.first.occurredAtUtc,
    endedAtUtc: endedAtUtc,
    workedSeconds: workedSeconds,
    isLongShift: isLongShift,
    entries: entries,
  );
}

TodayStatus today({
  ShiftState? state,
  List<EntryType> actions = const [EntryType.clockIn],
  bool needsConfirmation = false,
  int workedSeconds = 0,
  List<Shift> shifts = const [],
}) {
  return TodayStatus(
    currentState: state,
    allowedActions: actions,
    needsConfirmation: needsConfirmation,
    workedSeconds: workedSeconds,
    shifts: shifts,
  );
}

class MockAdjustmentRepository extends Mock implements AdjustmentRepository {}

User testUser({UserRole role = UserRole.employee}) {
  return User(
    id: 'u1',
    name: 'Marina Costa',
    email: 'marina@dndgroup.example',
    role: role,
    timeZoneId: 'Europe/Lisbon',
  );
}

Adjustment adjustment({
  String id = 'a1',
  AdjustmentStatus status = AdjustmentStatus.pending,
  String? entryId = 'e1',
  EntryType type = EntryType.clockIn,
  DateTime? createdAtUtc,
  String userName = 'João Mendes',
}) {
  return Adjustment(
    id: id,
    userId: 'u2',
    userName: userName,
    shiftId: 's1',
    workDate: DateTime(2026, 12, 9),
    timeEntryId: entryId,
    type: type,
    currentAtUtc: entryId == null ? null : DateTime.utc(2026, 12, 9, 9, 10),
    currentTimeZoneId: entryId == null ? null : 'Europe/Lisbon',
    requestedAtUtc: DateTime.utc(2026, 12, 9, 8, 30),
    timeZoneId: 'Europe/Lisbon',
    reason: 'Esqueci de bater o ponto',
    status: status,
    createdAtUtc: createdAtUtc ?? DateTime.utc(2026, 12, 10),
    decidedByName: status == AdjustmentStatus.pending ? null : 'Marina Costa',
    decidedAtUtc: null,
  );
}

TeamMember member({
  String name = 'João Mendes',
  ShiftState? state = ShiftState.working,
  int pending = 0,
}) {
  return TeamMember(
    userId: name,
    name: name,
    timeZoneId: 'Europe/Lisbon',
    currentState: state,
    workedSeconds: 7200,
    lastType: state == null ? null : EntryType.clockIn,
    lastAtUtc: state == null ? null : DateTime.utc(2026, 12, 10, 9),
    lastTimeZoneId: 'Europe/Lisbon',
    isLongShift: false,
    pendingAdjustments: pending,
  );
}
