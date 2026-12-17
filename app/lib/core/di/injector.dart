import 'dart:ui' show PlatformDispatcher;

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories/adjustment_repository.dart';
import '../../data/repositories/auth_repository.dart';
import '../../data/repositories/company_repository.dart';
import '../../data/repositories/journey_repository.dart';
import '../../data/repositories/settings_repository.dart';
import '../../data/services/adjustment_service.dart';
import '../../data/services/auth_service.dart';
import '../../data/services/company_service.dart';
import '../../data/services/journey_service.dart';
import '../../data/services/time_zone_service.dart';
import '../../data/services/token_storage.dart';
import '../../ui/core/view_models/preferences_view_model.dart';
import '../../ui/core/view_models/session_view_model.dart';
import '../../ui/features/adjustments/view_models/adjustments_view_model.dart';
import '../../ui/features/adjustments/view_models/new_adjustment_view_model.dart';
import '../../ui/features/auth/view_models/login_view_model.dart';
import '../../ui/features/history/view_models/history_view_model.dart';
import '../../ui/features/journey/view_models/today_view_model.dart';
import '../../ui/features/settings/view_models/settings_view_model.dart';
import '../../ui/features/team/view_models/team_view_model.dart';
import '../network/api_config.dart';
import '../network/auth_interceptor.dart';

final getIt = GetIt.instance;

Future<void> setupInjector() async {
  final preferences = await SharedPreferences.getInstance();
  final dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  getIt
    ..registerSingleton<TokenStorage>(const TokenStorage())
    ..registerSingleton<SettingsRepository>(SettingsRepository(preferences))
    ..registerSingleton<AuthService>(AuthService(dio))
    ..registerSingleton<AuthRepository>(AuthRepository(getIt(), getIt()))
    ..registerSingleton<CompanyService>(CompanyService(dio))
    ..registerSingleton<CompanyRepository>(CompanyRepository(getIt()))
    ..registerSingleton<SessionViewModel>(SessionViewModel(getIt()))
    ..registerSingleton<PreferencesViewModel>(PreferencesViewModel(getIt()))
    ..registerSingleton<TimeZoneService>(const TimeZoneService())
    ..registerSingleton<JourneyService>(JourneyService(dio))
    ..registerSingleton<JourneyRepository>(
      JourneyRepository(getIt(), getIt(), getIt()),
    )
    ..registerSingleton<AdjustmentService>(AdjustmentService(dio))
    ..registerSingleton<AdjustmentRepository>(AdjustmentRepository(getIt()))
    ..registerFactory(() => AdjustmentsViewModel(getIt(), getIt()))
    ..registerFactory(() => NewAdjustmentViewModel(getIt(), getIt(), getIt()))
    ..registerFactory(() => TeamViewModel(getIt()))
    ..registerFactory(() => LoginViewModel(getIt(), getIt(), getIt()))
    ..registerFactory(() => TodayViewModel(getIt(), getIt()))
    ..registerFactory(() => HistoryViewModel(getIt()))
    ..registerFactory(() => SettingsViewModel(getIt(), getIt()));

  dio.interceptors.add(
    AuthInterceptor(
      tokenStorage: getIt(),
      languageCode: () {
        return getIt<SettingsRepository>().locale?.languageCode ??
            PlatformDispatcher.instance.locale.languageCode;
      },
      onUnauthorized: () => getIt<SessionViewModel>().signOut(),
    ),
  );
}
