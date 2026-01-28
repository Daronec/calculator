import 'package:calc/features/calculator/domain/services/paperless_tape_service.dart';
import 'package:elementary/elementary.dart';
import 'package:flutter/foundation.dart';

/// {@template paperless_tape_model.class}
/// [ElementaryModel] для [PaperlessTapeScreen].
/// {@endtemplate}
final class PaperlessTapeModel extends ElementaryModel {
  final IPaperlessTapeService _paperlessTapeService;

  /// {@macro paperless_tape_model.class}
  PaperlessTapeModel({
    required IPaperlessTapeService paperlessTapeService,
    super.errorHandler,
  }) : _paperlessTapeService = paperlessTapeService;

  /// Получить записи из ленты.
  List<String> getEntries() {
    return _paperlessTapeService.getEntries();
  }

  /// Очистить ленту.
  void clearTape() {
    _paperlessTapeService.clear();
    debugPrint('Лента очищена');
  }

  /// Получить количество записей.
  int get entryCount => _paperlessTapeService.entryCount;

  /// Проверить, пуста ли лента.
  bool get isEmpty => _paperlessTapeService.isEmpty;
}
