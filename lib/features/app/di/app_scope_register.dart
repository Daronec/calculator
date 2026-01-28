import 'package:calc/common/utils/logger/log_writer.dart';
import 'package:calc/config/app_config.dart';
import 'package:calc/config/environment/environment.dart';
import 'package:calc/features/app/di/app_scope.dart';
import 'package:calc/shared/services/ad_display_service.dart';
import 'package:calc/shared/services/subscription_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:surf_logger/surf_logger.dart' as surf_logger;

/// {@template app_scope_register.class}
/// Creates and initializes AppScope.
/// {@endtemplate}
final class AppScopeRegister {
  /// {@macro app_scope_register.class}
  const AppScopeRegister();

  /// Create scope.
  Future<IAppScope> createScope(Environment env) async {
    final sharedPreferences = await SharedPreferences.getInstance();

    final appConfig = const AppConfig();

    // ----------  Logger  --------------
    final surfLogger = surf_logger.Logger.withStrategies({});
    final logger = LogWriter(surfLogger);

    // ----------  Реклама  --------------
    final subscriptionService = SubscriptionService();
    final adDisplayService = AdDisplayService();

    // Создание scope
    final scope = AppScope(
      logger: logger,
      env: env,
      appConfig: appConfig,
      sharedPreferences: sharedPreferences,
    );

    // Инициализация сервисов после создания scope
    await subscriptionService.initialize();
    await adDisplayService.initialize(env);

    return scope;
  }
}
