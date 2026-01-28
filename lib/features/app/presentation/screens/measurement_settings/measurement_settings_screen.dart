import 'package:auto_route/auto_route.dart';
import 'package:calc/core/architecture/presentation/base_widget.dart';
import 'package:calc/features/app/domain/entities/measurement_system.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/layout_helpers/height.dart';
import 'package:calc/uikit/layout_helpers/width.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/material.dart';

import 'measurement_settings_wm.dart';

/// {@template measurement_settings_screen.class}
/// MeasurementSettingsScreen - экран настроек единиц измерения.
/// {@endtemplate}
@RoutePage()
class MeasurementSettingsScreen extends BaseWidget<IMeasurementSettingsWM> {
  /// {@macro measurement_settings_screen.class}
  const MeasurementSettingsScreen({
    super.key,
    WidgetModelFactory wmFactory = defaultMeasurementSettingsWMFactory,
  }) : super(wmFactory);

  @override
  Widget buildDesktop(IMeasurementSettingsWM wm) {
    // TODO: implement buildDesktop
    throw UnimplementedError();
  }

  @override
  Widget buildMobile(IMeasurementSettingsWM wm) {
    return Builder(
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        if (l10n == null) {
          return const SizedBox.shrink();
        }

        return SafeArea(
          child: Scaffold(
            backgroundColor: Colors.grey[100],
            appBar: AppBar(
              title: Text(
                l10n.measurementSettingsTitle,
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
                              const Icon(Icons.straighten, color: Colors.blue),
                              const Width(8),
                              Text(
                                l10n.measurementSystemTitle,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const Height(12),
                          Text(
                            l10n.measurementSystemDescription,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Список систем измерения
                  Expanded(
                    child: ValueListenableBuilder<MeasurementSystem>(
                      valueListenable: wm.selectedSystem,
                      builder: (context, selectedSystem, child) {
                        return ListView.builder(
                          itemCount: MeasurementSystem.values.length,
                          itemBuilder: (context, index) {
                            final system = MeasurementSystem.values[index];
                            final isSelected = system == selectedSystem;

                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: isSelected ? 4 : 2,
                              color: isSelected ? Colors.deepPurple[50] : Colors.white,
                              child: ListTile(
                                contentPadding: const EdgeInsets.all(16),
                                leading: Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.deepPurple[100] : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                  child: Center(
                                    child: Text(
                                      system.symbol,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected ? Colors.deepPurple[800] : Colors.grey[600],
                                      ),
                                    ),
                                  ),
                                ),
                                title: Text(
                                  system.getLocalizedName(l10n),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isSelected ? Colors.deepPurple[800] : Colors.black,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Height(4),
                                    Text(
                                      system.getLocalizedDescription(l10n),
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: isSelected ? Colors.deepPurple[600] : Colors.grey[600],
                                      ),
                                    ),
                                    const Height(8),
                                    _buildUnitsPreview(system, l10n),
                                  ],
                                ),
                                trailing: isSelected
                                    ? Icon(
                                        Icons.check_circle,
                                        color: Colors.deepPurple[800],
                                        size: 28,
                                      )
                                    : Icon(
                                        Icons.radio_button_unchecked,
                                        color: Colors.grey[400],
                                        size: 28,
                                      ),
                                onTap: () => wm.selectMeasurementSystem(system),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Строит превью единиц измерения
  Widget _buildUnitsPreview(MeasurementSystem system, AppLocalizations l10n) {
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        _buildUnitChip('${l10n.lengthUnitLabelShort} ${system.getLengthUnit()}', Colors.blue),
        _buildUnitChip('${l10n.areaUnitLabelShort} ${system.getAreaUnit()}', Colors.green),
        _buildUnitChip('${l10n.weightUnitLabelShort} ${system.getWeightUnit()}', Colors.orange),
        _buildUnitChip('${l10n.temperatureUnitLabelShort} ${system.getTemperatureUnit()}', Colors.red),
      ],
    );
  }

  /// Строит чип с единицей измерения
  Widget _buildUnitChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
