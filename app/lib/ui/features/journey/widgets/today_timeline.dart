import 'package:flutter/material.dart';

import '../../../../core/utils/zone_time.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../view_models/today_view_model.dart';

class TodayTimeline extends StatelessWidget {
  final TodayViewModel viewModel;

  const TodayTimeline({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final colors = DsColors.of(context);
    final entries = viewModel.entries;
    return DsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(localizations.timeline, style: DsType.title),
          const SizedBox(height: DsSpacing.lg),
          if (entries.isEmpty)
            Text(
              localizations.timelineEmpty,
              style: DsType.body.copyWith(color: colors.textMuted),
            )
          else
            for (var index = 0; index < entries.length; index++)
              DsTimelineTile(
                icon: entryIcon(entries[index].type),
                color: entryColor(colors, entries[index].type),
                title: entryLabel(localizations, entries[index].type),
                caption: entries[index].timeZoneId,
                time: ZoneTime.time(
                  entries[index].occurredAtUtc,
                  entries[index].timeZoneId,
                ),
                isLast: index == entries.length - 1,
              ),
        ],
      ),
    );
  }
}
