import 'package:calc/common/utils/logger/i_log_writer.dart';
import 'package:calc/config/app_config.dart';
import 'package:calc/config/environment/environment.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// {@template app_scope.class}
/// Scope of dependencies which are needed through the whole app's life.
/// {@endtemplate}
final class AppScope implements IAppScope {
  @override
  final Environment env;

  @override
  final AppConfig appConfig;

  @override
  final SharedPreferences sharedPreferences;

  @override
  final ILogWriter logger;

  /// {@macro app_scope.class}
  const AppScope({
    required this.env,
    required this.appConfig,
    required this.sharedPreferences,
    required this.logger,
  });
}

/// {@macro app_scope.class}
abstract interface class IAppScope {
  /// Environment.
  Environment get env;

  /// App configuration.
  AppConfig get appConfig;

  /// Shared preferences.
  SharedPreferences get sharedPreferences;

  /// Logger.
  ILogWriter get logger;
}
