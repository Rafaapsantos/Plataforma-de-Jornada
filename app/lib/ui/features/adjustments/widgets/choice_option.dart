import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';

class ChoiceOption extends StatelessWidget {
  final bool selected;
  final VoidCallback onTap;
  final String title;
  final String? subtitle;

  const ChoiceOption({
    super.key,
    required this.selected,
    required this.onTap,
    required this.title,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DsRadius.md),
        child: Container(
          constraints: const BoxConstraints(minHeight: DsSizes.touchTarget),
          padding: const EdgeInsets.symmetric(
            horizontal: DsSpacing.lg,
            vertical: DsSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? colors.primarySoft : colors.surface,
            borderRadius: BorderRadius.circular(DsRadius.md),
            border: Border.all(
              color: selected ? colors.primary : colors.border,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(title, style: DsType.label),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: DsType.caption.copyWith(color: colors.textMuted),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
