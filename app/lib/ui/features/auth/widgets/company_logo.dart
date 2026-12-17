import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';
import '../../../../domain/models/company.dart';

class CompanyLogo extends StatelessWidget {
  final Company company;

  const CompanyLogo({super.key, required this.company});

  @override
  Widget build(BuildContext context) {
    final colors = DsColors.of(context);
    return Row(
      children: [
        ExcludeSemantics(
          child: Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.onPrimary,
              borderRadius: BorderRadius.circular(DsRadius.md),
            ),
            child: Text(
              company.initials,
              textScaler: TextScaler.noScaling,
              style: DsType.label.copyWith(
                color: colors.primary,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        const SizedBox(width: DsSpacing.md),
        Expanded(
          child: Text(
            company.name,
            style: DsType.title.copyWith(color: colors.onPrimary),
          ),
        ),
      ],
    );
  }
}
