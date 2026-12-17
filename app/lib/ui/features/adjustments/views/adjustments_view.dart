import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../domain/models/adjustment.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../../../core/widgets/async_body.dart';
import '../view_models/adjustments_view_model.dart';
import '../widgets/adjustment_card.dart';
import '../../../../enums/adjustment_scope.dart';
import '../../../../enums/ds_snackbar_kind.dart';

class AdjustmentsView extends StatefulWidget {
  const AdjustmentsView({super.key});

  @override
  State<AdjustmentsView> createState() => _AdjustmentsViewState();
}

class _AdjustmentsViewState extends State<AdjustmentsView> {
  late final AdjustmentsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<AdjustmentsViewModel>();
    _viewModel.init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _openForm() async {
    final sent = await context.push<bool>(Routes.newAdjustment);
    if (sent == true && mounted) await _viewModel.load();
  }

  Future<void> _decide(Adjustment adjustment, {required bool approve}) async {
    final localizations = AppLocalizations.of(context);
    final error = await _viewModel.decide(adjustment, approve: approve);
    if (!mounted) return;
    DsSnackbar.show(
      context,
      DsSnackbarData(
        kind: error == null ? DsSnackbarKind.success : DsSnackbarKind.error,
        title: error != null
            ? localizations.decisionFailed
            : approve
            ? localizations.decisionApproved
            : localizations.decisionRejected,
        message: error != null
            ? errorMessage(localizations, error)
            : '${adjustment.userName} · ${localizations.decisionMessage}',
        actionLabel: localizations.close,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final localizations = AppLocalizations.of(context);
        final viewModel = _viewModel;

        return DsPage(
          onRefresh: viewModel.load,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: DsSpacing.md,
                runSpacing: DsSpacing.md,
                children: [
                  Text(localizations.adjustments, style: DsType.headline),
                  DsButton(
                    label: localizations.newAdjustment,
                    icon: Icons.add,
                    onPressed: _openForm,
                  ),
                ],
              ),
              if (viewModel.isManager) ...[
                const SizedBox(height: DsSpacing.md),
                DsSegmentedControl<AdjustmentScope>(
                  options: {
                    AdjustmentScope.mine: localizations.myRequests,
                    AdjustmentScope.review: localizations.toReview,
                  },
                  selected: viewModel.scope,
                  onChanged: viewModel.setScope,
                ),
              ],
              const SizedBox(height: DsSpacing.lg),
              AsyncBody(
                state: viewModel.state,
                error: viewModel.error,
                onRetry: viewModel.load,
                ready: (context) {
                  return viewModel.items.isEmpty
                      ? DsCard(
                          child: DsEmptyState(
                            title: localizations.adjustmentsEmptyTitle,
                            message: viewModel.isReviewing
                                ? localizations.adjustmentsEmptyReview
                                : localizations.adjustmentsEmptyMine,
                          ),
                        )
                      : Column(
                          children: [
                            for (final adjustment in viewModel.items)
                              AdjustmentCard(
                                viewModel: viewModel,
                                adjustment: adjustment,
                                onDecide: _decide,
                              ),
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
