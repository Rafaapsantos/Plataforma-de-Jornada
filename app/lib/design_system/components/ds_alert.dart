import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';

class DsAlert extends StatelessWidget {
  final String message;

  const DsAlert({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DsSpacing.lg),
      decoration: BoxDecoration(
        color: colors.infoSoft,
        borderRadius: BorderRadius.circular(DsRadius.md),
      ),
      child: Text(message, style: DsType.label.copyWith(color: colors.info)),
    );
  }
}
