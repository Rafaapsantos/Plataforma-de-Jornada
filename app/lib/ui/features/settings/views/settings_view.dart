import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../view_models/settings_view_model.dart';
import '../../../../enums/app_error.dart';
import '../../../../enums/ds_button_variant.dart';
import '../../../../enums/ds_snackbar_kind.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late final SettingsViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<SettingsViewModel>();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _report(Future<AppError?> action) async {
    final error = await action;
    if (error == null || !mounted) return;
    final localizations = AppLocalizations.of(context);
    DsSnackbar.show(
      context,
      DsSnackbarData(
        kind: DsSnackbarKind.error,
        title: localizations.settings,
        message: errorMessage(localizations, error),
        actionLabel: localizations.close,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final user = _viewModel.user;
        return SingleChildScrollView(
          padding: const EdgeInsets.all(DsSpacing.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: DsSizes.contentWidth / 2,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localizations.settings, style: DsType.headline),
                const SizedBox(height: DsSpacing.lg),
                if (user != null)
                  DsCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user.name, style: DsType.title),
                        Text(
                          user.email,
                          style: DsType.caption.copyWith(
                            color: DsColors.of(context).textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: DsSpacing.lg),
                DsCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(localizations.language, style: DsType.title),
                      const SizedBox(height: DsSpacing.sm),
                      DsSegmentedControl<String>(
                        options: const {
                          'pt': 'Português',
                          'en': 'English',
                          'es': 'Español',
                        },
                        selected: localizations.languageCode,
                        onChanged: (code) {
                          _report(_viewModel.setLanguage(code));
                        },
                      ),
                      const SizedBox(height: DsSpacing.lg),
                      Text(localizations.theme, style: DsType.title),
                      const SizedBox(height: DsSpacing.sm),
                      DsSegmentedControl<ThemeMode>(
                        options: {
                          ThemeMode.system: localizations.themeSystem,
                          ThemeMode.light: localizations.themeLight,
                          ThemeMode.dark: localizations.themeDark,
                        },
                        selected: _viewModel.themeMode,
                        onChanged: (mode) {
                          _report(_viewModel.setThemeMode(mode));
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DsSpacing.lg),
                DsButton(
                  label: localizations.signOut,
                  variant: DsButtonVariant.danger,
                  icon: Icons.logout,
                  onPressed: () => _report(_viewModel.signOut()),
                  expand: true,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
