import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';
import '../../enums/ds_chip_kind.dart';

class DsStatusChip extends StatelessWidget {
  final String label;
  final DsChipKind kind;

  const DsStatusChip({super.key, required this.label, required this.kind});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    final (background, foreground) = switch (kind) {
      DsChipKind.working => (colors.workingSoft, colors.working),
      DsChipKind.onBreak => (colors.breakSoft, colors.breakTime),
      DsChipKind.off => (colors.offSoft, colors.off),
      DsChipKind.danger => (colors.dangerSoft, colors.danger),
      DsChipKind.info => (colors.infoSoft, colors.info),
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DsSpacing.md - 2,
        vertical: DsSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(DsRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: foreground,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: DsSpacing.sm - 2),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: DsType.caption.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation('wght', 700)],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
