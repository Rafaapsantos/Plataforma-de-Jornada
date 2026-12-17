import 'package:flutter/material.dart';

import 'app.dart';
import 'core/di/injector.dart';
import 'core/router/app_router.dart';
import 'core/utils/zone_time.dart';
import 'ui/core/view_models/preferences_view_model.dart';
import 'ui/core/view_models/session_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ZoneTime.ensureInitialized();
  await setupInjector();
  final session = getIt<SessionViewModel>();
  await session.restore();

  runApp(
    JornadaApp(
      preferences: getIt<PreferencesViewModel>(),
      router: createRouter(session),
    ),
  );
}
