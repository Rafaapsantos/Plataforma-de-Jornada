import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../design_system/design_system.dart';
import '../../../../domain/models/adjustment.dart';
import '../../../../enums/ds_button_variant.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../view_models/adjustments_view_model.dart';

class AdjustmentCard extends StatelessWidget {
  final AdjustmentsViewModel viewModel;
  final Adjustment adjustment;
  final void Function(Adjustment adjustment, {required bool approve}) onDecide;

  const AdjustmentCard({
    super.key,
    required this.viewModel,
    required this.adjustment,
    required this.onDecide,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    final colors = DsColors.of(context);
    final status = adjustmentStatus(localizations, adjustment.status);
    final date = Formatters.shortDate(
      localizations.languageCode,
      adjustment.workDate,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpacing.md),
      child: DsCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    viewModel.isReviewing
                        ? '${adjustment.userName} · $date'
                        : date,
                    style: DsType.title,
                  ),
                ),
                const SizedBox(width: DsSpacing.sm),
                DsStatusChip(label: status.label, kind: status.kind),
              ],
            ),
            const SizedBox(height: DsSpacing.sm),
            Text(
              adjustmentSummary(localizations, adjustment),
              style: DsType.body,
            ),
            const SizedBox(height: DsSpacing.xs),
            Text(
              '${localizations.reasonLabel}: ${adjustment.reason}',
              style: DsType.body.copyWith(color: colors.textMuted),
            ),
            if (adjustment.decidedByName != null) ...[
              const SizedBox(height: DsSpacing.xs),
              Text(
                localizations.decidedBy(adjustment.decidedByName!),
                style: DsType.caption.copyWith(color: colors.textMuted),
              ),
            ],
            if (viewModel.canDecide(adjustment)) ...[
              const SizedBox(height: DsSpacing.lg),
              Wrap(
                spacing: DsSpacing.md,
                runSpacing: DsSpacing.sm,
                children: [
                  DsButton(
                    label: localizations.approve,
                    icon: Icons.check,
                    isLoading: viewModel.decidingId == adjustment.id,
                    onPressed: viewModel.isDeciding
                        ? null
                        : () => onDecide(adjustment, approve: true),
                  ),
                  DsButton(
                    label: localizations.reject,
                    variant: DsButtonVariant.danger,
                    onPressed: viewModel.isDeciding
                        ? null
                        : () => onDecide(adjustment, approve: false),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
