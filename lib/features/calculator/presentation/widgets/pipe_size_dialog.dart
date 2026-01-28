import 'package:calc/features/calculator/domain/services/pipe_data_service.dart';
import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/dialogs/app_dialog.dart';
import 'package:calc/uikit/fields/widgets/common/app_text_field.dart';
import 'package:calc/uikit/layout_helpers/width.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';

/// Диалог выбора размера трубы
class PipeSizeDialog extends StatelessWidget {
  /// Список доступных размеров
  final List<double> sizes;

  /// Текущий выбранный размер (если есть)
  final double? selectedSize;

  /// Материал трубы
  final String material;

  /// Сервис данных о трубах
  final IPipeDataService pipeDataService;

  /// Callback при выборе размера
  final void Function(double size) onSizeSelected;

  const PipeSizeDialog({
    required this.sizes,
    this.selectedSize,
    required this.material,
    required this.pipeDataService,
    required this.onSizeSelected,
    super.key,
  });

  /// Показать диалог выбора размера
  static Future<double?> show(BuildContext context, {
    required List<double> sizes,
    double? selectedSize,
    required String material,
    required IPipeDataService pipeDataService,
  }) {
    return showDialog<double>(
      context: context,
      builder: (context) =>
          PipeSizeDialog(
            sizes: sizes,
            selectedSize: selectedSize,
            material: material,
            pipeDataService: pipeDataService,
            onSizeSelected: (size) {
              Navigator.of(context).pop(size);
            },
          ),
    );
  }

  /// Форматирование размера для отображения
  String _formatSize(double size) {
    // Если размер целое число, показываем без десятичной части
    if (size == size.toInt()) {
      return '${size.toInt()}"';
    }
    return '$size"';
  }

  /// Форматирование числа для отображения (с ограничением знаков после запятой)
  String _formatNumber(double value, {int decimals = 2}) {
    if (value == value.toInt()) {
      return value.toInt().toString();
    }
    return value.toStringAsFixed(decimals);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StatefulBuilder(
      builder: (context, setState) {
        // Сохраняем состояние в замыкании
        final filterNotifier = ValueNotifier<String>('');
        final controller = TextEditingController();
        
        // Очистка при dispose
        // Note: в StatefulBuilder нет dispose, но контроллер будет очищен при закрытии диалога

        return AppDialog(
          padding: EdgeInsets.all(context.appSizesScheme.paddingHuge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Заголовок
              Text(
                l10n?.selectPipeSizeTitle ?? 'Выберите размер трубы',
                style: AppTextStyle.t20Bold.value,
              ),
              SizedBox(height: AppSizes.double16),

              // Поле фильтрации
              AppTextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: l10n?.pipeSizeSearch ?? 'Поиск',
                  hintText: l10n?.pipeSizeSearchHint ??
                      'Введите размер для поиска',
                  prefixIcon: Icon(
                    Icons.search,
                    color: context.appColorScheme.gray,
                  ),
                ),
                onChanged: (value) {
                  filterNotifier.value = value;
                },
              ),

              SizedBox(height: AppSizes.double16),

              // Разделитель
              Divider(height: AppSizes.double16),

              // Список размеров с фильтрацией
              ValueListenableBuilder<String>(
                valueListenable: filterNotifier,
                builder: (context, filterText, _) {
                  // Фильтрация размеров
                  final filteredSizes = filterText.isEmpty
                      ? sizes
                      : sizes.where((size) {
                          final sizeStr = _formatSize(size).toLowerCase();
                          final filterLower = filterText.toLowerCase();
                          return sizeStr.contains(filterLower);
                        }).toList();

                  return Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: filteredSizes.length,
                      itemBuilder: (context, index) {
                        final size = filteredSizes[index];
                        final isSelected = size == selectedSize;
                        final pipeSpec = pipeDataService.lookupPipe(material, size);

                        return InkWell(
                          onTap: () => onSizeSelected(size),
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: AppSizes.double16,
                              vertical: AppSizes.double12,
                            ),
                            margin: EdgeInsets.only(bottom: AppSizes.double8),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.appColorScheme.blue.withOpacity(0.1)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(AppSizes.double8),
                              border: Border.all(
                                color: isSelected
                                    ? context.appColorScheme.blue
                                    : context.appColorScheme.gray,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Основной размер
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      width: AppSizes.double68,
                                      child: Text(
                                        _formatSize(size),
                                        style: AppTextStyle.t24.value.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    // Дополнительная информация о трубе
                                    if (pipeSpec != null) ...[
                                      Width(AppSizes.double12),
                                      Expanded(
                                        child: Text(
                                          '${l10n?.pipeSizeOd ?? 'OD:'} ${_formatNumber(pipeSpec.odInch)}" | '
                                          '${l10n?.pipeSizeId ?? 'ID:'} ${_formatNumber(pipeSpec.idInch)}" | '
                                          '${l10n?.pipeSizeThickness ?? 'Толщина:'} ${_formatNumber(pipeSpec.thkInch)}" | '
                                          '${l10n?.pipeSizeWeight ?? 'Вес:'} ${_formatNumber(pipeSpec.poundPerFoot)} ${l10n?.pipeSizeWeightUnit ?? 'lb/ft'}',
                                          style: AppTextStyle.t14.value,
                                        ),
                                      ),
                                    ],
                                    if (isSelected)
                                      Icon(
                                        Icons.check_circle,
                                        color: context.appColorScheme.blue,
                                        size: AppSizes.double20,
                                      ),
                                  ],
                                ),

                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

