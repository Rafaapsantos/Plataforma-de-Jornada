import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';
import '../../../../enums/ds_bar_kind.dart';
import '../../../../enums/ds_button_variant.dart';
import '../../../../enums/ds_chip_kind.dart';
import '../../../../enums/entry_type.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../view_models/today_view_model.dart';

class TodayHero extends StatelessWidget {
  final TodayViewModel viewModel;
  final ValueChanged<EntryType> onRegister;

  const TodayHero({
    super.key,
    required this.viewModel,
    required this.onRegister,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final open = viewModel.openShift;
    final city = viewModel.currentCity;
    final clockedIn = viewModel.clockedInTime;
    final chip = open != null
        ? shiftStatus(localizations, open)
        : (label: localizations.statusOff, kind: DsChipKind.off);

    return DsHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              DsStatusChip(label: chip.label, kind: chip.kind),
              if (city != null)
                Flexible(child: DsZoneTag(label: city, onDark: true)),
            ],
          ),
          const SizedBox(height: DsSpacing.lg),
          Text(
            viewModel.workedText,
            style: DsType.display.copyWith(color: Colors.white),
          ),
          Text(
            clockedIn == null
                ? localizations.notStartedToday
                : '${localizations.workedToday} · ${localizations.clockedInAt(clockedIn)}',
            style: DsType.body.copyWith(color: const Color(0xFFDCDCFF)),
          ),
          const SizedBox(height: DsSpacing.lg),
          DsDayBar(
            segments: [
              for (final segment in viewModel.segments)
                DsBarSegment(barKind(segment.kind), segment.seconds),
              DsBarSegment(DsBarKind.idle, viewModel.dayIdleSeconds),
            ],
            onDark: true,
          ),
          const SizedBox(height: DsSpacing.lg),
          Wrap(
            spacing: DsSpacing.md,
            runSpacing: DsSpacing.md,
            children: [
              for (final type in viewModel.orderedActions)
                SizedBox(
                  width: double.infinity,
                  child: DsButton(
                    label: actionLabel(localizations, type),
                    icon: actionIcon(type),
                    expand: true,
                    isLoading: viewModel.isBusy,
                    variant: type == EntryType.breakStart
                        ? DsButtonVariant.onHeroTonal
                        : DsButtonVariant.onHero,
                    onPressed: () => onRegister(type),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
