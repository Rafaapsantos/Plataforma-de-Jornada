import 'package:flutter/material.dart';

import '../../../../core/utils/formatters.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/today_view_model.dart';

class TodayHeader extends StatelessWidget {
  final TodayViewModel viewModel;

  const TodayHeader({super.key, required this.viewModel});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DsSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            localizations.greeting(viewModel.userName),
            style: DsType.headline,
          ),
          Text(
            Formatters.longDate(localizations.languageCode, viewModel.today),
            style: DsType.body.copyWith(color: DsColors.of(context).textMuted),
          ),
        ],
      ),
    );
  }
}
