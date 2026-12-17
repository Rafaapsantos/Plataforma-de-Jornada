import 'package:flutter/material.dart';

import '../../../../core/utils/validators.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../view_models/login_view_model.dart';
import 'brand_panel.dart';

class LoginForm extends StatelessWidget {
  final LoginViewModel viewModel;
  final GlobalKey<FormState> formKey;
  final TextEditingController email;
  final TextEditingController password;
  final VoidCallback onSubmit;
  final bool showBrand;

  const LoginForm({
    super.key,
    required this.viewModel,
    required this.formKey,
    required this.email,
    required this.password,
    required this.onSubmit,
    required this.showBrand,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(DsSpacing.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: DsSizes.formWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showBrand) ...[
                BrandPanel(company: viewModel.company),
                const SizedBox(height: DsSpacing.xl),
              ],
              ListenableBuilder(
                listenable: viewModel,
                builder: (context, _) {
                  return Form(
                    key: formKey,
                    child: AutofillGroup(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(localizations.signIn, style: DsType.headline),
                          Text(
                            localizations.signInHint,
                            style: DsType.body.copyWith(
                              color: DsColors.of(context).textMuted,
                            ),
                          ),
                          const SizedBox(height: DsSpacing.lg),
                          DsTextField(
                            label: localizations.email,
                            controller: email,
                            keyboardType: TextInputType.emailAddress,
                            textInputAction: TextInputAction.next,
                            autofillHints: const [AutofillHints.email],
                            validator: (value) {
                              return Validators.isValidEmail(value ?? '')
                                  ? null
                                  : localizations.invalidEmail;
                            },
                          ),
                          const SizedBox(height: DsSpacing.lg),
                          DsTextField(
                            label: localizations.password,
                            controller: password,
                            obscureText: viewModel.obscurePassword,
                            autofillHints: const [AutofillHints.password],
                            onSubmitted: (_) => onSubmit(),
                            validator: (value) {
                              return (value ?? '').isEmpty
                                  ? localizations.requiredPassword
                                  : null;
                            },
                            suffix: IconButton(
                              tooltip: viewModel.obscurePassword
                                  ? localizations.showPassword
                                  : localizations.hidePassword,
                              icon: Icon(
                                viewModel.obscurePassword
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: viewModel.togglePasswordVisibility,
                            ),
                          ),
                          const SizedBox(height: DsSpacing.xl),
                          DsButton(
                            label: localizations.signIn,
                            onPressed: onSubmit,
                            isLoading: viewModel.isLoading,
                            expand: true,
                          ),
                          const SizedBox(height: DsSpacing.lg),
                          Center(
                            child: DsSegmentedControl<String>(
                              options: const {
                                'pt': 'PT',
                                'en': 'EN',
                                'es': 'ES',
                              },
                              selected: localizations.languageCode,
                              onChanged: viewModel.setLanguage,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
