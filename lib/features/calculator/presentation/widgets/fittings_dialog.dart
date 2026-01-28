import 'package:calc/features/calculator/domain/fittings/fitting_spec.dart';
import 'package:calc/features/calculator/domain/fittings/fittings_catalog.dart';
import 'package:calc/uikit/dialogs/app_dialog.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/sizes/app_sizes_scheme.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// Диалог выбора фитингов для v1.3
class FittingsDialog extends StatefulWidget {
  /// Каталог фитингов
  final FittingsCatalog catalog;

  /// Выбранные фитинги
  final List<FittingSpec> selectedFittings;

  const FittingsDialog({
    required this.catalog,
    this.selectedFittings = const [],
    super.key,
  });

  /// Показать диалог выбора фитингов
  static Future<List<FittingSpec>?> show(
    BuildContext context, {
    required FittingsCatalog catalog,
    List<FittingSpec> selectedFittings = const [],
  }) {
    return showDialog<List<FittingSpec>>(
      context: context,
      builder: (context) => FittingsDialog(
        catalog: catalog,
        selectedFittings: selectedFittings,
      ),
    );
  }

  @override
  State<FittingsDialog> createState() => _FittingsDialogState();
}

class _FittingsDialogState extends State<FittingsDialog> {
  late List<FittingSpec> _selectedFittings;

  @override
  void initState() {
    super.initState();
    _selectedFittings = List<FittingSpec>.from(widget.selectedFittings);
  }

  void _toggleFitting(FittingSpec fitting) {
    setState(() {
      final index = _selectedFittings.indexWhere(
        (f) =>
            f.type == fitting.type &&
            f.variant == fitting.variant &&
            f.angleDeg == fitting.angleDeg,
      );

      if (index >= 0) {
        _selectedFittings.removeAt(index);
      } else {
        _selectedFittings.add(fitting);
      }
    });
  }

  bool _isSelected(FittingSpec fitting) {
    return _selectedFittings.any(
      (f) =>
          f.type == fitting.type &&
          f.variant == fitting.variant &&
          f.angleDeg == fitting.angleDeg,
    );
  }

  String _getTypeDisplayName(String type) {
    switch (type) {
      case 'elbow':
        return 'Отводы';
      case 'tee':
        return 'Тройники';
      case 'valve':
        return 'Клапаны';
      case 'entrance':
        return 'Вход';
      case 'exit':
        return 'Выход';
      default:
        return type.toUpperCase();
    }
  }

  String _getFittingDisplayName(FittingSpec fitting) {
    final angle = fitting.angleDeg != null ? ' ${fitting.angleDeg}°' : '';
    final variant = fitting.variant.replaceAll('_', ' ');
    return '${fitting.type}$angle ($variant)';
  }

  @override
  Widget build(BuildContext context) {
    final types = widget.catalog.getAvailableTypes();

    return AppDialog(
      padding: EdgeInsets.all(context.appSizesScheme.paddingHuge),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Заголовок
          Text(
            'Выберите фитинги',
            style: AppTextStyle.t20Bold.value,
          ),
          SizedBox(height: AppSizes.double16),

          // Список фитингов по типам
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: types.length,
              itemBuilder: (context, typeIndex) {
                final type = types[typeIndex];
                final fittings = widget.catalog.listByType(type);

                return ExpansionTile(
                  title: Text(
                    _getTypeDisplayName(type),
                    style: AppTextStyle.t16Medium.value,
                  ),
                  children: fittings.map((fitting) {
                    final selected = _isSelected(fitting);
                    return CheckboxListTile(
                      title: Text(_getFittingDisplayName(fitting)),
                      subtitle: Text('K = ${fitting.k}'),
                      value: selected,
                      onChanged: (_) => _toggleFitting(fitting),
                      dense: true,
                    );
                  }).toList(),
                );
              },
            ),
          ),

          SizedBox(height: AppSizes.double16),

          // Кнопки
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(null),
                child: const Text('Отмена'),
              ),
              SizedBox(width: AppSizes.double8),
              ElevatedButton(
                onPressed: () => Navigator.of(context).pop(_selectedFittings),
                child: const Text('Применить'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
