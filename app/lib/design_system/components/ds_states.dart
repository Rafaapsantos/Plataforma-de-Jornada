import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';

class DsEmptyState extends StatelessWidget {
  final String title;
  final String message;

  const DsEmptyState({super.key, required this.title, required this.message});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(DsSpacing.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: DsType.title, textAlign: TextAlign.center),
          const SizedBox(height: DsSpacing.sm),
          Text(
            message,
            style: DsType.body.copyWith(color: DsColors.of(context).textMuted),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
