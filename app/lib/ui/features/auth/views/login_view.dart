import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/journey_labels.dart';
import '../view_models/login_view_model.dart';
import '../widgets/brand_panel.dart';
import '../widgets/login_form.dart';
import '../../../../enums/ds_snackbar_kind.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  late final LoginViewModel _viewModel;
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    _viewModel = GetIt.I<LoginViewModel>()..init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final error = await _viewModel.signIn(_email.text, _password.text);
    if (error == null || !mounted) return;

    final localizations = AppLocalizations.of(context);
    DsSnackbar.show(
      context,
      DsSnackbarData(
        kind: DsSnackbarKind.error,
        title: localizations.signInFailed,
        message: errorMessage(localizations, error),
        actionLabel: localizations.close,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= DsBreakpoints.desktop;
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                if (wide)
                  Expanded(
                    child: BrandPanel(company: _viewModel.company, fill: true),
                  ),
                Expanded(
                  child: LoginForm(
                    viewModel: _viewModel,
                    formKey: _formKey,
                    email: _email,
                    password: _password,
                    onSubmit: _submit,
                    showBrand: !wide,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
