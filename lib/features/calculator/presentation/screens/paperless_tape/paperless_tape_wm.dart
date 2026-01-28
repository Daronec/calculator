import 'package:calc/common/utils/snack_queue/presentation/snack_queue_provider.dart';
import 'package:calc/core/architecture/presentation/base_widget_model.dart';
import 'package:calc/features/calculator/di/calculator_scope.dart';
import 'package:calc/features/calculator/presentation/screens/paperless_tape/paperless_tape_model.dart';
import 'package:calc/features/calculator/presentation/screens/paperless_tape/paperless_tape_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// DI factory for [PaperlessTapeWM].
PaperlessTapeWM defaultPaperlessTapeWMFactory(BuildContext context) {
  final scope = context.read<ICalculatorScope>();
  final snackController = SnackQueueProvider.of(context);
  return PaperlessTapeWM(
    PaperlessTapeModel(paperlessTapeService: scope.paperlessTapeService),
    snackController: snackController,
  );
}

/// Interface for [PaperlessTapeWM].
abstract interface class IPaperlessTapeWM implements IBaseWidgetModel {
  /// Записи ленты.
  ValueNotifier<List<String>> get entries;

  /// Загрузить записи из ленты.
  void loadEntries();

  /// Очистить ленту.
  void clearTape();

  /// Получить количество записей.
  int get entryCount;

  /// Проверить, пуста ли лента.
  bool get isEmpty;
}

/// {@template paperless_tape_wm.class}
/// [WidgetModel] для [PaperlessTapeScreen].
/// {@endtemplate}
final class PaperlessTapeWM
    extends BaseWidgetModel<PaperlessTapeScreen, PaperlessTapeModel>
    implements IPaperlessTapeWM {
  @override
  late final ValueNotifier<List<String>> entries = ValueNotifier<List<String>>([]);

  /// {@macro paperless_tape_wm.class}
  PaperlessTapeWM(super._model, {required super.snackController});

  @override
  void initWidgetModel() {
    super.initWidgetModel();
    loadEntries();
  }

  @override
  void loadEntries() {
    final result = model.getEntries();
    print('PaperlessTapeWM: загружено записей: ${result.length}');
    print('PaperlessTapeWM: записи: $result');
    entries.value = result;
  }

  @override
  void clearTape() {
    model.clearTape();
    entries.value = [];
  }

  @override
  int get entryCount => model.entryCount;

  @override
  bool get isEmpty => model.isEmpty;
}
