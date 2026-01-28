import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/dialogs/app_dialog.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// Диалог выбора типа отвода трубы
class ElbowTypeDialog extends StatelessWidget {
  /// Список доступных типов отводов
  final List<String> elbowTypes;
  
  /// Текущий выбранный тип отвода (если есть)
  final String? selectedElbowType;
  
  /// Callback при выборе типа отвода
  final void Function(String elbowType) onElbowTypeSelected;

  const ElbowTypeDialog({
    required this.elbowTypes,
    this.selectedElbowType,
    required this.onElbowTypeSelected,
    super.key,
  });

  /// Показать диалог выбора типа отвода
  static Future<String?> show(
    BuildContext context, {
    required List<String> elbowTypes,
    String? selectedElbowType,
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) => ElbowTypeDialog(
        elbowTypes: elbowTypes,
        selectedElbowType: selectedElbowType,
        onElbowTypeSelected: (elbowType) {
          Navigator.of(context).pop(elbowType);
        },
      ),
    );
  }

  /// Форматирование названия типа отвода для отображения
  String _formatElbowTypeName(String type) {
    switch (type.toUpperCase()) {
      case 'LONG_RADIUS':
        return 'Long Radius (LR)';
      case 'SHORT_RADIUS':
        return 'Short Radius (SR)';
      default:
        return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppDialog(
      padding: EdgeInsets.all(context.appSizesScheme.paddingHuge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок
          Text(
            'Выберите тип отвода',
            style: AppTextStyle.t20Bold.value,
          ),
          SizedBox(height: AppSizes.double16),
          
          // Описание
          Text(
            'Тип отвода влияет на радиус изгиба и используется в расчетах отводов (Offset, Run, Travel).',
            style: AppTextStyle.t14.value,
          ),
          SizedBox(height: AppSizes.double16),
          
          // Список типов отводов
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: elbowTypes.length,
              itemBuilder: (context, index) {
                final elbowType = elbowTypes[index];
                final isSelected = elbowType == selectedElbowType;
                
                return InkWell(
                  onTap: () => onElbowTypeSelected(elbowType),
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
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatElbowTypeName(elbowType),
                                style: AppTextStyle.t16.value.copyWith(
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                              SizedBox(height: AppSizes.double4),
                              Text(
                                _getElbowTypeDescription(elbowType),
                                style: AppTextStyle.t12.value.copyWith(
                                  color: context.appColorScheme.grayDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check_circle,
                            color: context.appColorScheme.blue,
                            size: AppSizes.double24,
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Получить описание типа отвода
  String _getElbowTypeDescription(String type) {
    switch (type.toUpperCase()) {
      case 'LONG_RADIUS':
        return 'Длинный радиус (1.5D) - стандартный тип отвода';
      case 'SHORT_RADIUS':
        return 'Короткий радиус (1D) - компактный тип отвода';
      default:
        return '';
    }
  }
}

