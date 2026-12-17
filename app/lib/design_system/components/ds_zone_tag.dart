import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';

class DsZoneTag extends StatelessWidget {
  final String label;
  final bool onDark;

  const DsZoneTag({super.key, required this.label, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    final color = onDark ? Colors.white : colors.textMuted;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.sm,
        vertical: DsSpacing.xs - 1,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color: onDark ? Colors.white.withValues(alpha: 0.35) : colors.border,
        ),
        borderRadius: BorderRadius.circular(DsRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.public, size: 12, color: color),
          const SizedBox(width: DsSpacing.xs + 1),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: DsType.caption.copyWith(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                fontVariations: const [FontVariation('wght', 600)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
