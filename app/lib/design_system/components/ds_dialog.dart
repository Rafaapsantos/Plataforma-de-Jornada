import 'package:flutter/material.dart';

import '../tokens/ds_colors.dart';
import '../tokens/ds_dimensions.dart';
import '../tokens/ds_typography.dart';
import 'ds_button.dart';
import '../../enums/ds_button_variant.dart';
import '../../enums/ds_dialog_tone.dart';
import '../models/ds_dialog_data.dart';

class DsDialog {
  static Future<T?> show<T>(BuildContext context, DsDialogData<T> data) {
    return showDialog<T>(
      context: context,
      barrierDismissible: data.dismissible,
      builder: (context) {
        final colors = DsColors.of(context);
        final (icon, background, foreground) = switch (data.tone) {
          DsDialogTone.confirm => (
            Icons.logout,
            colors.primarySoft,
            colors.onPrimarySoft,
          ),
          DsDialogTone.warning => (
            Icons.warning_amber_rounded,
            colors.breakSoft,
            colors.breakTime,
          ),
        };
        return PopScope(
          canPop: data.dismissible,
          child: Dialog(
            backgroundColor: colors.surface,
            insetPadding: const EdgeInsets.all(DsSpacing.lg),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DsRadius.lg),
            ),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: DsSizes.dialogWidth),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(DsSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: background,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: foreground),
                      ),
                    ),
                    const SizedBox(height: DsSpacing.lg),
                    Text(data.title, style: DsType.headline),
                    const SizedBox(height: DsSpacing.sm),
                    Text(
                      data.message,
                      style: DsType.body.copyWith(color: colors.textMuted),
                    ),
                    const SizedBox(height: DsSpacing.xl),
                    for (
                      var index = 0;
                      index < data.actions.length;
                      index++
                    ) ...[
                      if (index > 0) const SizedBox(height: DsSpacing.sm),
                      DsButton(
                        label: data.actions[index].label,
                        variant: index == 0
                            ? DsButtonVariant.primary
                            : data.actions[index].variant,
                        expand: true,
                        onPressed: () {
                          Navigator.of(context).pop(data.actions[index].value);
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
