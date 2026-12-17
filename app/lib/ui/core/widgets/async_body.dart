import 'package:flutter/material.dart';

import '../../../design_system/design_system.dart';
import '../../../enums/app_error.dart';
import '../../../enums/load_state.dart';
import '../../../l10n/app_localizations.dart';
import '../journey_labels.dart';

class AsyncBody extends StatelessWidget {
  final LoadState state;
  final AppError? error;
  final VoidCallback onRetry;
  final WidgetBuilder ready;

  const AsyncBody({
    super.key,
    required this.state,
    required this.error,
    required this.onRetry,
    required this.ready,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return switch (state) {
      LoadState.loading => const DsLoading(),
      LoadState.error => Center(
        child: DsErrorState(
          message: error == null
              ? localizations.loadFailed
              : errorMessage(localizations, error!),
          retryLabel: localizations.retry,
          onRetry: onRetry,
        ),
      ),
      LoadState.ready => ready(context),
    };
  }
}
