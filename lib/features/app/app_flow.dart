import 'package:calc/features/app/app.dart';
import 'package:calc/features/app/di/app_scope.dart';
import 'package:calc/features/navigation/app_mobile_router.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:calc/features/theme_mode/presentation/theme_mode_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template app_flow.class}
/// Entry point for the application.
/// {@endtemplate}
class AppFlow extends StatefulWidget {
  /// {@macro app_flow.class}
  const AppFlow({required this.appScope, super.key});

  /// {@macro app_scope.class}
  final IAppScope appScope;

  @override
  State<AppFlow> createState() => _AppFlowState();
}

class _AppFlowState extends State<AppFlow> {
  final ValueNotifier<Locale?> _localeNotifier = ValueNotifier<Locale?>(null);

  @override
  void dispose() {
    _localeNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<IAppScope>(create: (_) => widget.appScope),
        ChangeNotifierProvider<AppRouter>(create: (_) => AppMobileRouter()),
        ValueListenableProvider<Locale?>.value(value: _localeNotifier),
        // Предоставляем ValueNotifier через InheritedProvider для доступа из SettingsWM
        InheritedProvider<ValueNotifier<Locale?>>.value(
          value: _localeNotifier,
        ),
      ],
      child: ThemeModeProvider(
        child: App(
          localeNotifier: _localeNotifier,
        ),
      ),
    );
  }
}
