import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';

class DsCard extends StatelessWidget {
  final Widget child;

  const DsCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DsSpacing.xl),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(DsRadius.lg),
        border: Border.all(color: colors.border),
      ),
      child: child,
    );
  }
}
