import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';

class DsSelect<T> extends StatelessWidget {
  final String label;
  final String hint;
  final T? value;
  final List<T> items;
  final String Function(T item) itemLabel;
  final ValueChanged<T> onChanged;

  const DsSelect({
    super.key,
    required this.label,
    required this.hint,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    return Semantics(
      label: label,
      child: InputDecorator(
        decoration: const InputDecoration(),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<T>(
            value: value,
            isExpanded: true,
            isDense: true,
            borderRadius: BorderRadius.circular(DsRadius.md),
            dropdownColor: colors.surface,
            hint: Text(
              hint,
              style: DsType.body.copyWith(color: colors.textMuted),
            ),
            items: [
              for (final item in items)
                DropdownMenuItem(
                  value: item,
                  child: Text(
                    itemLabel(item),
                    style: DsType.body,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (item) {
              if (item != null) onChanged(item);
            },
          ),
        ),
      ),
    );
  }
}
