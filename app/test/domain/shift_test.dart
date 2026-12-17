import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/core/utils/shift_utils.dart';

import '../helpers.dart';
import 'package:jornada/enums/entry_type.dart';
import 'package:jornada/enums/segment_kind.dart';
import 'package:jornada/enums/shift_state.dart';

void main() {
  final day = DateTime.utc(2026, 12, 10);

  test('divide a jornada em trabalho e pausa', () {
    final journey = shift([
      entry(EntryType.clockIn, day.add(const Duration(hours: 9))),
      entry(EntryType.breakStart, day.add(const Duration(hours: 12))),
      entry(EntryType.breakEnd, day.add(const Duration(hours: 13))),
      entry(EntryType.clockOut, day.add(const Duration(hours: 18))),
    ], state: ShiftState.closed);

    final segments = ShiftUtils.segments(
      journey,
      day.add(const Duration(hours: 20)),
    );

    expect(segments.map((segment) => segment.kind), [
      SegmentKind.working,
      SegmentKind.onBreak,
      SegmentKind.working,
    ]);
    expect(segments.map((segment) => segment.seconds), [
      3 * 3600,
      3600,
      5 * 3600,
    ]);
  });

  test('jornada aberta vai até agora', () {
    final journey = shift([
      entry(EntryType.clockIn, day.add(const Duration(hours: 9))),
    ]);

    final segments = ShiftUtils.segments(
      journey,
      day.add(const Duration(hours: 11)),
    );

    expect(segments.single.seconds, 2 * 3600);
  });

  test('jornada incompleta não inventa o fim', () {
    final journey = shift([
      entry(EntryType.clockIn, day.add(const Duration(hours: 9))),
    ], state: ShiftState.incomplete);

    expect(
      ShiftUtils.segments(journey, day.add(const Duration(days: 2))),
      isEmpty,
    );
  });

  test('lista os fusos em ordem, sem repetir (viagem)', () {
    final journey = shift([
      entry(EntryType.clockIn, day, zone: 'Europe/Lisbon'),
      entry(
        EntryType.breakStart,
        day.add(const Duration(hours: 1)),
        zone: 'Europe/Lisbon',
      ),
      entry(
        EntryType.breakEnd,
        day.add(const Duration(hours: 2)),
        zone: 'America/Sao_Paulo',
      ),
    ]);

    expect(ShiftUtils.timeZoneIds(journey), [
      'Europe/Lisbon',
      'America/Sao_Paulo',
    ]);
  });
}
