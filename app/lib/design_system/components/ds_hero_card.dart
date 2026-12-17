import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';

class DsHeroCard extends StatelessWidget {
  final Widget child;

  const DsHeroCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(DsSpacing.xl),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(DsRadius.lg),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colors.heroStart, colors.heroEnd],
        ),
      ),
      child: child,
    );
  }
}
