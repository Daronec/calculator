import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/dialogs/app_dialog.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// Диалог выбора материала трубы
class PipeMaterialDialog extends StatelessWidget {
  /// Список доступных материалов
  final List<String> materials;
  
  /// Текущий выбранный материал (если есть)
  final String? selectedMaterial;
  
  /// Callback при выборе материала
  final void Function(String material) onMaterialSelected;

  const PipeMaterialDialog({
    required this.materials,
    this.selectedMaterial,
    required this.onMaterialSelected,
    super.key,
  });

  /// Показать диалог выбора материала
  static Future<String?> show(
    BuildContext context, {
    required List<String> materials,
    String? selectedMaterial,
  }) {
    return showDialog<String>(
      context: context,
      builder: (context) => PipeMaterialDialog(
        materials: materials,
        selectedMaterial: selectedMaterial,
        onMaterialSelected: (material) {
          Navigator.of(context).pop(material);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppDialog(
      padding: EdgeInsets.all(context.appSizesScheme.paddingHuge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок
          Text(
            l10n?.selectPipeMaterialTitle ?? 'Выберите материал трубы',
            style: AppTextStyle.t20Bold.value,
          ),
          SizedBox(height: AppSizes.double16),
          
          // Список материалов
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: materials.length,
              itemBuilder: (context, index) {
                final material = materials[index];
                final isSelected = material == selectedMaterial;
                
                return InkWell(
                  onTap: () => onMaterialSelected(material),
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
                          child: Text(
                            material,
                            style: AppTextStyle.t16.value.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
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
}

