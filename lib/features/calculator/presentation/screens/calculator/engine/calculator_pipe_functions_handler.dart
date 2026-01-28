import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_data_service.dart';
import 'package:calc/features/calculator/presentation/display/derived_models.dart';
import 'package:flutter/foundation.dart';
import 'package:calc/features/calculator/domain/entities/pipe_spec.dart';

/// Обработчик функций труб (Offset, Run, Travel, Pipe Material, Pipe Size)
class CalculatorPipeFunctionsHandler {
  final IPipeBendService _pipeBendService;
  final IPipeDataService _pipeDataService;
  final ICalculatorDisplayService _displayService;

  // Хранение значений для расчетов отводов
  double? storedRun;
  double? storedOffset;
  double? storedTravel;
  double? storedAngle; // Угол изгиба, вычисленный из Offset/Run (в градусах)

  // Хранение данных о текущей трубе
  String? currentPipeMaterial;
  double? currentPipeSize;
  PipeSpec? currentPipeSpec;

  // Хранение типа отвода
  String? currentElbowType; // LONG_RADIUS или SHORT_RADIUS

  // Хранение угла поворота (Roll)
  double? currentRollAngle; // Угол поворота трубы вокруг своей оси в градусах

  // Хранение зазора сварщика (Welder's Gap)
  double? storedGap; // Зазор между концами труб для сварки

  // Хранение значения Cutback (TO - Take Out)
  double? storedCutback; // Значение TO (Take Out) для расчета CUT

  CalculatorPipeFunctionsHandler({
    required IPipeBendService pipeBendService,
    required IPipeDataService pipeDataService,
    required ICalculatorDisplayService displayService,
  }) : _pipeBendService = pipeBendService,
       _pipeDataService = pipeDataService,
       _displayService = displayService;

  /// Форматирование результата
  String _formatResult(double value) {
    return _displayService.formatResult(value);
  }

  /// Сброс всех сохраненных значений
  void reset() {
    storedRun = null;
    storedOffset = null;
    storedTravel = null;
    storedAngle = null;
    storedCutback = null;
    // Сбрасываем данные о трубе
    currentPipeMaterial = null;
    currentPipeSize = null;
    currentPipeSpec = null;
    currentElbowType = null;
    currentRollAngle = null;
    storedGap = null;
  }

