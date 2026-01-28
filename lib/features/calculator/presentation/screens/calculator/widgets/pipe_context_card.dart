import 'package:calc/features/calculator/presentation/display/pipe_context_ui.dart';
import 'package:calc/uikit/colors/app_color_scheme.dart';
import 'package:calc/uikit/sizes/app_sizes.dart';
import 'package:calc/uikit/text/app_text_style.dart';
import 'package:flutter/material.dart';

/// Карточка контекста трубы
/// 
/// Отображает информацию о выбранной трубе (материал, размер, schedule, OD/ID).
/// Read-only, размещается между Main и Context зонами.
/// 
/// ❗ ПРАВИЛО: Pipe Context никогда не попадает в Main результат.
class PipeContextCard extends StatelessWidget {
  /// Данные контекста трубы
  final PipeContextUi context;

  /// Создать карточку контекста трубы
  /// 
  /// [context] - данные контекста трубы для отображения
  const PipeContextCard({
    super.key,
    required this.context,
  });

  @override
  Widget build(BuildContext context) {
    if (!this.context.hasData) {
      return const SizedBox.shrink();
    }

    final colorScheme = AppColorScheme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.double12),
      decoration: BoxDecoration(
        color: colorScheme.grayLight.withValues(alpha: 0.2),
        borderRadius: AppSizes.borderRadius8,
        border: Border.all(
          color: colorScheme.grayLight,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Иконка
          Icon(
            Icons.build_outlined,
            size: 20,
            color: colorScheme.grayDark,
          ),
          const SizedBox(width: AppSizes.double8),
          // Заголовок
          Text(
            'Pipe',
            style: AppTextStyle.t14Medium.value.copyWith(
              color: colorScheme.grayDark,
            ),
          ),
          const SizedBox(width: AppSizes.double16),
          // Данные в одну строку
          Expanded(
            child: Wrap(
              spacing: AppSizes.double12,
              runSpacing: AppSizes.double4,
              children: [
                _buildItem(
                  context,
                  'Material',
                  this.context.formattedMaterial,
                  colorScheme,
                ),
                _buildItem(
                  context,
                  'Size',
                  this.context.formattedSize,
                  colorScheme,
                ),
                if (this.context.schedule != null)
                  _buildItem(
                    context,
                    'Schedule',
                    this.context.schedule!,
                    colorScheme,
                  ),
                if (this.context.od != null && this.context.id != null)
                  _buildItem(
                    context,
                    'OD / ID',
                    '${this.context.od} / ${this.context.id}',
                    colorScheme,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItem(
    BuildContext context,
    String label,
    String value,
    AppColorScheme colorScheme,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '$label: ',
          style: AppTextStyle.t12.value.copyWith(
            color: colorScheme.gray,
          ),
        ),
        Text(
          value,
          style: AppTextStyle.t12Medium.value.copyWith(
            color: colorScheme.black,
          ),
        ),
      ],
    );
  }
}
