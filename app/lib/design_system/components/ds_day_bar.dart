import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../../enums/ds_bar_kind.dart';
import '../models/ds_bar_segment.dart';

class DsDayBar extends StatelessWidget {
  final List<DsBarSegment> segments;
  final bool onDark;

  const DsDayBar({super.key, required this.segments, this.onDark = false});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    final track = onDark
        ? Colors.white.withValues(alpha: 0.18)
        : colors.surfaceAlt;
    Color color(DsBarKind kind) {
      return switch (kind) {
        DsBarKind.working => onDark ? Colors.white : colors.working,
        DsBarKind.onBreak =>
          onDark ? const Color(0xFFFBBF24) : colors.breakTime,
        DsBarKind.idle => Colors.transparent,
      };
    }

    final visible = segments.where((segment) => segment.weight > 0).toList();

    return Semantics(
      container: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DsRadius.full),
        child: Container(
          height: 10,
          color: track,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var index = 0; index < visible.length; index++) ...[
                if (index > 0) const SizedBox(width: 2),
                Expanded(
                  flex: visible[index].weight,
                  child: ColoredBox(color: color(visible[index].kind)),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
