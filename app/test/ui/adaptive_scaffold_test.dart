import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jornada/design_system/design_system.dart';

import '../helpers.dart';

void main() {
  for (final (width, finder) in [
    (375.0, NavigationBar),
    (800.0, NavigationRail),
    (1280.0, NavigationRail),
  ]) {
    testWidgets('usa a navegação certa com largura $width', (tester) async {
      tester.view.physicalSize = Size(width, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        testApp(
          DsAdaptiveScaffold(
            title: 'Jornada',
            selectedIndex: 0,
            onSelected: (_) {},
            destinations: const [
              DsDestination(icon: Icons.home, label: 'Hoje'),
              DsDestination(icon: Icons.settings, label: 'Config'),
            ],
            body: const SizedBox(),
          ),
        ),
      );

      expect(find.byType(finder), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
