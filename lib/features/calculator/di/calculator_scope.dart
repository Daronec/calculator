import 'package:calc/common/utils/disposable_object/disposable_object.dart';
import 'package:calc/common/utils/disposable_object/i_disposable_object.dart';
import 'package:calc/features/app/di/app_scope.dart';
import 'package:calc/features/calculator/data/repositories/calculation_history_repository_impl.dart';
import 'package:calc/features/calculator/domain/repositories/i_calculator_repository.dart';
import 'package:calc/features/calculator/domain/repositories/i_calculation_history_repository.dart';
import 'package:calc/features/calculator/domain/services/calculator_expression_service.dart';
import 'package:calc/features/calculator/domain/services/composite_units_service.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service.dart';
import 'package:calc/features/calculator/domain/services/calculator_memory_service.dart';
import 'package:calc/features/calculator/domain/services/special_functions_service.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/services/calculator_display_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_bend_service.dart';
import 'package:calc/features/calculator/domain/services/pipe_data_service.dart';
import 'package:calc/features/calculator/domain/services/hydraulics_service.dart';
import 'package:calc/features/calculator/domain/services/paperless_tape_service.dart';
import 'package:calc/features/calculator/domain/services/angle_conversion_service.dart';
import 'package:calc/features/calculator/domain/services/button_descriptions_service.dart';
import 'package:calc/features/calculator/domain/services/fitting_radii_service.dart';
import 'package:calc/features/calculator/domain/calculator_engine.dart';
import 'package:calc/features/calculator/domain/services/unit_conversion_service_v2.dart' as v2;
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_display_controller.dart';
import 'package:calc/features/calculator/presentation/screens/calculator/calculator_display_adapter.dart';
import 'package:calc/features/calculator/domain/pipes/pipe_catalog.dart';
import 'package:calc/features/calculator/domain/fittings/fittings_catalog.dart';
import 'package:calc/features/calculator/data/pipe_catalog_data.dart' as pipe_data;
import 'package:calc/features/calculator/data/fittings_catalog_data.dart' as fittings_data;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

/// {@template calculator_scope.class}
/// Интерфейс области видимости калькулятора.
/// {@endtemplate}
abstract interface class ICalculatorScope implements IDisposableObject {
  /// Репозиторий калькулятора.
  ICalculatorRepository get calculatorRepository;

  /// Репозиторий истории вычислений.
  ICalculationHistoryRepository get calculationHistoryRepository;

  /// Сервис для работы с выражениями.
  ICalculatorExpressionService get expressionService;

  /// Сервис для работы с составными единицами.
  ICompositeUnitsService get compositeUnitsService;

  /// Сервис для конвертации единиц измерения.
  IUnitConversionService get conversionService;

  /// Сервис для работы с памятью калькулятора.
  ICalculatorMemoryService get memoryService;

  /// Сервис для специальных функций.
  ISpecialFunctionsService get functionsService;

  /// Сервис для управления отображением.
  ICalculatorDisplayService get displayService;

  /// Сервис для расчетов отводов труб.
  IPipeBendService get pipeBendService;

  /// Сервис для работы с данными о трубах.
  IPipeDataService get pipeDataService;

  /// Сервис для гидравлических расчетов.
  IHydraulicsService get hydraulicsService;

  /// Сервис для истории операций (Paperless Tape).
  IPaperlessTapeService get paperlessTapeService;

  /// Сервис для конвертации углов (DMS ↔ DEG).
  IAngleConversionService get angleConversionService;

  /// Сервис для описаний функций кнопок.
  IButtonDescriptionsService get buttonDescriptionsService;

  /// Сервис для работы с базой данных радиусов фитингов.
  IFittingRadiiService get fittingRadiiService;

  /// Движок калькулятора - единая точка всех математических расчетов.
  CalculatorEngine get calculatorEngine;

  /// Сервис конвертации единиц измерения (v2) для работы с CalculatorEngine.
  /// Используется только для конвертации на границе UI/SI.
  v2.IUnitConversionService get unitConversionServiceV2;

  /// Каталог труб (v1.3)
  PipeCatalog get pipeCatalog;

  /// Каталог фитингов (v1.3)
  FittingsCatalog get fittingsCatalog;

  /// UI-контроллер отображения (опционально, создаётся в UI)
  CalculatorDisplayController? get displayController;
  
  /// Установить UI-контроллер отображения
  void setDisplayController(CalculatorDisplayController controller);
}

