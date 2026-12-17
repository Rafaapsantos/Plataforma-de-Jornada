import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/utils/zone_time.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../../../core/widgets/async_body.dart';
import '../view_models/team_view_model.dart';
import '../../../../enums/ds_chip_kind.dart';

class TeamView extends StatefulWidget {
  const TeamView({super.key});

  @override
  State<TeamView> createState() => _TeamViewState();
}

class _TeamViewState extends State<TeamView> {
  late final TeamViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<TeamViewModel>();
    _viewModel.init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final localizations = AppLocalizations.of(context);
        final colors = DsColors.of(context);
        final viewModel = _viewModel;
        return DsPage(
          onRefresh: viewModel.load,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(localizations.team, style: DsType.headline),
              if (viewModel.showPendingSummary) ...[
                const SizedBox(height: DsSpacing.xs),
                Text(
                  localizations.teamPendingSummary(viewModel.pendingTotal),
                  style: DsType.body.copyWith(color: colors.textMuted),
                ),
              ],
              const SizedBox(height: DsSpacing.lg),
              AsyncBody(
                state: viewModel.state,
                error: viewModel.error,
                onRetry: viewModel.load,
                ready: (context) {
                  return viewModel.members.isEmpty
                      ? DsCard(
                          child: DsEmptyState(
                            title: localizations.teamEmptyTitle,
                            message: localizations.teamEmptyMessage,
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 640 ? 2 : 1;
                            final width =
                                (constraints.maxWidth -
                                    DsSpacing.md * (columns - 1)) /
                                columns;
                            return Wrap(
                              spacing: DsSpacing.md,
                              runSpacing: DsSpacing.md,
                              children: [
                                for (final member in viewModel.members)
                                  SizedBox(
                                    width: width,
                                    child: DsCard(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  member.name,
                                                  style: DsType.title,
                                                ),
                                              ),
                                              const SizedBox(
                                                width: DsSpacing.sm,
                                              ),
                                              DsStatusChip(
                                                label: memberStatus(
                                                  localizations,
                                                  member,
                                                ).label,
                                                kind: memberStatus(
                                                  localizations,
                                                  member,
                                                ).kind,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: DsSpacing.sm),
                                          Row(
                                            children: [
                                              Text(
                                                ZoneTime.duration(
                                                  member.workedSeconds,
                                                ),
                                                style: DsType.headline.copyWith(
                                                  fontFeatures: const [
                                                    FontFeature.tabularFigures(),
                                                  ],
                                                ),
                                              ),
                                              const SizedBox(
                                                width: DsSpacing.md,
                                              ),
                                              Text(
                                                localizations.workedToday,
                                                style: DsType.caption.copyWith(
                                                  color: colors.textMuted,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: DsSpacing.xs),
                                          Text(
                                            memberLastRecord(
                                              localizations,
                                              member,
                                            ),
                                            style: DsType.body.copyWith(
                                              color: colors.textMuted,
                                            ),
                                          ),
                                          if (member.pendingAdjustments >
                                              0) ...[
                                            const SizedBox(
                                              height: DsSpacing.md,
                                            ),
                                            DsStatusChip(
                                              label: localizations
                                                  .pendingRequests(
                                                    member.pendingAdjustments,
                                                  ),
                                              kind: DsChipKind.info,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