  /// Offset - вычисление отвода (подъема)
  /// Сохраняет значение OFST и вычисляет TRAV, если есть RUN
  void handleOffset({
    required double value,
    required void Function(String) setResult,
    required void Function(String) setCurrentUnit,
    required void Function(String) setError,
    required void Function() clearExpression,
    required void Function() updateDisplay,
    String? errorText,
  }) {
    final error = errorText ?? 'Error';
    try {
      debugPrint(
        'handleOffset: начало, value=$value, storedRun=$storedRun, storedTravel=$storedTravel',
      );
      storedOffset = value;

      // Если есть сохраненный RUN, вычисляем TRAV и угол
      if (storedRun != null) {
        if (storedRun == 0) {
          clearExpression();
          setResult(error);
          setError('RUN должен быть больше нуля'); // TODO: локализовать
          setCurrentUnit('');
          updateDisplay();
          return;
        }
        print('handleOffset: вычисляем угол для RUN=${storedRun}, OFST=$value');
        final travel = _pipeBendService.calculateTravelFromRunOffset(
          run: storedRun!,
          offset: value,
        );
        final angle = _pipeBendService.calculateAngleFromRunOffset(
          run: storedRun!,
          offset: value,
        );
        storedTravel = travel;
        storedAngle = angle; // Сохраняем вычисленный угол
        print('handleOffset: вычисленный угол = $angle°');

        setResult('${_formatResult(travel)}"');
        // Отображаем все введённые и вычисленные значения в currentUnit для контекста
        setCurrentUnit(
          'RUN: ${_formatResult(storedRun!)}, OFST: ${_formatResult(value)}, TRAV: ${_formatResult(travel)}, Angle: ${_formatResult(angle)}°',
        );
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Geometry',
            items: [
              DerivedItem(label: 'Angle', value: '${_formatResult(angle)}°'),
            ],
          ),
        ]);
      } else if (storedTravel != null) {
        // Есть TRAV и OFST, вычисляем RUN и угол
        // Проверяем валидность данных перед вычислением
        if (value >= storedTravel!) {
          clearExpression();
          setResult(error);
          setError(
            'OFST ($value") не может быть больше или равен TRAV (${_formatResult(storedTravel!)})"',
          );
          setCurrentUnit('Ошибка: OFST >= TRAV');
          updateDisplay();
          return;
        }

        final run = _pipeBendService.calculateRunFromTravelOffset(
          travel: storedTravel!,
          offset: value,
        );
        final angle = _pipeBendService.calculateAngleFromRunOffset(
          run: run,
          offset: value,
        );
        storedRun = run;
        storedAngle = angle; // Сохраняем вычисленный угол
        // storedTravel уже установлен

        setResult('${_formatResult(run)}"');
        // Отображаем все введённые и вычисленные значения в currentUnit для контекста
        setCurrentUnit(
          'TRAV: ${_formatResult(storedTravel!)}, OFST: ${_formatResult(value)}, RUN: ${_formatResult(run)}, Angle: ${_formatResult(angle)}°',
        );
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Geometry',
            items: [
              DerivedItem(label: 'Angle', value: '${_formatResult(angle)}°'),
            ],
          ),
        ]);
      } else {
        // Просто сохраняем значение OFST
        final formattedValue = _formatResult(value);
        final unitText = 'OFST: $formattedValue"';
        debugPrint(
          'handleOffset: просто сохраняем OFST, value=$value, formattedValue=$formattedValue, unitText=$unitText',
        );
        setResult(formattedValue);
        setCurrentUnit(unitText);
        debugPrint('handleOffset: установлен currentUnit=$unitText');
      }

      clearExpression();
      updateDisplay();
      debugPrint('handleOffset: завершено успешно');
    } catch (e, stackTrace) {
      debugPrint('handleOffset: ОШИБКА - $e');
      debugPrint('handleOffset: stackTrace - $stackTrace');
      setResult(error);

      // Формируем понятное сообщение об ошибке
      String errorMessage = 'Ошибка вычисления Offset';
      if (e.toString().contains('OFST не может быть больше или равен TRAV')) {
        errorMessage = 'OFST не может быть >= TRAV';
        if (storedTravel != null) {
          setCurrentUnit(
            'Ошибка: OFST ($value") >= TRAV (${_formatResult(storedTravel!)})"',
          );
        } else {
          setCurrentUnit('Ошибка: OFST >= TRAV');
        }
      } else if (e.toString().contains('RUN должен быть больше нуля')) {
        errorMessage = 'RUN должен быть > 0';
        setCurrentUnit('Ошибка: RUN <= 0');
      } else {
        setCurrentUnit('Ошибка вычисления');
      }

      setError('$errorMessage: $e'); // TODO: локализовать
      updateDisplay();
    }
  }

  /// Run - ввод или вычисление длины
  /// Сохраняет значение RUN и вычисляет TRAV, если есть OFST
  void handleRun({
    required double value,
    required void Function(String) setResult,
    required void Function(String) setCurrentUnit,
    required void Function(String) setError,
    required void Function() clearExpression,
    required void Function() updateDisplay,
    String? errorText,
  }) {
    final error = errorText ?? 'Ошибка';
    try {
      storedRun = value;

      // Если есть сохраненный OFST, вычисляем TRAV и угол
      if (storedOffset != null) {
        if (value == 0) {
          setResult('Ошибка');
          setError('RUN должен быть больше нуля');
          setCurrentUnit('');
          updateDisplay();
          return;
        }
        print('handleRun: вычисляем угол для RUN=$value, OFST=${storedOffset}');
        final travel = _pipeBendService.calculateTravelFromRunOffset(
          run: value,
          offset: storedOffset!,
        );
        final angle = _pipeBendService.calculateAngleFromRunOffset(
          run: value,
          offset: storedOffset!,
        );
        storedTravel = travel;
        storedAngle = angle; // Сохраняем вычисленный угол
        print('handleRun: вычисленный угол = $angle°');

        setResult('${_formatResult(travel)}"');
        // Отображаем все введённые и вычисленные значения в currentUnit для контекста
        setCurrentUnit(
          'RUN: ${_formatResult(value)}, OFST: ${_formatResult(storedOffset!)}, TRAV: ${_formatResult(travel)}, Angle: ${_formatResult(angle)}°',
        );
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Geometry',
            items: [
              DerivedItem(label: 'Angle', value: '${_formatResult(angle)}°'),
            ],
          ),
        ]);
      } else if (storedTravel != null) {
        // Есть TRAV и RUN, вычисляем OFST и угол
        if (value == 0) {
          setResult('Ошибка');
          setError('RUN должен быть больше нуля');
          setCurrentUnit('');
          updateDisplay();
          return;
        }
        final offset = _pipeBendService.calculateOffsetFromTravelRun(
          travel: storedTravel!,
          run: value,
        );
        final angle = _pipeBendService.calculateAngleFromRunOffset(
          run: value,
          offset: offset,
        );
        storedOffset = offset;
        storedAngle = angle; // Сохраняем вычисленный угол
        // storedTravel уже установлен

        setResult('${_formatResult(offset)}"');
        // Отображаем все введённые и вычисленные значения в currentUnit для контекста
        setCurrentUnit(
          'TRAV: ${_formatResult(storedTravel!)}, RUN: ${_formatResult(value)}, OFST: ${_formatResult(offset)}, Angle: ${_formatResult(angle)}°',
        );
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Geometry',
            items: [
              DerivedItem(label: 'Angle', value: '${_formatResult(angle)}°'),
            ],
          ),
        ]);
      } else {
        // Просто сохраняем значение RUN
        setResult(_formatResult(value));
        setCurrentUnit('RUN: ${_formatResult(value)}"');
      }

      clearExpression();
      updateDisplay();
    } catch (e) {
      setResult(error);
      setError('Ошибка вычисления Run: $e'); // TODO: локализовать
      setCurrentUnit('');
      updateDisplay();
    }
  }

  /// Travel - ввод или вычисление отклонения (диагонали)
  /// Вычисляет недостающие значения, если есть два из трех (RUN, OFST, TRAV)
  void handleTravel({
    required double value,
    required void Function(String) setResult,
    required void Function(String) setCurrentUnit,
    required void Function(String) setError,
    required void Function() clearExpression,
    required void Function() updateDisplay,
    String? errorText,
  }) {
    final error = errorText ?? 'Ошибка';
    try {
      // Если есть и RUN и OFST, проверяем вычисленный TRAV
      if (storedRun != null && storedOffset != null) {
        final travel = _pipeBendService.calculateTravelFromRunOffset(
          run: storedRun!,
          offset: storedOffset!,
        );
        final angle = _pipeBendService.calculateAngleFromRunOffset(
          run: storedRun!,
          offset: storedOffset!,
        );
        storedTravel = travel;
        storedAngle = angle; // Сохраняем вычисленный угол

        setResult('${_formatResult(travel)}"');
        // Отображаем все введённые и вычисленные значения в currentUnit для контекста
        setCurrentUnit(
          'RUN: ${_formatResult(storedRun!)}, OFST: ${_formatResult(storedOffset!)}, TRAV: ${_formatResult(travel)}, Angle: ${_formatResult(angle)}°',
        );
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Geometry',
            items: [
              DerivedItem(label: 'Angle', value: '${_formatResult(angle)}°'),
            ],
          ),
        ]);
      } else if (storedRun != null) {
        // Есть RUN и TRAV, вычисляем OFST и угол
        final offset = _pipeBendService.calculateOffsetFromTravelRun(
          travel: value,
          run: storedRun!,
        );
        final angle = _pipeBendService.calculateAngleFromRunOffset(
          run: storedRun!,
          offset: offset,
        );
        storedOffset = offset;
        storedTravel = value;
        storedAngle = angle; // Сохраняем вычисленный угол

        setResult('${_formatResult(offset)}"');
        // Отображаем все введённые и вычисленные значения в currentUnit для контекста
        setCurrentUnit(
          'TRAV: ${_formatResult(value)}, RUN: ${_formatResult(storedRun!)}, OFST: ${_formatResult(offset)}, Angle: ${_formatResult(angle)}°',
        );
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Geometry',
            items: [
              DerivedItem(label: 'Angle', value: '${_formatResult(angle)}°'),
            ],
          ),
        ]);
      } else if (storedOffset != null) {
        // Есть OFST и TRAV, вычисляем RUN и угол
        final run = _pipeBendService.calculateRunFromTravelOffset(
          travel: value,
          offset: storedOffset!,
        );
        final angle = _pipeBendService.calculateAngleFromRunOffset(
          run: run,
          offset: storedOffset!,
        );
        storedRun = run;
        storedTravel = value;
        storedAngle = angle; // Сохраняем вычисленный угол

        setResult('${_formatResult(run)}"');
        // Отображаем все введённые и вычисленные значения в currentUnit для контекста
        setCurrentUnit(
          'TRAV: ${_formatResult(value)}, OFST: ${_formatResult(storedOffset!)}, RUN: ${_formatResult(run)}, Angle: ${_formatResult(angle)}°',
        );
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Geometry',
            items: [
              DerivedItem(label: 'Angle', value: '${_formatResult(angle)}°'),
            ],
          ),
        ]);
      } else {
        // Только TRAV, просто сохраняем (контекст ввода, не результат расчёта)
        storedTravel = value;
        final formattedValue = _formatResult(value);
        debugPrint(
          'handleTravel: просто сохраняем TRAV, value=$value, formattedValue=$formattedValue',
        );
        setResult(formattedValue);
        // Это контекст ввода, а не результат расчёта, поэтому можно оставить в currentUnit
        setCurrentUnit('TRAV: $formattedValue"');
        debugPrint(
          'handleTravel: установлен result=$formattedValue, currentUnit=TRAV: $formattedValue"',
        );
      }

      // Не вызываем clearExpression(), так как он перезаписывает result.value
      // Выражение очищается в handleTravel в calculator_special_functions_handler
      updateDisplay();
    } catch (e) {
      setResult(error);
      setError('Ошибка вычисления Travel: $e'); // TODO: локализовать
      setCurrentUnit('');
      updateDisplay();
    }
  }

  /// Pipe Material - выбор материала трубы
  /// Показывает список доступных материалов и позволяет выбрать один
  void handlePipeMaterial({
    required void Function(String) setResult,
    required void Function(String) setCurrentUnit,
    required void Function(String) setError,
    required void Function() clearExpression,
    required void Function() updateDisplay,
    String? errorText,
    String? materialLabel,
    String? materialSizeLabel,
    String? materialAvailableLabel,
  }) {
    final error = errorText ?? 'Ошибка';
    try {
      final availableMaterials = _pipeDataService.getAvailableMaterials();

      if (availableMaterials.isEmpty) {
        setResult(error);
        setError('База данных не загружена'); // TODO: локализовать
        setCurrentUnit('');
        updateDisplay();
        return;
      }

      // ❗ КОНТРАКТ: Материал трубы НЕ должен попадать в main result
      // Материал - это контекст, он должен быть только в secondary/derived
      // Не устанавливаем setResult(currentPipeMaterial!)
      // Вместо этого обновляем secondary через display service
      
      // Если материал уже выбран, показываем его в secondary
      if (currentPipeMaterial != null) {
        // Обновляем secondary с информацией о материале
        final items = <DerivedItem>[
          DerivedItem(
            label: 'Material',
            value: currentPipeMaterial!.toUpperCase(),
          ),
        ];
        
        // Если есть размер, добавляем его в secondary
        if (currentPipeSpec != null && currentPipeSize != null) {
          items.add(DerivedItem(
            label: 'Size',
            value: '${currentPipeSize}"',
          ));
        }
        
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Pipe',
            items: items,
          ),
        ]);
        
        // НЕ устанавливаем main result - материал не является результатом расчета
        setResult('0');
        setCurrentUnit('');
      } else {
        // Показываем первый доступный материал по умолчанию
        currentPipeMaterial = availableMaterials.first;
        
        // Обновляем secondary с информацией о материале
        _displayService.updateSecondaryValues([
          DerivedSection(
            title: 'Pipe',
            items: [
              DerivedItem(
                label: 'Material',
                value: currentPipeMaterial!.toUpperCase(),
              ),
            ],
          ),
        ]);
        
        // НЕ устанавливаем main result - материал не является результатом расчета
        setResult('0');
        setCurrentUnit('');
      }

      clearExpression();
      updateDisplay();
    } catch (e) {
      setResult(error);
      setError('Ошибка: $e'); // TODO: локализовать
      setCurrentUnit('');
      updateDisplay();
    }
  }

  /// Pipe Size - ввод номинального размера трубы
  /// Загружает спецификацию трубы по текущему материалу и размеру
  void handlePipeSize({
    required double value,
    required void Function(String) setResult,
    required void Function(String) setCurrentUnit,
    required void Function(String) setDetailedDisplay,
    required void Function(String) setError,
    required void Function() clearExpression,
    required void Function() updateDisplay,
    String? errorText,
  }) {
    final error = errorText ?? 'Ошибка';
    try {
      if (currentPipeMaterial == null) {
        // Если материал не выбран, используем первый доступный
        final materials = _pipeDataService.getAvailableMaterials();
        if (materials.isEmpty) {
          setResult(error);
          setError('База данных не загружена'); // TODO: локализовать
          setCurrentUnit('');
          updateDisplay();
          return;
        }
        currentPipeMaterial = materials.first;
      }

      // Ищем спецификацию трубы
      final pipeSpec = _pipeDataService.lookupPipe(currentPipeMaterial!, value);

      if (pipeSpec == null) {
        // Показываем доступные размеры
        final availableSizes = _pipeDataService.getAvailableSizes(
          currentPipeMaterial!,
        );
        setResult(_formatResult(value));
        setError(
          'Размер $value" не найден. Доступны: ${availableSizes.map((s) => '$s"').join(", ")}',
        );
        setCurrentUnit('');
      } else {
        // Сохраняем данные о трубе
        currentPipeSize = value;
        currentPipeSpec = pipeSpec;

        // Показываем информацию о трубе
        setResult(_formatResult(value));
        setCurrentUnit(
          'Размер: ${pipeSpec.nominalInch}", OD: ${_formatResult(pipeSpec.odInch)}", '
          'ID: ${_formatResult(pipeSpec.idInch)}", Вес: ${_formatResult(pipeSpec.poundPerFoot)} lb/ft',
        );

        // Обновляем detailedDisplay с полной информацией
        setDetailedDisplay(
          'OD: ${_formatResult(pipeSpec.odInch)}" | '
          'ID: ${_formatResult(pipeSpec.idInch)}" | '
          'Толщина: ${_formatResult(pipeSpec.thkInch)}" | '
          'Площадь: ${_formatResult(pipeSpec.areaSqInch)} in²',
        );
      }

      clearExpression();
      updateDisplay();
    } catch (e) {
      setResult(error);
      setError('Ошибка вычисления Pipe Size: $e'); // TODO: локализовать
      setCurrentUnit('');
      updateDisplay();
    }
  }
}