/// {@template calculator_scope.class}
/// Реализация области видимости калькулятора.
/// {@endtemplate}
final class CalculatorScope extends DisposableObject
    implements ICalculatorScope {
  @override
  late final ICalculatorRepository calculatorRepository;

  @override
  late final ICalculationHistoryRepository calculationHistoryRepository;

  @override
  late final ICalculatorExpressionService expressionService;

  @override
  late final ICompositeUnitsService compositeUnitsService;

  @override
  late final IUnitConversionService conversionService;

  @override
  late final ICalculatorMemoryService memoryService;

  @override
  late final ISpecialFunctionsService functionsService;

  @override
  ICalculatorDisplayService displayService;

  @override
  late final IPipeBendService pipeBendService;

  @override
  late final IPipeDataService pipeDataService;

  @override
  late final IHydraulicsService hydraulicsService;

  @override
  late final IPaperlessTapeService paperlessTapeService;

  @override
  late final IAngleConversionService angleConversionService;

  @override
  late final IButtonDescriptionsService buttonDescriptionsService;

  @override
  late final IFittingRadiiService fittingRadiiService;

  @override
  late final CalculatorEngine calculatorEngine;

  @override
  late final v2.IUnitConversionService unitConversionServiceV2;

  @override
  late final PipeCatalog pipeCatalog;

  @override
  late final FittingsCatalog fittingsCatalog;

  /// UI-контроллер отображения (создаётся в UI, опционально)
  CalculatorDisplayController? _displayController;

  @override
  CalculatorDisplayController? get displayController => _displayController;

  @override
  void setDisplayController(CalculatorDisplayController controller) {
    _displayController = controller;
    // Обновляем displayService для использования адаптера
    if (_displayController != null) {
      final legacyService = displayService;
      displayService = CalculatorDisplayAdapter(
        controller: _displayController!,
        legacyService: legacyService,
      );
    }
  }

  /// Фабричный конструктор для [ICalculatorScope].
  factory CalculatorScope.create(BuildContext context) {
    final appScope = context.read<IAppScope>();

    final calculationHistoryRepository = CalculationHistoryRepositoryImpl(
      appScope.sharedPreferences,
      logWriter: appScope.logger,
    );

    // Создаем сервисы
    final expressionService = CalculatorExpressionService();
    final compositeUnitsService = CompositeUnitsService();
    final conversionService = UnitConversionService();
    final memoryService = CalculatorMemoryService();
    final functionsService = SpecialFunctionsService();
    final displayService = CalculatorDisplayService();
    final pipeBendService = PipeBendService(specialFunctions: functionsService);
    final pipeDataService = PipeDataService();
    final hydraulicsService = HydraulicsService();
    final paperlessTapeService = PaperlessTapeService();
    final angleConversionService = AngleConversionService();
    final buttonDescriptionsService = ButtonDescriptionsService();
    final fittingRadiiService = FittingRadiiService();
    
    // Создаем CalculatorEngine и новый UnitConversionService
    final calculatorEngine = CalculatorEngine();
    final unitConversionServiceV2 = v2.UnitConversionService();
    
    // Загружаем базы данных
    pipeDataService.loadDatabase();
    fittingRadiiService.loadDatabase();

    // Каталоги для v1.3 (используем стандартные данные из data)
    final pipeCatalogInstance = pipe_data.pipeCatalog;
    final fittingsCatalogInstance = fittings_data.fittingsCatalog;

    return CalculatorScope(
      calculationHistoryRepository,
      expressionService,
      compositeUnitsService,
      conversionService,
      memoryService,
      functionsService,
      displayService,
      pipeBendService,
      pipeDataService,
      hydraulicsService,
      paperlessTapeService,
      angleConversionService,
      buttonDescriptionsService,
      fittingRadiiService,
      calculatorEngine,
      unitConversionServiceV2,
      pipeCatalogInstance,
      fittingsCatalogInstance,
    );
  }

  /// {@macro calculator_scope.class}
  CalculatorScope(
    this.calculationHistoryRepository,
    this.expressionService,
    this.compositeUnitsService,
    this.conversionService,
    this.memoryService,
    this.functionsService,
    this.displayService,
    this.pipeBendService,
    this.pipeDataService,
    this.hydraulicsService,
    this.paperlessTapeService,
    this.angleConversionService,
    this.      buttonDescriptionsService,
      this.fittingRadiiService,
      this.calculatorEngine,
      this.unitConversionServiceV2,
      this.pipeCatalog,
      this.fittingsCatalog,
  );

  @override
  void dispose() {
    super.dispose();
  }
}
