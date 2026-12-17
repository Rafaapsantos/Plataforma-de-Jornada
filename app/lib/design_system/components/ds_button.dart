import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../../enums/ds_button_variant.dart';

class DsButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final DsButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  const DsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = DsButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.expand = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    final (background, foreground) = switch (variant) {
      DsButtonVariant.primary => (colors.primary, colors.onPrimary),
      DsButtonVariant.tonal => (colors.primarySoft, colors.onPrimarySoft),
      DsButtonVariant.secondary => (colors.surface, colors.text),
      DsButtonVariant.danger => (colors.dangerSoft, colors.danger),
      DsButtonVariant.ghost => (Colors.transparent, colors.primary),
      DsButtonVariant.onHero => (Colors.white, colors.heroStart),
      DsButtonVariant.onHeroTonal => (
        Colors.white.withValues(alpha: 0.14),
        Colors.white,
      ),
    };

    final button = TextButton(
      onPressed: isLoading ? null : onPressed,
      style: TextButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        disabledBackgroundColor: background.withValues(
          alpha: background.a * 0.45,
        ),
        disabledForegroundColor: foreground.withValues(alpha: 0.7),
        minimumSize: const Size(DsSizes.touchTarget, DsSizes.touchTarget),
        padding: const EdgeInsets.symmetric(horizontal: DsSpacing.xl),
        textStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation('wght', 700)],
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadius.md),
          side: switch (variant) {
            DsButtonVariant.secondary => BorderSide(color: colors.border),
            DsButtonVariant.onHeroTonal => BorderSide(
              color: Colors.white.withValues(alpha: 0.35),
            ),
            _ => BorderSide.none,
          },
        ),
      ),
      child: isLoading
          ? SizedBox.square(
              dimension: DsSpacing.xl - DsSpacing.xs,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: foreground,
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 20),
                  const SizedBox(width: DsSpacing.sm),
                ],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
              ],
            ),
    );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
