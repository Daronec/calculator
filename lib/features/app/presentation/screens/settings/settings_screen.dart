import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:calc/uikit/layout_helpers/width.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import 'settings_wm.dart';

/// {@template settings_screen.class}
/// SettingsScreen - экран настроек приложения.
/// {@endtemplate}
@RoutePage()
class SettingsScreen extends BaseWidget<ISettingsWM> {
  /// {@macro settings_screen.class}
  const SettingsScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultSettingsWMFactory,
  }) : super(wmFactory);

  @override
  Widget buildDesktop(ISettingsWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(ISettingsWM wm) {
    return Builder(
      builder: (context) => SafeArea(
        child: Scaffold(
          backgroundColor: Colors.grey[100],
          appBar: AppBar(
            title: Text(
              wm.l10n.settingsTitle,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            backgroundColor: Colors.deepPurple[800],
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: wm.goBack,
            ),
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Информационная карточка
                Card(
                  margin: const EdgeInsets.only(bottom: 20),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.settings, color: Colors.blue),
                            const Width(8),
                            Text(
                              wm.l10n.settingsTitle,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Height(12),
                        Text(
                          wm.l10n.settingsDescription,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ),

                // Язык
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ExpansionTile(
                    leading: const Icon(Icons.language, color: Colors.blue),
                    title: Text(
                      wm.l10n.languageTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: ValueListenableBuilder<Locale>(
                      valueListenable: wm.selectedLocale,
                      builder: (context, locale, child) {
                        return Text(
                          wm.l10n.getLanguageName(locale.languageCode),
                          style: const TextStyle(fontSize: 14),
                        );
                      },
                    ),
                    children: [
                      ValueListenableBuilder<Locale>(
                        valueListenable: wm.selectedLocale,
                        builder: (context, selectedLocale, child) {
                          return Column(
                            children: wm.getAvailableLocales().map((locale) {
                              final isSelected = locale.languageCode == selectedLocale.languageCode;
                              return ListTile(
                                leading: Icon(
                                  isSelected ? Icons.check_circle : Icons.radio_button_unchecked,
                                  color: isSelected ? Colors.deepPurple[800] : Colors.grey[400],
                                ),
                                title: Text(
                                  wm.l10n.getLanguageName(locale.languageCode),
                                  style: TextStyle(
                                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                    color: isSelected ? Colors.deepPurple[800] : Colors.black,
                                  ),
                                ),
                                subtitle: Text(
                                  wm.l10n.getLanguageDescription(locale.languageCode),
                                  style: TextStyle(
                                    color: isSelected ? Colors.deepPurple[600] : Colors.grey[600],
                                  ),
                                ),
                                onTap: () => wm.selectLocale(locale),
                              );
                            }).toList(),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                // Единицы измерения
                Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    leading: const Icon(Icons.straighten, color: Colors.green),
                    title: Text(
                      wm.l10n.measurementSettingsTitle,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(
                      wm.l10n.measurementSystemDescription,
                      style: const TextStyle(fontSize: 14),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: wm.openMeasurementSettings,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

