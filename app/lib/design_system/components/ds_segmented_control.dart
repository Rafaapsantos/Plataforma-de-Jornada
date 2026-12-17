import 'package:flutter/material.dart';

import '../tokens/ds_dimensions.dart';

class DsSegmentedControl<T> extends StatelessWidget {
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onChanged;

  const DsSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      showSelectedIcon: false,
      expandedInsets: EdgeInsets.zero,
      style: const ButtonStyle(
        padding: WidgetStatePropertyAll(
          EdgeInsets.symmetric(horizontal: DsSpacing.sm),
        ),
      ),
      segments: [
        for (final option in options.entries)
          ButtonSegment(
            value: option.key,
            label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(option.value, maxLines: 1, softWrap: false),
            ),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (value) => onChanged(value.first),
    );
  }
}
