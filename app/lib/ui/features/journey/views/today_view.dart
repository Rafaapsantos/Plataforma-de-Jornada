import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/zone_time.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../../../core/widgets/async_body.dart';
import '../view_models/today_view_model.dart';
import '../widgets/today_header.dart';
import '../widgets/today_hero.dart';
import '../widgets/today_timeline.dart';
import '../widgets/today_week.dart';
import '../../../../enums/app_error.dart';
import '../../../../enums/ds_dialog_tone.dart';
import '../../../../enums/ds_snackbar_kind.dart';
import '../../../../enums/entry_type.dart';

class TodayView extends StatefulWidget {
  const TodayView({super.key});

  @override
  State<TodayView> createState() => _TodayViewState();
}

class _TodayViewState extends State<TodayView> {
  late final TodayViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<TodayViewModel>();
    _viewModel
      ..addListener(_onChanged)
      ..init();
  }

  @override
  void dispose() {
    _viewModel
      ..removeListener(_onChanged)
      ..dispose();
    super.dispose();
  }

  void _onChanged() {
    if (!mounted || !_viewModel.startLongShiftPrompt()) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _askLongShift());
  }

  Future<void> _askLongShift() async {
    if (!mounted) return;
    final localizations = AppLocalizations.of(context);
    final info = _viewModel.longShift;
    final stillWorking = await DsDialog.show<bool>(
      context,
      DsDialogData(
        tone: DsDialogTone.warning,
        title: localizations.longShiftTitle,
        message: localizations.longShiftMessage(
          ZoneTime.duration(info.openSeconds),
          Formatters.since(
            localizations.languageCode,
            info.startedAtUtc,
            info.zone,
          ),
          ZoneTime.city(info.zone),
        ),
        dismissible: false,
        actions: [
          DsDialogAction(localizations.stillWorking, true),
          DsDialogAction(localizations.forgotClockOut, false),
        ],
      ),
    );
    if (stillWorking == null || !mounted) {
      _viewModel.cancelLongShiftPrompt();
      return;
    }

    final error = await _viewModel.resolveLongShift(stillWorking: stillWorking);
    if (error != null && mounted) _showError(error);
  }

  void _showError(AppError error) {
    final localizations = AppLocalizations.of(context);
    DsSnackbar.show(
      context,
      DsSnackbarData(
        kind: DsSnackbarKind.error,
        title: localizations.registerFailed,
        message: errorMessage(localizations, error),
        actionLabel: localizations.close,
      ),
    );
  }

  Future<void> _register(EntryType type) async {
    final localizations = AppLocalizations.of(context);
    if (type == EntryType.clockOut) {
      final confirmed = await DsDialog.show<bool>(
        context,
        DsDialogData(
          tone: DsDialogTone.confirm,
          title: localizations.confirmClockOutTitle,
          message: localizations.confirmClockOutMessage(_viewModel.workedText),
          actions: [
            DsDialogAction(localizations.confirm, true),
            DsDialogAction(localizations.cancel, false),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
    }

    final error = await _viewModel.register(type);
    if (!mounted) return;
    if (error != null) return _showError(error);

    final entry = _viewModel.lastEntry;
    DsSnackbar.show(
      context,
      DsSnackbarData(
        kind: DsSnackbarKind.success,
        title: recordedLabel(localizations, type),
        message: entry == null
            ? ''
            : localizations.recordedAt(
                ZoneTime.time(entry.occurredAtUtc, entry.timeZoneId),
                ZoneTime.city(entry.timeZoneId),
              ),
        actionLabel: localizations.close,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final viewModel = _viewModel;
        return AsyncBody(
          state: viewModel.state,
          error: viewModel.loadError,
          onRetry: viewModel.load,
          ready: (context) {
            return DsPage(
              onRefresh: viewModel.load,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 720) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TodayHeader(viewModel: viewModel),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                children: [
                                  TodayHero(
                                    viewModel: viewModel,
                                    onRegister: _register,
                                  ),
                                  const SizedBox(height: DsSpacing.xl),
                                  TodayWeek(viewModel: viewModel),
                                ],
                              ),
                            ),
                            const SizedBox(width: DsSpacing.xl),
                            Expanded(
                              flex: 2,
                              child: TodayTimeline(viewModel: viewModel),
                            ),
                          ],
                        ),
                      ],
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TodayHeader(viewModel: viewModel),
                      TodayHero(viewModel: viewModel, onRegister: _register),
                      const SizedBox(height: DsSpacing.lg),
                      TodayTimeline(viewModel: viewModel),
                      const SizedBox(height: DsSpacing.lg),
                      TodayWeek(viewModel: viewModel),
                    ],
                  );
                },
              ),
            );
          },
        );
      },
    );
  }
}
