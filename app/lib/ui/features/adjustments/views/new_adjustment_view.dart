import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/shift_utils.dart';
import '../../../../design_system/design_system.dart';
import '../../../../domain/models/time_entry.dart';
import '../../../../enums/entry_type.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../../../core/widgets/async_body.dart';
import '../view_models/new_adjustment_view_model.dart';
import '../widgets/choice_option.dart';
import '../widgets/form_section.dart';
import '../../../../enums/ds_button_variant.dart';
import '../../../../enums/ds_snackbar_kind.dart';

class NewAdjustmentView extends StatefulWidget {
  const NewAdjustmentView({super.key});

  @override
  State<NewAdjustmentView> createState() => _NewAdjustmentViewState();
}

class _NewAdjustmentViewState extends State<NewAdjustmentView> {
  late final NewAdjustmentViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<NewAdjustmentViewModel>();
    _viewModel.init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _viewModel.initialDate,
      firstDate: _viewModel.firstDate,
      lastDate: _viewModel.lastDate,
    );
    if (picked != null) _viewModel.setDate(picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _viewModel.hour, minute: _viewModel.minute),
    );
    if (picked != null) _viewModel.setTime(picked.hour, picked.minute);
  }

  Future<void> _submit() async {
    final localizations = AppLocalizations.of(context);
    final error = await _viewModel.submit();
    if (!mounted) return;
    if (error != null) {
      DsSnackbar.show(
        context,
        DsSnackbarData(
          kind: DsSnackbarKind.error,
          title: localizations.requestFailed,
          message: errorMessage(localizations, error),
          actionLabel: localizations.close,
        ),
      );
      return;
    }
    DsSnackbar.show(
      context,
      DsSnackbarData(
        kind: DsSnackbarKind.success,
        title: localizations.requestSent,
        message: localizations.requestSentMessage,
        actionLabel: localizations.close,
      ),
    );
    context.pop(true);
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
        final shift = viewModel.shift;

        return DsPage(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: localizations.close,
                    onPressed: () => context.pop(false),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  Expanded(
                    child: Text(
                      localizations.newAdjustment,
                      style: DsType.headline,
                    ),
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
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FormSection(
                              title: localizations.formShiftTitle,
                              children: [
                                for (final option in viewModel.shifts)
                                  ChoiceOption(
                                    selected: option.id == shift?.id,
                                    onTap: () => viewModel.selectShift(option),
                                    title: Formatters.shortDate(
                                      code,
                                      option.workDate,
                                    ),
                                    subtitle: ShiftUtils.timeRange(option),
                                  ),
                              ],
                            ),
                            if (shift != null) ...[
                              const SizedBox(height: DsSpacing.xl),
                              Text(
                                localizations.formTargetTitle,
                                style: DsType.title,
                              ),
                              const SizedBox(height: DsSpacing.sm),
                              DsSelect<Object>(
                                label: localizations.formTargetTitle,
                                hint: localizations.selectOption,
                                value: viewModel.entry ?? viewModel.missingType,
                                items: [
                                  ...shift.entries,
                                  ...viewModel.missingTypes,
                                ],
                                itemLabel: (item) {
                                  return switch (item) {
                                    TimeEntry entry =>
                                      '${entryLabel(localizations, entry.type)} · ${Formatters.entryStamp(entry)}',
                                    _ =>
                                      '${localizations.forgottenRecord}: ${entryLabel(localizations, item as EntryType)}',
                                  };
                                },
                                onChanged: (item) {
                                  switch (item) {
                                    case TimeEntry entry:
                                      viewModel.selectEntry(entry);
                                    case _:
                                      viewModel.selectMissing(
                                        item as EntryType,
                                      );
                                  }
                                },
                              ),
                            ],
                            if (viewModel.hasTarget) ...[
                              const SizedBox(height: DsSpacing.xl),
                              Text(
                                localizations.formWhenTitle,
                                style: DsType.title,
                              ),
                              const SizedBox(height: DsSpacing.sm),
                              Wrap(
                                spacing: DsSpacing.md,
                                runSpacing: DsSpacing.md,
                                children: [
                                  DsButton(
                                    label: Formatters.fullDate(
                                      code,
                                      viewModel.date,
                                    ),
                                    icon: Icons.calendar_today_outlined,
                                    variant: DsButtonVariant.secondary,
                                    onPressed: _pickDate,
                                  ),
                                  DsButton(
                                    label: viewModel.timeLabel,
                                    icon: Icons.schedule,
                                    variant: DsButtonVariant.secondary,
                                    onPressed: _pickTime,
                                  ),
                                ],
                              ),
                              const SizedBox(height: DsSpacing.xl),
                              DsTextField(
                                label: localizations.reasonLabel,
                                maxLines: 3,
                                onChanged: viewModel.setReason,
                              ),
                              const SizedBox(height: DsSpacing.xs),
                              Text(
                                localizations.reasonHint,
                                style: DsType.caption.copyWith(
                                  color: colors.textMuted,
                                ),
                              ),
                              const SizedBox(height: DsSpacing.xl),
                              DsButton(
                                label: localizations.submitRequest,
                                icon: Icons.send_outlined,
                                isLoading: viewModel.submitting,
                                onPressed: viewModel.canSubmit ? _submit : null,
                              ),
                            ],
                          ],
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
