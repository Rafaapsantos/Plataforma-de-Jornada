import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/shift_utils.dart';
import '../../../../design_system/design_system.dart';
import '../../../../domain/models/shift.dart';
import '../../../../enums/ds_bar_kind.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../view_models/history_view_model.dart';

class HistoryShiftCard extends StatelessWidget {
  final HistoryViewModel viewModel;
  final Shift shift;
  final bool wide;

  const HistoryShiftCard({
    super.key,
    required this.viewModel,
    required this.shift,
    required this.wide,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final colors = DsColors.of(context);
    const tabular = [FontFeature.tabularFigures()];
    final status = shiftStatus(localizations, shift);
    final date = Formatters.shortDate(
      localizations.languageCode,
      shift.workDate,
    );
    final place = viewModel.placeOf(shift);
    final idle = viewModel.idleSecondsOf(shift);

    final bar = DsDayBar(
      segments: [
        for (final segment in viewModel.segmentsOf(shift))
          DsBarSegment(barKind(segment.kind), segment.seconds),
        if (idle > 0) DsBarSegment(DsBarKind.idle, idle),
      ],
    );
    final chip = DsStatusChip(label: status.label, kind: status.kind);
    final times = Text(
      ShiftUtils.timeRange(shift),
      style: DsType.body.copyWith(
        color: colors.textMuted,
        fontFeatures: tabular,
      ),
    );
    final total = Text(
      viewModel.totalOf(shift),
      style: DsType.title.copyWith(fontFeatures: tabular),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpacing.md),
      child: DsCard(
        child: wide
            ? Row(
                children: [
                  Expanded(flex: 2, child: Text(date, style: DsType.title)),
                  Expanded(flex: 2, child: times),
                  Expanded(flex: 2, child: DsZoneTag(label: place)),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.only(right: DsSpacing.lg),
                      child: bar,
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: DsSpacing.md),
                      child: total,
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: chip,
                    ),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text(date, style: DsType.title)),
                      chip,
                    ],
                  ),
                  const SizedBox(height: DsSpacing.sm),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [times, total],
                  ),
                  const SizedBox(height: DsSpacing.md),
                  bar,
                  const SizedBox(height: DsSpacing.md),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: DsZoneTag(label: place),
                  ),
                ],
              ),
      ),
    );
  }
}
