import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../domain/models/company.dart';
import 'company_logo.dart';

class BrandPanel extends StatelessWidget {
  final Company? company;
  final bool fill;

  const BrandPanel({super.key, required this.company, this.fill = false});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    final localizations = AppLocalizations.of(context);
    return Container(
      padding: EdgeInsets.all(fill ? DsSpacing.xxxl : DsSpacing.xl),
      decoration: BoxDecoration(
        color: colors.primary,
        borderRadius: fill ? null : BorderRadius.circular(DsRadius.lg),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (company != null) ...[
            CompanyLogo(company: company!),
            const SizedBox(height: DsSpacing.xl),
          ],
          Text(
            localizations.appName,
            style: DsType.label.copyWith(color: colors.onPrimary),
          ),
          const SizedBox(height: DsSpacing.sm),
          Text(
            localizations.tagline,
            style: DsType.headline.copyWith(color: colors.onPrimary),
          ),
        ],
      ),
    );
  }
}
