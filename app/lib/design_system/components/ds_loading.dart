import 'package:flutter/material.dart';

import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';
import 'ds_button.dart';
import '../../enums/ds_button_variant.dart';

class DsLoading extends StatelessWidget {
  const DsLoading({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(DsSpacing.xxxl),
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class DsErrorState extends StatelessWidget {
  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  const DsErrorState({
    super.key,
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(DsSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, style: DsType.body, textAlign: TextAlign.center),
          const SizedBox(height: DsSpacing.lg),
          DsButton(
            label: retryLabel,
            onPressed: onRetry,
            variant: DsButtonVariant.tonal,
          ),
        ],
      ),
    );
  }
}
