import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';
import '../../enums/ds_snackbar_kind.dart';
import '../models/ds_snackbar_data.dart';

abstract final class DsSnackbar {
  static void show(
    BuildContext context,
    DsSnackbarData data, {
    VoidCallback? onAction,
  }) {
    final colors = DsColors.of(context);
    final isError = data.kind == DsSnackbarKind.error;
    final color = isError ? colors.danger : colors.working;
    final duration = Duration(seconds: isError ? 6 : 4);
    final width = MediaQuery.sizeOf(context).width;
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        duration: duration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.surface,
        elevation: 8,
        padding: EdgeInsets.zero,
        margin: width >= DsBreakpoints.tablet
            ? EdgeInsets.fromLTRB(
                width - DsSizes.snackbarWidth - DsSpacing.xl,
                0,
                DsSpacing.xl,
                DsSpacing.xl,
              )
            : const EdgeInsets.all(DsSpacing.md),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DsRadius.md),
          side: BorderSide(color: colors.border),
        ),
        clipBehavior: Clip.antiAlias,
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(DsSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: DsSpacing.xl - DsSpacing.xs,
                    backgroundColor: isError
                        ? colors.dangerSoft
                        : colors.workingSoft,
                    child: Icon(
                      isError
                          ? Icons.warning_amber_rounded
                          : Icons.check_rounded,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: DsSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.title,
                          style: DsType.label.copyWith(color: colors.text),
                        ),
                        Text(
                          data.message,
                          style: DsType.caption.copyWith(
                            color: colors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      onAction?.call();
                    },
                    child: Text(data.actionLabel),
                  ),
                ],
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 1, end: 0),
              duration: duration,
              builder: (_, value, _) {
                return FractionallySizedBox(
                  widthFactor: value,
                  child: Container(height: DsSpacing.xs, color: color),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
