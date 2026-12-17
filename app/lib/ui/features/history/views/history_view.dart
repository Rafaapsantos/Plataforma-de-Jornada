import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/widgets/async_body.dart';
import '../view_models/history_view_model.dart';
import '../widgets/history_shift_card.dart';
import '../../../../enums/history_range.dart';

class HistoryView extends StatefulWidget {
  const HistoryView({super.key});

  @override
  State<HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<HistoryView> {
  late final HistoryViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<HistoryViewModel>();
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
        final code = localizations.languageCode;
        final viewModel = _viewModel;

        return DsPage(
          onRefresh: viewModel.load,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(localizations.history, style: DsType.headline),
                  const SizedBox(height: DsSpacing.md),
                  Wrap(
                    spacing: DsSpacing.lg,
                    runSpacing: DsSpacing.md,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      DsSegmentedControl<HistoryRange>(
                        options: {
                          HistoryRange.week: localizations.week,
                          HistoryRange.month: localizations.month,
                        },
                        selected: viewModel.range,
                        onChanged: viewModel.setRange,
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: localizations.previousPeriod,
                            onPressed: viewModel.previous,
                            icon: const Icon(Icons.chevron_left),
                          ),
                          Flexible(
                            child: Text(
                              viewModel.period(code),
                              overflow: TextOverflow.ellipsis,
                              style: DsType.label,
                            ),
                          ),
                          IconButton(
                            tooltip: localizations.nextPeriod,
                            onPressed: viewModel.canGoNext
                                ? viewModel.next
                                : null,
                            icon: const Icon(Icons.chevron_right),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Text(
                    '${localizations.total} · ${viewModel.totalText}',
                    style: DsType.body.copyWith(color: colors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: DsSpacing.lg),
              AsyncBody(
                state: viewModel.state,
                error: viewModel.error,
                onRetry: viewModel.load,
                ready: (context) {
                  return viewModel.shifts.isEmpty
                      ? DsCard(
                          child: DsEmptyState(
                            title: localizations.historyEmptyTitle,
                            message: localizations.historyEmptyMessage,
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 720;
                            final headStyle = DsType.caption.copyWith(
                              color: colors.textMuted,
                              letterSpacing: 0.4,
                            );

                            return Column(
                              children: [
                                if (wide)
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      DsSpacing.xl,
                                      0,
                                      DsSpacing.xl,
                                      DsSpacing.sm,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            localizations.colDate,
                                            style: headStyle,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            localizations.colTimes,
                                            style: headStyle,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            localizations.colPlace,
                                            style: headStyle,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 3,
                                          child: Text(
                                            localizations.colBreakdown,
                                            style: headStyle,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            localizations.total,
                                            style: headStyle,
                                          ),
                                        ),
                                        Expanded(
                                          flex: 2,
                                          child: Text(
                                            localizations.colStatus,
                                            style: headStyle,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                for (final shift in viewModel.shifts)
                                  HistoryShiftCard(
                                    viewModel: viewModel,
                                    shift: shift,
                                    wide: wide,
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
