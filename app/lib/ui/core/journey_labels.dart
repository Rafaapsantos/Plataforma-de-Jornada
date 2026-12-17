import 'package:flutter/material.dart';

import '../../core/utils/shift_utils.dart';
import '../../core/utils/zone_time.dart';
import '../../design_system/design_system.dart';
import '../../domain/models/adjustment.dart';
import '../../domain/models/shift.dart';
import '../../domain/models/team_member.dart';
import '../../l10n/app_localizations.dart';
import '../../enums/adjustment_status.dart';
import '../../enums/app_error.dart';
import '../../enums/ds_bar_kind.dart';
import '../../enums/ds_chip_kind.dart';
import '../../enums/entry_type.dart';
import '../../enums/segment_kind.dart';
import '../../enums/shift_state.dart';

({String label, DsChipKind kind}) shiftStatus(
  AppLocalizations localizations,
  Shift shift,
) {
  switch (shift.state) {
    case ShiftState.working:
      return shift.isLongShift
          ? (label: localizations.statusLongShift, kind: DsChipKind.info)
          : (label: localizations.statusWorking, kind: DsChipKind.working);
    case ShiftState.onBreak:
      return (label: localizations.statusOnBreak, kind: DsChipKind.onBreak);
    case ShiftState.incomplete:
      return (label: localizations.statusIncomplete, kind: DsChipKind.danger);
    case ShiftState.closed:
      return ShiftUtils.timeZoneIds(shift).length > 1
          ? (label: localizations.statusTravel, kind: DsChipKind.info)
          : (label: localizations.statusClosed, kind: DsChipKind.off);
  }
}

String entryLabel(AppLocalizations localizations, EntryType type) {
  return switch (type) {
    EntryType.clockIn => localizations.entryClockIn,
    EntryType.breakStart => localizations.entryBreakStart,
    EntryType.breakEnd => localizations.entryBreakEnd,
    EntryType.clockOut => localizations.entryClockOut,
  };
}

String actionLabel(AppLocalizations localizations, EntryType type) {
  return switch (type) {
    EntryType.clockIn => localizations.actionClockIn,
    EntryType.breakStart => localizations.actionBreakStart,
    EntryType.breakEnd => localizations.actionBreakEnd,
    EntryType.clockOut => localizations.actionClockOut,
  };
}

String recordedLabel(AppLocalizations localizations, EntryType type) {
  return switch (type) {
    EntryType.clockIn => localizations.recordedClockIn,
    EntryType.breakStart => localizations.recordedBreakStart,
    EntryType.breakEnd => localizations.recordedBreakEnd,
    EntryType.clockOut => localizations.recordedClockOut,
  };
}

IconData entryIcon(EntryType type) {
  return switch (type) {
    EntryType.clockIn => Icons.login,
    EntryType.breakStart => Icons.pause,
    EntryType.breakEnd => Icons.play_arrow,
    EntryType.clockOut => Icons.logout,
  };
}

Color entryColor(DsColors colors, EntryType type) {
  return switch (type) {
    EntryType.breakStart => colors.breakTime,
    EntryType.clockOut => colors.off,
    _ => colors.working,
  };
}

IconData actionIcon(EntryType type) => entryIcon(type);

DsBarKind barKind(SegmentKind kind) {
  return switch (kind) {
    SegmentKind.working => DsBarKind.working,
    SegmentKind.onBreak => DsBarKind.onBreak,
  };
}

String errorMessage(AppLocalizations localizations, AppError error) {
  return switch (error) {
    AppError.network => localizations.networkError,
    AppError.invalidCredentials => localizations.invalidCredentials,
    AppError.tooManyAttempts => localizations.tooManyAttempts,
    AppError.invalidSequence => localizations.invalidSequence,
    AppError.concurrentUpdate => localizations.concurrentUpdate,
    AppError.longShiftConfirmationRequired => localizations.longShiftRequired,
    AppError.invalidAdjustment => localizations.invalidAdjustment,
    AppError.noApprover => localizations.noApprover,
    AppError.duplicateAdjustment => localizations.duplicateAdjustment,
    AppError.adjustmentNotAllowed => localizations.adjustmentNotAllowed,
    AppError.adjustmentAlreadyDecided => localizations.adjustmentAlreadyDecided,
    AppError.adjustmentNotFound => localizations.adjustmentNotFound,
    _ => localizations.unexpectedError,
  };
}

({String label, DsChipKind kind}) adjustmentStatus(
  AppLocalizations localizations,
  AdjustmentStatus status,
) {
  return switch (status) {
    AdjustmentStatus.pending => (
      label: localizations.statusPending,
      kind: DsChipKind.info,
    ),
    AdjustmentStatus.approved => (
      label: localizations.statusApproved,
      kind: DsChipKind.working,
    ),
    AdjustmentStatus.rejected => (
      label: localizations.statusRejected,
      kind: DsChipKind.danger,
    ),
  };
}

({String label, DsChipKind kind}) memberStatus(
  AppLocalizations localizations,
  TeamMember member,
) {
  return switch (member.currentState) {
    ShiftState.working when member.isLongShift => (
      label: localizations.statusLongShift,
      kind: DsChipKind.info,
    ),
    ShiftState.working => (
      label: localizations.statusWorking,
      kind: DsChipKind.working,
    ),
    ShiftState.onBreak => (
      label: localizations.statusOnBreak,
      kind: DsChipKind.onBreak,
    ),
    _ => (label: localizations.statusOff, kind: DsChipKind.off),
  };
}

String memberLastRecord(AppLocalizations localizations, TeamMember member) {
  final type = member.lastType;
  final at = member.lastAtUtc;
  if (type == null || at == null) return localizations.noRecordToday;
  final zone = member.lastTimeZoneId ?? member.timeZoneId;
  return localizations.lastRecord(
    entryLabel(localizations, type),
    ZoneTime.time(at, zone),
    ZoneTime.city(zone),
  );
}

String adjustmentSummary(
  AppLocalizations localizations,
  Adjustment adjustment,
) {
  final label = entryLabel(localizations, adjustment.type);
  final to = ZoneTime.time(adjustment.requestedAtUtc, adjustment.timeZoneId);
  final current = adjustment.currentAtUtc;
  if (adjustment.timeEntryId == null || current == null) {
    return localizations.adjustMissing(label, to);
  }
  final from = ZoneTime.time(
    current,
    adjustment.currentTimeZoneId ?? adjustment.timeZoneId,
  );
  return localizations.adjustCorrection(label, from, to);
}
