import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';

class ShellView extends StatelessWidget {
  final bool showTeam;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget child;

  const ShellView({
    super.key,
    required this.showTeam,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context);

    final narrow = MediaQuery.sizeOf(context).width < DsBreakpoints.tablet;
    return DsAdaptiveScaffold(
      title: localizations.appName,
      selectedIndex: selectedIndex,
      onSelected: onSelected,
      destinations: [
        DsDestination(icon: Icons.home_outlined, label: localizations.today),
        DsDestination(
          icon: Icons.list_alt_outlined,
          label: localizations.history,
        ),
        DsDestination(
          icon: Icons.edit_note_outlined,
          label: localizations.adjustments,
        ),
        if (showTeam)
          DsDestination(icon: Icons.groups_outlined, label: localizations.team),
        DsDestination(
          icon: Icons.settings_outlined,
          label: narrow ? localizations.settingsShort : localizations.settings,
        ),
      ],
      body: Align(alignment: Alignment.topLeft, child: child),
    );
  }
}
