import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/features/app/domain/services/language_settings_service.dart';
import 'package:calc/features/navigation/app_router.dart';
import 'package:calc/features/theme_mode/presentation/widgets/theme_mode_builder.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/persistence/storage/language_settings_storage.dart';
import 'package:calc/uikit/themes/app_theme_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easy_dialogs/flutter_easy_dialogs.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

/// {@template app.class}
/// Application.
/// {@endtemplate}
class App extends StatefulWidget {
  /// {@macro app.class}
  const App({
    super.key,
    this.localeNotifier,
  });

  /// ValueNotifier для обновления локали
  final ValueNotifier<Locale?>? localeNotifier;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final AppRouter _appRouter;
  late final LanguageSettingsService _languageSettingsService;
  Locale? _currentLocale;

  @override
  void initState() {
    super.initState();
    _appRouter = context.read<AppRouter>();
    _languageSettingsService = LanguageSettingsService(LanguageSettingsStorage());
    _loadLocale();
    // Подписываемся на изменения локали через ValueNotifier
    widget.localeNotifier?.addListener(_onLocaleNotifierChanged);
  }

  @override
  void dispose() {
    widget.localeNotifier?.removeListener(_onLocaleNotifierChanged);
    _appRouter.dispose();
    super.dispose();
  }

  /// Обработчик изменения локали через ValueNotifier
  void _onLocaleNotifierChanged() {
    final locale = widget.localeNotifier?.value;
    if (locale != null && mounted) {
      // Принудительно перестраиваем все дерево виджетов для полного обновления локализации
      setState(() {
        _currentLocale = locale;
      });
      debugPrint('App: локаль обновлена через ValueNotifier: ${locale.languageCode}');
    }
  }

  /// Загрузить сохраненную локаль
  Future<void> _loadLocale() async {
    try {
      final locale = await _languageSettingsService.getCurrentLocale();
      if (mounted) {
        setState(() {
          _currentLocale = locale;
        });
        // Обновляем ValueNotifier для синхронизации
        widget.localeNotifier?.value = locale;
      }
    } catch (e) {
      debugPrint('App: ошибка загрузки локали: $e');
      if (mounted) {
        final defaultLocale = const Locale('ru');
        setState(() {
          _currentLocale = defaultLocale;
        });
        // Обновляем ValueNotifier для синхронизации
        widget.localeNotifier?.value = defaultLocale;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ThemeModeBuilder(
        builder: (_, themeMode) {
        // Используем ValueListenableBuilder для обновления локали
        return ValueListenableBuilder<Locale?>(
          valueListenable: widget.localeNotifier ?? ValueNotifier<Locale?>(_currentLocale),
          builder: (context, locale, child) {
            final currentLocale = locale ?? _currentLocale ?? _localizations.firstOrNull;
            
            return MaterialApp.router(
              key: ValueKey<String>('locale_${currentLocale?.languageCode ?? 'default'}'), // Ключ для перестройки при изменении локали
              routerConfig: _appRouter.config(),
              debugShowCheckedModeBanner: false,
              title: 'Инженерный калькулятор',
              theme: AppThemeData.lightTheme,
              themeMode: themeMode,

              /// Localization.
              locale: currentLocale,
              localizationsDelegates: _localizationsDelegates,
              supportedLocales: _localizations,

              /// For snack and dialogs.
              builder: (builderContext, widget) {
                final easyDialogsBuilder = FlutterEasyDialogs.builder();

                return MediaQuery.withNoTextScaling(
                  child: SnackQueueProvider(
                    child: Overlay(
                      initialEntries: [
                        // ignore: avoid-undisposed-instances
                        OverlayEntry(builder: (overlayContext) => easyDialogsBuilder(overlayContext, widget)),
                      ],
                    ),
                  ),
                );
              },

            );
          },
        );
      }
    );
  }
}

/// Scroll behavior without thumb.
class NoThumbScrollBehavior extends ScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    if (!kIsWeb) ...{PointerDeviceKind.mouse, PointerDeviceKind.stylus, PointerDeviceKind.trackpad},
  };

  /// Scroll behavior without thumb.
  const NoThumbScrollBehavior();
}

const _localizations = [Locale('ru', 'RU'), Locale('en', 'EN')];

const _localizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];