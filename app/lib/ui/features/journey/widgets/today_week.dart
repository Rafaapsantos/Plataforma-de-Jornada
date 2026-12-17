import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';
import '../../../../enums/ds_bar_kind.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/today_view_model.dart';

class TodayWeek extends StatelessWidget {
  final TodayViewModel viewModel;

  const TodayWeek({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(localizations.thisWeek, style: DsType.title),
              Text(viewModel.weekText, style: DsType.title),
            ],
          ),
          const SizedBox(height: DsSpacing.md),
          DsDayBar(
            segments: [
              DsBarSegment(DsBarKind.working, viewModel.weekBarSeconds),
              DsBarSegment(DsBarKind.idle, viewModel.weekIdleSeconds),
            ],
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(
            localizations.weekReference(TodayViewModel.weekReferenceHours),
            style: DsType.caption.copyWith(
              color: DsColors.of(context).textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
