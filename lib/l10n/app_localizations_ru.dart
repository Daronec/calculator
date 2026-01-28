// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get applicationName => 'Инженерный калькулятор';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Готово';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get edit => 'Редактировать';

  @override
  String get save => 'Сохранить';

  @override
  String get calculate => 'Рассчитать';

  @override
  String get calculateAirExchange => 'Рассчитать воздухообмен';

  @override
  String get selectCategory => 'Выберите категорию';

  @override
  String get selectUnit => 'Выберите единицу';

  @override
  String get back => 'Назад';

  @override
  String get requiredFieldError => 'Заполните обязательное поле';

  @override
  String get invalidFieldValueError => 'Неверный формат';

  @override
  String minValueError(String value) {
    return 'Минимальное значение: $value';
  }

  @override
  String maxValueError(String value) {
    return 'Максимальное значение: $value';
  }

  @override
  String get valueMustBePositive => 'Значение должно быть больше 0';

  @override
  String get valueCannotBeNegative => 'Значение не может быть отрицательным';

  @override
  String get unitConversionError => 'Ошибка конвертации единиц';

  @override
  String get chartConversionError => 'Не удалось конвертировать график в изображение';

  @override
  String get airFlowUnitLabel => 'Расход воздуха, м³/с';

  @override
  String get pressureUnitLabel => 'Давление, Па';

  @override
  String get powerUnitLabel => 'Мощность, кВт';

  @override
  String airFlowValue(String value) {
    return '$value м³/с';
  }

  @override
  String pressureValue(String value) {
    return '$value Па';
  }

  @override
  String powerValue(String value) {
    return '$value кВт';
  }

  @override
  String systemCurveCoefficient(String value) {
    return 'K = $value Па/(м³/с)²';
  }

  @override
  String get hvacReportTitle => 'Отчёт по расчёту вентиляции';

  @override
  String get projectLabel => 'Проект';

  @override
  String get dateLabel => 'Дата';

  @override
  String get versionLabel => 'Версия';

  @override
  String get inputDataTitle => 'Исходные данные';

  @override
  String get airFlowLabelSimple => 'Расход воздуха';

  @override
  String get totalPressureLossLabel => 'Суммарные потери давления';

  @override
  String get systemCoefficientLabel => 'Коэффициент системы (K)';

  @override
  String get calculationResultsTitle => 'Результаты расчёта';

  @override
  String get workingPointFlowLabel => 'Рабочая точка (расход)';

  @override
  String get workingPointPressureLabel => 'Рабочая точка (давление)';

  @override
  String get requiredPowerLabel => 'Требуемая мощность';

  @override
  String get equipmentSelectionTitle => 'Подбор оборудования';

  @override
  String get selectedFanLabel => 'Выбранный вентилятор';

  @override
  String get fanComparisonTitle => 'Сравнение вентиляторов';

  @override
  String get fanLabel => 'Вентилятор';

  @override
  String get pressureColumnLabel => 'Давление, Па';

  @override
  String get powerColumnLabel => 'Мощность, кВт';

  @override
  String get statusColumnLabel => 'Статус';

  @override
  String get formula => 'Формула:';

  @override
  String get result => 'Результат';

  @override
  String get clearTapeTitle => 'Очистить ленту?';

  @override
  String get clearTapeMessage => 'Вы уверены, что хотите очистить всю ленту операций?';

  @override
  String get clearTapeConfirm => 'Очистить';

  @override
  String get paperlessTapeTitle => 'Лента операций';

  @override
  String get tapeEmpty => 'Лента пуста';

  @override
  String get tapeEmptyHint => 'Выполните операции, чтобы увидеть их здесь';

  @override
  String get calculatorTab => 'Калькулятор';

  @override
  String get calculationsTab => 'Расчёты';

  @override
  String get notebookTab => 'Блокнот';

  @override
  String get calculatorTitle => 'Инженерный калькулятор';

  @override
  String get historyTitle => 'История вычислений';

  @override
  String get measurementSettingsTooltip => 'Настройки единиц измерения';

  @override
  String get switchToSimpleModeTooltip => 'Переключить на простой режим';

  @override
  String get switchToScientificModeTooltip => 'Переключить на научный режим';

  @override
  String get clearButton => 'C';

  @override
  String get backspaceButton => '⌫';

  @override
  String get leftParenthesis => '(';

  @override
  String get rightParenthesis => ')';

  @override
  String get zeroDisplay => '0';

  @override
  String get sinFunction => 'sin';

  @override
  String get cosFunction => 'cos';

  @override
  String get tanFunction => 'tan';

  @override
  String get lnFunction => 'ln';

  @override
  String get powerOperator => '^';

  @override
  String get sqrtFunction => '√';

  @override
  String get logFunction => 'log';

  @override
  String get piConstant => 'π';

  @override
  String get eConstant => 'e';

  @override
  String get divideOperator => '÷';

  @override
  String get multiplyOperator => '×';

  @override
  String get subtractOperator => '-';

  @override
  String get addOperator => '+';

  @override
  String get equalsOperator => '=';

  @override
  String get decimalPoint => '.';

  @override
  String get digit0 => '0';

  @override
  String get digit1 => '1';

  @override
  String get digit2 => '2';

  @override
  String get digit3 => '3';

  @override
  String get digit4 => '4';

  @override
  String get digit5 => '5';

  @override
  String get digit6 => '6';

  @override
  String get digit7 => '7';

  @override
  String get digit8 => '8';

  @override
  String get digit9 => '9';

  @override
  String get clearHistoryTitle => 'Очистить историю';

  @override
  String get clearHistoryMessage => 'Вы уверены, что хотите удалить всю историю вычислений?';

  @override
  String get clearHistoryConfirm => 'Очистить';

  @override
  String get deleteItemTitle => 'Удалить запись';

  @override
  String deleteItemMessage(Object expression, Object result) {
    return 'Удалить \"$expression = $result\"?';
  }

  @override
  String get deleteItemConfirm => 'Удалить';

  @override
  String get selectPipeMaterialTitle => 'Выберите материал трубы';

  @override
  String get selectPipeSizeTitle => 'Выберите размер трубы';

  @override
  String get manualPipeSizeInput => 'Введите размер трубы';

  @override
  String get pipeSizeInInches => 'Размер (дюймы)';

  @override
  String get manualInput => 'Ручной ввод';

  @override
  String get confirm => 'Подтвердить';

  @override
  String pipeSizeNotFoundApproximate(String size) {
    return 'Спецификация для размера $size\" не найдена. Используются приблизительные значения.';
  }

  @override
  String get pipeSizeSearch => 'Поиск';

  @override
  String get pipeSizeSearchHint => 'Введите размер для поиска';

  @override
  String get pipeSizeOd => 'OD:';

  @override
  String get pipeSizeId => 'ID:';

  @override
  String get pipeSizeThickness => 'Толщина:';

  @override
  String get pipeSizeWeight => 'Вес:';

  @override
  String get pipeSizeWeightUnit => 'lb/ft';

  @override
  String pipeSizeDisplayFormat(String size, String od, String id, String weight, String unit) {
    return 'Размер: $size\", OD: $od\", ID: $id\", Вес: $weight $unit';
  }

  @override
  String get calculationsTitle => 'Расчёты';

  @override
  String get selectCalculationCategory => 'Выберите категорию расчетов:';

  @override
  String get calculationScreenInDevelopment => 'Экран расчета в разработке';

  @override
  String get electricalCategoryName => 'Электрика';

  @override
  String get electricalCategoryDescription => 'Расчеты электрических параметров';

  @override
  String get electricalCalculationsTitle => 'Электрические расчеты';

  @override
  String get hvacCategoryName => 'Отопление и кондиционирование';

  @override
  String get hvacCategoryDescription => 'Расчеты систем отопления и кондиционирования';

  @override
  String get hvacCalculationsTitle => 'Отопление и кондиционирование';

  @override
  String get phoneMeasurementCategoryName => 'Измерение с помощью телефона';

  @override
  String get phoneMeasurementCategoryDescription => 'Измерения с использованием датчиков телефона';

  @override
  String get phoneMeasurementTitle => 'Измерения телефона';

  @override
  String get convertersCategoryName => 'Конвертеры';

  @override
  String get convertersCategoryDescription => 'Конвертация единиц измерения';

  @override
  String get convertersTitle => 'Конвертеры';

  @override
  String get unitConverterTitle => 'Конвертер единиц';

  @override
  String get selectUnitCategory => 'Выберите категорию единиц измерения';

  @override
  String get categoryLabel => 'Категория:';

  @override
  String get enterValue => 'Введите значение';

  @override
  String get fromLabel => 'Из';

  @override
  String get toLabel => 'В';

  @override
  String get enterValueAndSelectUnits => 'Введите значение и выберите единицы';

  @override
  String get constructionCategoryName => 'Строительство';

  @override
  String get constructionCategoryDescription => 'Строительные расчеты для частного дома';

  @override
  String get electricalCalculationsSubcategoryName => 'Электрические расчеты';

  @override
  String get hvacExhaustFanByFixturesSubcategoryName => 'Размер вытяжного вентилятора по оборудованию';

  @override
  String get hvacExhaustFanByRoomSizeSubcategoryName => 'Размер вытяжного вентилятора по размеру помещения';

  @override
  String get hvacWholeHouseFanSubcategoryName => 'Вентилятор для всего дома';

  @override
  String get hvacAirFlowSubcategoryName => 'Поток воздуха';

  @override
  String get hvacAtticVentilationSubcategoryName => 'Вентиляция чердака';

  @override
  String get hvacHeatingEstimatorSubcategoryName => 'Оценщик отопления';

  @override
  String get phoneHeightEstimateSubcategoryName => 'Оценка высоты';

  @override
  String get phoneGradeSlopeSubcategoryName => 'Уклон и наклон';

  @override
  String get phoneTriangleLevelSubcategoryName => 'Треугольник - уровень';

  @override
  String get phoneTriangleUnevenSubcategoryName => 'Треугольник - неровный';

  @override
  String get phoneHorizontalLevelSubcategoryName => 'Горизонтальный уровень и смещение';

  @override
  String get phoneVerticalLevelSubcategoryName => 'Вертикальный уровень и смещение';

  @override
  String get converterAirPressureSubcategoryName => 'Давление воздуха';

  @override
  String get converterDensitySubcategoryName => 'Плотность';

  @override
  String get converterElectricalCurrentSubcategoryName => 'Электрический ток';

  @override
  String get converterElectricalPowerSubcategoryName => 'Электрическая мощность';

  @override
  String get converterElectricalVoltageSubcategoryName => 'Электрическое напряжение';

  @override
  String get converterFlowRateSubcategoryName => 'Скорость потока';

  @override
  String get converterFluidSubcategoryName => 'Жидкость';

  @override
  String get converterLengthSubcategoryName => 'Длина';

  @override
  String get converterMechanicalPowerSubcategoryName => 'Механическая мощность';

  @override
  String get converterMomentSubcategoryName => 'Момент';

  @override
  String get converterPressureSubcategoryName => 'Давление';

  @override
  String get converterTemperatureSubcategoryName => 'Температура';

  @override
  String get converterTorqueSubcategoryName => 'Крутящий момент';

  @override
  String get converterWeightSubcategoryName => 'Вес';

  @override
  String get converterWeightOfLiquidsSubcategoryName => 'Вес жидкостей';

  @override
  String get constructionRectangleAreaSubcategoryName => 'Площадь прямоугольника';

  @override
  String get constructionTriangleAreaSubcategoryName => 'Площадь треугольника';

  @override
  String get constructionTrapezoidAreaSubcategoryName => 'Площадь трапеции';

  @override
  String get constructionVolumeBoxSubcategoryName => 'Объем параллелепипеда';

  @override
  String get constructionVolumeCylinderSubcategoryName => 'Объем цилиндра';

  @override
  String get constructionSlopePercentSubcategoryName => 'Уклон в процентах';

  @override
  String get constructionElevationSubcategoryName => 'Расчет превышений';

  @override
  String get constructionRafterLengthSubcategoryName => 'Длина стропил';

  @override
  String get constructionRoofAreaSingleSubcategoryName => 'Площадь кровли (односкатная)';

  @override
  String get constructionRoofAreaDoubleSubcategoryName => 'Площадь кровли (двускатная)';

  @override
  String get constructionConcreteFoundationSubcategoryName => 'Бетон для фундамента';

  @override
  String get constructionBrickCountSubcategoryName => 'Количество кирпича/блоков';

  @override
  String get constructionCementBagsSubcategoryName => 'Количество мешков цемента';

  @override
  String get radiusLabel => 'Радиус';

  @override
  String get lengthLabelSimple => 'Длина';

  @override
  String get widthLabelSimple => 'Ширина';

  @override
  String get angleLabel => 'Угол наклона (градусы)';

  @override
  String get hvacExhaustFanByRoomSizeTitle => 'Расчет воздухообмена по СП 60.13330.2012';

  @override
  String get hvacExhaustFanByEquipmentTitle => 'Размер вытяжного вентилятора по оборудованию';

  @override
  String get hvacAtticVentilationTitle => 'Вентиляция чердака';

  @override
  String get hvacWholeHouseFanTitle => 'Расчет вентиляции для всего дома';

  @override
  String get wholeHouseFanTitle => 'Вентилятор для всего дома';

  @override
  String get calculationFormula => 'Формула расчета';

  @override
  String requiredFanSize(String value, String unit) {
    return 'Требуемый размер вентилятора для всего дома: $value $unit';
  }

  @override
  String get airFlowTitle => 'Поток воздуха';

  @override
  String get airExchangeCalculation => 'Расчет воздухообмена';

  @override
  String get airExchangeFormula => 'L = n × V (по кратности) или L = N × L_чел (по людям)';

  @override
  String get airExchangeFormulaTooltip => 'L - расход воздуха (м³/ч)\nn - кратность воздухообмена (1/ч)\nV - объем помещения (м³)\nN - количество людей\nL_чел - норма воздуха на человека (м³/ч)';

  @override
  String get airExchangeDescription => 'Расчет воздухообмена для обеспечения нормального микроклимата: свежий воздух, удаление углекислого газа, влаги, запахов и вредных веществ.';

  @override
  String get calculationMethod => 'Метод расчета';

  @override
  String get roomType => 'Тип помещения';

  @override
  String get roomDimensions => 'Размеры помещения';

  @override
  String areaLabel(Object unit) {
    return 'Площадь ($unit)';
  }

  @override
  String velocityLabel(Object unit) {
    return 'Скорость ($unit)';
  }

  @override
  String atticAreaLabel(Object unit) {
    return 'Площадь чердака ($unit)';
  }

  @override
  String lengthLabel(Object unit) {
    return 'Длина ($unit)';
  }

  @override
  String widthLabel(Object unit) {
    return 'Ширина ($unit)';
  }

  @override
  String heightLabel(Object unit) {
    return 'Высота ($unit)';
  }

  @override
  String get peopleCountLabel => 'Количество людей';

  @override
  String get roomDimensionsHelper => 'Внутренние размеры помещения';

  @override
  String get peopleCountHelper => 'Количество людей в помещении';

  @override
  String get thermalLoadCalculation => 'Расчет вентиляции по тепловой нагрузке';

  @override
  String get thermalLoadFormula => 'CFM = BTU/час / (1.08 × ΔT)';

  @override
  String get thermalLoadFormulaTooltip => 'CFM - расход воздуха (куб.фут/мин)\nBTU/час - тепловая мощность оборудования\n1.08 - константа для воздуха\nΔT - разность температур (°F)';

  @override
  String get thermalLoadDescription => 'Этот расчет определяет необходимую производительность вентилятора для удаления тепла, выделяемого оборудованием (плита, духовка, сушилка и т.д.)';

  @override
  String equipmentPowerLabel(Object unit) {
    return 'Тепловая мощность оборудования ($unit)';
  }

  @override
  String get equipmentPowerHelper => 'Например: плита 3000 Вт, духовка 2000 Вт, сушилка 5000 Вт';

  @override
  String temperatureDifferenceLabel(Object unit) {
    return 'Разность температур ($unit)';
  }

  @override
  String get temperatureDifferenceHelper => 'Например: 20°C для кухни, 15°C для ванной';

  @override
  String get wholeHouseFanFormula => 'CFM = Площадь дома × 0.35';

  @override
  String get wholeHouseFanFormulaTooltip => 'CFM - расход воздуха (куб.фут/мин)\nПлощадь дома - общая площадь дома (кв.фут)\n0.35 - коэффициент для жилых домов';

  @override
  String houseAreaLabel(Object unit) {
    return 'Площадь дома ($unit)';
  }

  @override
  String get houseAreaHelper => 'Общая площадь дома';

  @override
  String get thermalLoadCalculationTitle => 'Расчет вентиляции по тепловой нагрузке';

  @override
  String get calculateButton => 'Рассчитать';

  @override
  String get resultTitle => 'Результат расчета';

  @override
  String get airFlowDescriptionMetric => 'кубические метры в минуту';

  @override
  String get airFlowDescriptionImperial => 'кубические футы в минуту';

  @override
  String get powerDescriptionMetric => 'ватты';

  @override
  String get powerDescriptionImperial => 'британские тепловые единицы в час';

  @override
  String get whereLabel => 'где:';

  @override
  String airFlowLabel(Object description, Object unit) {
    return '$unit - $description';
  }

  @override
  String powerLabelHvac(Object description, Object unit) {
    return '$unit - $description';
  }

  @override
  String tempLabel(Object description, Object unit) {
    return '$unit - $description';
  }

  @override
  String get fanCapacityResult => 'Производительность вентилятора';

  @override
  String get fanCapacityDescription => 'Необходимая производительность вентилятора для удаления тепла от оборудования';

  @override
  String voltageLabel(Object unit) {
    return 'Напряжение ($unit)';
  }

  @override
  String powerLabel(Object unit) {
    return 'Мощность ($unit)';
  }

  @override
  String currentLabel(Object unit) {
    return 'Сила тока ($unit)';
  }

  @override
  String get selectCalculationType => 'Выберите тип расчета';

  @override
  String get ampsFromVoltsPower => 'Амперы по вольтам и мощности';

  @override
  String get voltsFromAmpsPower => 'Вольты по амперам и мощности';

  @override
  String get powerFromAmpsVolts => 'Мощность по амперам и вольтам';

  @override
  String get ampsCalculationDescription => 'Расчет силы тока по формуле: I = P / U';

  @override
  String get voltsCalculationDescription => 'Расчет напряжения по формуле: U = P / I';

  @override
  String get powerCalculationDescription => 'Расчет мощности по формуле: P = U × I';

  @override
  String get ampsFormula => 'I = P / U';

  @override
  String get voltsFormula => 'U = P / I';

  @override
  String get powerFormula => 'P = U × I';

  @override
  String get ampsResult => 'Сила тока';

  @override
  String get voltsResult => 'Напряжение';

  @override
  String get powerResult => 'Мощность';

  @override
  String get measurementSettingsTitle => 'Единицы измерения';

  @override
  String get measurementSystemTitle => 'Система единиц измерения';

  @override
  String get measurementSystemDescription => 'Выберите систему единиц измерения для расчетов. Это повлияет на отображение результатов в различных калькуляторах.';

  @override
  String get lengthUnitLabelShort => 'Длина:';

  @override
  String get areaUnitLabelShort => 'Площадь:';

  @override
  String get weightUnitLabelShort => 'Вес:';

  @override
  String get temperatureUnitLabelShort => 'Температура:';

  @override
  String get metricSystemName => 'Метрическая';

  @override
  String get metricSystemDescription => 'Метры, килограммы, литры';

  @override
  String get imperialSystemName => 'Имперская';

  @override
  String get imperialSystemDescription => 'Футы, фунты, галлоны';

  @override
  String get englishSystemName => 'Английская';

  @override
  String get englishSystemDescription => 'Ярды, стоуны, пинты';

  @override
  String get notebookTitle => 'Блокнот';

  @override
  String get createNoteTooltip => 'Создать заметку';

  @override
  String get searchNotesHint => 'Поиск заметок...';

  @override
  String get noNotes => 'Нет заметок';

  @override
  String get createFirstNoteHint => 'Нажмите + чтобы создать первую заметку';

  @override
  String get emptyNote => 'Пустая заметка';

  @override
  String get newNote => 'Новая заметка';

  @override
  String get editNote => 'Редактировать заметку';

  @override
  String get draft => 'Черновик';

  @override
  String get exportAsMarkdown => 'Экспортировать как Markdown';

  @override
  String get exportAsPdf => 'Экспортировать как PDF';

  @override
  String get export => 'Экспорт';

  @override
  String get noteTitleHint => 'Заголовок заметки...';

  @override
  String get noteContentHint => 'Начните писать заметку';

  @override
  String get editModeTooltip => 'Режим редактирования';

  @override
  String get previewModeTooltip => 'Предпросмотр';

  @override
  String get saveNoteTooltip => 'Сохранить заметку';

  @override
  String get justNow => 'Только что';

  @override
  String daysAgo(int count) {
    return '$count дн. назад';
  }

  @override
  String hoursAgo(int count) {
    return '$count ч. назад';
  }

  @override
  String minutesAgo(int count) {
    return '$count мин. назад';
  }

  @override
  String errorOpeningNoteEditor(String error) {
    return 'Ошибка открытия редактора заметок: $error';
  }

  @override
  String get deleteNoteTitle => 'Удалить заметку?';

  @override
  String deleteNoteMessage(Object title) {
    return 'Вы уверены, что хотите удалить заметку \"$title\"?';
  }

  @override
  String get deleteNoteConfirm => 'Удалить';

  @override
  String get noNotesTitle => 'Нет заметок';

  @override
  String get noNotesMessage => 'Создайте первую заметку, нажав на кнопку +';

  @override
  String get selectCategoryHint => 'Выберите категорию';

  @override
  String get enterValueLabel => 'Введите значение';

  @override
  String get selectUnitHint => 'Выберите единицу';

  @override
  String get convertButton => 'Конвертировать';

  @override
  String get resultLabel => 'Результат';

  @override
  String get phoneInputInvalidPhoneNumber => 'Неверный формат телефона';

  @override
  String get phoneInputCountryPickerTitle => 'Выберите страну';

  @override
  String get invalidLinkError => 'Некорректный формат ссылки';

  @override
  String invalidFieldMaxLengthError(Object count) {
    return 'Не более $count символов';
  }

  @override
  String get shortMin => 'мин';

  @override
  String get shortHour => 'ч';

  @override
  String get shortDay => 'д';

  @override
  String get shortMonth => 'мес';

  @override
  String get through => 'через';

  @override
  String get calculatorError => 'Ошибка';

  @override
  String calculationError(Object error) {
    return 'Ошибка вычисления: $error';
  }

  @override
  String get divisionByZeroError => 'Деление на ноль';

  @override
  String get squareRootOfNegativeError => 'Квадратный корень из отрицательного числа';

  @override
  String get noDescriptionAvailable => 'Описание отсутствует';

  @override
  String get close => 'Закрыть';

  @override
  String get errorLoadingMeasurementSystem => 'Ошибка загрузки системы единиц измерения';

  @override
  String get errorSettingUnit => 'Ошибка установки единицы';

  @override
  String get errorUnitConversion => 'Ошибка конвертации единиц';

  @override
  String get errorConvertingToBaseUnit => 'Ошибка конвертации в базовую единицу';

  @override
  String get errorParsingValue => 'Ошибка парсинга значения';

  @override
  String get errorCalculation => 'Ошибка вычисления';

  @override
  String get errorCircleCalculation => 'Ошибка вычисления Circle';

  @override
  String get errorPressureCalculation => 'Ошибка вычисления Pressure';

  @override
  String get errorForceCalculation => 'Ошибка вычисления Force';

  @override
  String get errorAreaCalculation => 'Ошибка вычисления Area';

  @override
  String get errorFlowCalculation => 'Ошибка вычисления Flow';

  @override
  String get errorVelocityCalculation => 'Ошибка вычисления Velocity';

  @override
  String get errorAngleCalculation => 'Ошибка вычисления угла';

  @override
  String get errorToArcCalculation => 'Ошибка вычисления T.O./Arc';

  @override
  String get errorSelectingMaterial => 'Ошибка выбора материала';

  @override
  String get errorSelectingPipeSize => 'Ошибка выбора размера трубы';

  @override
  String get errorSelectingElbowType => 'Ошибка выбора типа отвода';

  @override
  String get errorPercentCalculation => 'Ошибка вычисления процента';

  @override
  String get errorOffsetCalculation => 'Ошибка обработки Offset';

  @override
  String get errorRunCalculation => 'Ошибка обработки Run';

  @override
  String get errorTravelCalculation => 'Ошибка обработки Travel';

  @override
  String get errorCutbackCalculation => 'Ошибка вычисления Cutback';

  @override
  String get errorWelderGapSave => 'Ошибка сохранения Welder\'s Gap';

  @override
  String get errorRollSave => 'Ошибка сохранения Roll';

  @override
  String get errorDmsDegConversion => 'Ошибка конвертации DMS ↔ DEG';

  @override
  String get errorLoadingPipeDatabase => 'Ошибка загрузки базы данных труб';

  @override
  String get errorLoadingFittingRadiiDatabase => 'Ошибка загрузки базы данных радиусов фитингов';

  @override
  String get errorGettingHistory => 'Ошибка получения истории';

  @override
  String get errorClearingHistory => 'Ошибка очистки истории';

  @override
  String get errorDeletingItem => 'Ошибка удаления элемента';

  @override
  String get errorSavingToMemory => 'Ошибка сохранения в память';

  @override
  String get errorMemoryOperation => 'Ошибка работы с памятью';

  @override
  String get errorSavingUnitCost => 'Ошибка сохранения стоимости единицы';

  @override
  String get errorCostCalculation => 'Ошибка вычисления стоимости';

  @override
  String materialLabel(Object material) {
    return 'Материал: $material';
  }

  @override
  String materialSizeLabel(Object material, Object size) {
    return 'Материал: $material, Размер: $size\"';
  }

  @override
  String materialAvailableLabel(Object available, Object material) {
    return 'Материал: $material (доступно: $available)';
  }

  @override
  String constructionCalculationError(Object error) {
    return 'Ошибка расчета: $error';
  }

  @override
  String get lengthWidthHeightMustBePositive => 'Длина, ширина и высота должны быть больше нуля';

  @override
  String get lengthWidthMustBePositive => 'Длина и ширина должны быть больше нуля';

  @override
  String get widthMustBePositive => 'Ширина должна быть больше нуля';

  @override
  String get heightMustBePositive => 'Высота должна быть больше нуля';

  @override
  String get baseHeightMustBePositive => 'Основание и высота должны быть больше нуля';

  @override
  String get lengthWidthMustBeNonNegative => 'Длина и ширина должны быть неотрицательными';

  @override
  String get baseHeightMustBeNonNegative => 'Основание и высота должны быть неотрицательными';

  @override
  String get lengthWidthHeightMustBeNonNegative => 'Длина, ширина и высота должны быть неотрицательными';

  @override
  String get areasMustBePositiveWasteFactorGreaterEqualOne => 'Площади должны быть больше нуля, коэффициент запаса >= 1';

  @override
  String get openingAreaCannotExceedWallArea => 'Площадь проемов не может быть больше площади стены';

  @override
  String get angleMustBeInRange => 'Угол должен быть в диапазоне (0, 90) градусов';

  @override
  String get runCannotBeZero => 'Горизонтальное расстояние не может быть нулевым';

  @override
  String get slopeDistanceMustBeNonNegative => 'Уклон и расстояние должны быть неотрицательными';

  @override
  String get allValuesMustBeNonNegative => 'Все значения должны быть неотрицательными';

  @override
  String get brickSizeWithMortarCannotBeZero => 'Размер кирпича с раствором не может быть нулевым';

  @override
  String get volumeCementBagWeightMustBePositive => 'Все значения должны быть неотрицательными, вес мешка должен быть больше нуля';

  @override
  String get formulaLabel => 'Формула';

  @override
  String get constructionLengthUnitLabel => 'Единица измерения длины';

  @override
  String get constructionAreaUnitLabel => 'Единица измерения площади';

  @override
  String get constructionVolumeUnitLabel => 'Единица измерения объема';

  @override
  String get brickCountResultLabel => 'Количество блоков/кирпичей';

  @override
  String get cementBagsResultLabel => 'Количество мешков';

  @override
  String get piecesUnit => 'шт.';

  @override
  String get bagsUnit => 'мешков';

  @override
  String get brickCountFormula => 'Количество = (площадь_стены - площадь_проемов) / площадь_блока × коэффициент_запаса';

  @override
  String get cementBagsFormula => 'Мешки = (объем_бетона × кг_цемента_на_м³) / вес_мешка';

  @override
  String get rectangleAreaFormula => 'A = длина × ширина';

  @override
  String get triangleAreaFormula => 'A = (основание × высота) / 2';

  @override
  String get trapezoidAreaFormula => 'A = ((основание1 + основание2) × высота) / 2';

  @override
  String get boxVolumeFormula => 'V = длина × ширина × высота';

  @override
  String get cylinderVolumeFormula => 'V = π × радиус² × высота';

  @override
  String get baseLabel => 'Основание';

  @override
  String get heightLabelSimple => 'Высота';

  @override
  String get rafterLengthResultLabel => 'Длина стропила';

  @override
  String get slopePercentResultLabel => 'Уклон';

  @override
  String get slopeDegreesResultLabel => 'Угол наклона';

  @override
  String get riseLabel => 'Подъем';

  @override
  String get runLabel => 'Горизонтальное расстояние';

  @override
  String get slopeLabel => 'Уклон (%)';

  @override
  String get distanceLabel => 'Расстояние';

  @override
  String get elevationLabel => 'Превышение';

  @override
  String get calculationModeFromDimensions => 'По ширине и высоте';

  @override
  String get calculationModeFromAngle => 'По ширине и углу';

  @override
  String get elevationFromSlopeMode => 'Расчет превышения';

  @override
  String get distanceFromElevationMode => 'Расчет расстояния';

  @override
  String get toggleModeTooltip => 'Переключить режим';

  @override
  String get roofAreaSingleFormula => 'A = длина × ширина / cos(угол)';

  @override
  String get roofAreaDoubleFormula => 'A = 2 × (длина × ширина / cos(угол))';

  @override
  String get rafterLengthFromDimensionsFormula => 'L = √(ширина² + высота²)';

  @override
  String get rafterLengthFromAngleFormula => 'L = ширина / cos(угол)';

  @override
  String get elevationFromSlopeFormula => 'Превышение = (уклон / 100) × расстояние';

  @override
  String get distanceFromElevationFormula => 'Расстояние = превышение / (уклон / 100)';

  @override
  String get slopePercentFormula => 'Уклон (%) = (подъем / горизонтальное расстояние) × 100';

  @override
  String get unitNameMm => 'Миллиметр';

  @override
  String get unitNameCm => 'Сантиметр';

  @override
  String get unitNameM => 'Метр';

  @override
  String get unitNameKm => 'Километр';

  @override
  String get unitNameIn => 'Дюйм';

  @override
  String get unitNameFt => 'Фут';

  @override
  String get unitNameYd => 'Ярд';

  @override
  String get unitNameMi => 'Мили';

  @override
  String get unitNameMm2 => 'Квадратный миллиметр';

  @override
  String get unitNameCm2 => 'Квадратный сантиметр';

  @override
  String get unitNameM2 => 'Квадратный метр';

  @override
  String get unitNameKm2 => 'Квадратный километр';

  @override
  String get unitNameIn2 => 'Квадратный дюйм';

  @override
  String get unitNameFt2 => 'Квадратный фут';

  @override
  String get unitNameYd2 => 'Квадратный ярд';

  @override
  String get unitNameMm3 => 'Кубический миллиметр';

  @override
  String get unitNameCm3 => 'Кубический сантиметр';

  @override
  String get unitNameM3 => 'Кубический метр';

  @override
  String get unitNameL => 'Литр';

  @override
  String get unitNameIn3 => 'Кубический дюйм';

  @override
  String get unitNameFt3 => 'Кубический фут';

  @override
  String get unitNameYd3 => 'Кубический ярд';

  @override
  String get unitNameGalUs => 'Галлон (US)';

  @override
  String get unitNameGalUk => 'Галлон (UK)';

  @override
  String get unitNameCuFt => 'Кубический фут';

  @override
  String get unitNamePint => 'Пинта';

  @override
  String get unitNameQuart => 'Кварта';

  @override
  String get unitNameKg => 'Килограмм';

  @override
  String get unitNameG => 'Грамм';

  @override
  String get unitNameT => 'Тонна';

  @override
  String get unitNameLb => 'Фунт';

  @override
  String get unitNameOz => 'Унция';

  @override
  String get unitNameSt => 'Стоун';

  @override
  String get unitNameCelsius => 'Цельсий';

  @override
  String get unitNameFahrenheit => 'Фаренгейт';

  @override
  String get unitNameKelvin => 'Кельвин';

  @override
  String get unitNamePa => 'Паскаль';

  @override
  String get unitNameKpa => 'Килопаскаль';

  @override
  String get unitNameBar => 'Бар';

  @override
  String get unitNameAtm => 'Атмосфера';

  @override
  String get unitNamePsi => 'PSI';

  @override
  String get unitNameMmhg => 'Миллиметр рт.ст.';

  @override
  String get unitNameInhg => 'Дюйм рт.ст.';

  @override
  String get unitNameNm => 'Ньютон-метр';

  @override
  String get unitNameKgfm => 'Килограмм-сила-метр';

  @override
  String get unitNameFtlb => 'Фут-фунт';

  @override
  String get unitNameInlb => 'Дюйм-фунт';

  @override
  String get unitNameA => 'Ампер';

  @override
  String get unitNameMa => 'Миллиампер';

  @override
  String get unitNameKa => 'Килоампер';

  @override
  String get unitNameV => 'Вольт';

  @override
  String get unitNameMv => 'Милливольт';

  @override
  String get unitNameKv => 'Киловольт';

  @override
  String get unitNameW => 'Ватт';

  @override
  String get unitNameKw => 'Киловатт';

  @override
  String get unitNameMw => 'Мегаватт';

  @override
  String get unitNameHp => 'Лошадиная сила';

  @override
  String get unitNameHpMetric => 'Лошадиная сила (метрическая)';

  @override
  String get unitNameBtuh => 'BTU в час';

  @override
  String get unitNameFtLbS => 'Фут-фунт в секунду';

  @override
  String get unitNameKgM3 => 'Килограмм на куб.метр';

  @override
  String get unitNameGCm3 => 'Грамм на куб.сантиметр';

  @override
  String get unitNameLbFt3 => 'Фунт на куб.фут';

  @override
  String get unitNameGMl => 'Грамм на миллилитр';

  @override
  String get unitNameLps => 'Литры в секунду';

  @override
  String get unitNameM3h => 'Кубические метры в час';

  @override
  String get unitNameGpm => 'Галлоны в минуту';

  @override
  String get unitNameCfm => 'Кубические футы в минуту';

  @override
  String get unitNameCfs => 'Кубические футы в секунду';

  @override
  String get unitNameKgL => 'Килограмм на литр';

  @override
  String get unitNameLbGal => 'Фунт на галлон';

  @override
  String get unitNameOzGal => 'Унция на галлон';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsDescription => 'Настройки приложения: язык, единицы измерения и другие параметры';

  @override
  String get languageTitle => 'Язык';

  @override
  String get languageRussian => 'Русский';

  @override
  String get languageEnglish => 'Английский';

  @override
  String get languageRussianDescription => 'Русский язык интерфейса';

  @override
  String get languageEnglishDescription => 'English interface language';

  @override
  String languageChanged(Object language) {
    return 'Язык изменен на $language';
  }

  @override
  String errorLoadingSettings(Object error) {
    return 'Ошибка загрузки настроек: $error';
  }

  @override
  String errorSavingSettings(Object error) {
    return 'Ошибка сохранения настроек: $error';
  }

  @override
  String getLanguageName(String languageCode) {
    String _temp0 = intl.Intl.selectLogic(
      languageCode,
      {
        'ru': 'Русский',
        'en': 'Английский',
        'other': 'Неизвестный',
      },
    );
    return '$_temp0';
  }

  @override
  String getLanguageDescription(String languageCode) {
    String _temp0 = intl.Intl.selectLogic(
      languageCode,
      {
        'ru': 'Русский язык интерфейса',
        'en': 'English interface language',
        'other': 'Неизвестный язык',
      },
    );
    return '$_temp0';
  }

  @override
  String get hvacHeatingEstimatorTitle => 'Оценщик отопления';

  @override
  String get roomAreaHelper => 'Площадь помещения';

  @override
  String get selectRoomTypeHelper => 'Выберите тип помещения';

  @override
  String get temperatureDifferenceHelperHeating => 'Разница между желаемой и наружной температурой';

  @override
  String get ductAreaHelper => 'Площадь сечения воздуховода или отверстия';

  @override
  String get airVelocityHelper => 'Скорость потока воздуха';

  @override
  String get atticAreaHelper => 'Общая площадь чердака';

  @override
  String get heatingFormulaWhere => 'где:';

  @override
  String heatingFormulaPowerUnit(Object description, Object unit) {
    return '$unit - $description';
  }

  @override
  String heatingFormulaAreaUnit(Object unit) {
    return 'Площадь в $unit';
  }

  @override
  String heatingFormulaTempUnit(Object unit) {
    return 'Разница температур в $unit';
  }

  @override
  String get heatingFormulaCoefficient => 'Коэффициент зависит от типа помещения';

  @override
  String requiredHeatingPower(String value, String unit) {
    return 'Требуемая мощность отопления: $value $unit';
  }

  @override
  String get base1Label => 'Основание 1';

  @override
  String get base2Label => 'Основание 2';

  @override
  String get horizontalDistanceLabel => 'Горизонтальное расстояние';

  @override
  String get angleDegreesLabel => 'Угол наклона (градусы)';

  @override
  String get wallAreaLabel => 'Площадь стены';

  @override
  String get openingAreaLabel => 'Площадь проемов (окна, двери)';

  @override
  String get openingAreaHelper => 'Оставьте пустым, если проемов нет';

  @override
  String get blockAreaLabel => 'Площадь одного блока/кирпича';

  @override
  String get wasteFactorLabel => 'Коэффициент запаса';

  @override
  String get wasteFactorHelper => 'Обычно 1.05-1.10 (5-10% запас)';

  @override
  String get concreteVolumeLabel => 'Объем бетона (м³)';

  @override
  String get cementConsumptionLabel => 'Расход цемента (кг/м³)';

  @override
  String get cementConsumptionHelper => 'Обычно 300-400 кг/м³ для М300-М400';

  @override
  String get bagWeightLabel => 'Вес мешка (кг)';

  @override
  String get bagWeightHelper => 'Обычно 50 кг';

  @override
  String get foundationLengthLabel => 'Длина фундамента';

  @override
  String get foundationWidthLabel => 'Ширина фундамента';

  @override
  String get foundationHeightLabel => 'Высота фундамента';

  @override
  String get areaUnitLabel => 'Единица измерения площади';

  @override
  String get lengthUnitLabel => 'Единица измерения длины';

  @override
  String get volumeUnitLabel => 'Единица измерения объема';

  @override
  String get enterValueHelper => 'Введите значение';

  @override
  String get enterTemperatureHelper => 'Введите температуру для конвертации';

  @override
  String unitNameFormat(String symbol, String name) {
    return '$symbol - $name';
  }

  @override
  String unitFormat(String name, String symbol) {
    return '$name ($symbol)';
  }

  @override
  String get swapUnitsTooltip => 'Поменять местами';

  @override
  String get swapUnits => 'Поменять местами';

  @override
  String get converterVolumeTitle => 'Конвертер объёма';

  @override
  String get converterWeightTitle => 'Конвертер веса';

  @override
  String get converterLengthTitle => 'Конвертер длины';

  @override
  String get converterPressureTitle => 'Конвертер давления';

  @override
  String get converterTemperatureTitle => 'Конвертер температуры';

  @override
  String get converterTorqueTitle => 'Конвертер крутящего момента';

  @override
  String get converterMomentTitle => 'Конвертер момента';

  @override
  String get converterMechanicalPowerTitle => 'Конвертер механической мощности';

  @override
  String get converterFlowRateTitle => 'Конвертер расхода';

  @override
  String get converterElectricalVoltageTitle => 'Конвертер электрического напряжения';

  @override
  String get converterElectricalPowerTitle => 'Конвертер электрической мощности';

  @override
  String get converterElectricalCurrentTitle => 'Конвертер электрического тока';

  @override
  String get converterDensityTitle => 'Конвертер плотности';

  @override
  String get converterAirPressureTitle => 'Конвертер давления воздуха';

  @override
  String get converterFluidTitle => 'Конвертер жидкости';

  @override
  String get converterWeightOfLiquidsTitle => 'Конвертер веса жидкостей';

  @override
  String get results => 'Результаты:';

  @override
  String get fanCatalog => 'Каталог вентиляторов';

  @override
  String get suitableFans => 'Подходящие вентиляторы';

  @override
  String get unsuitableFans => 'Неподходящие вентиляторы';

  @override
  String get fansNotFound => 'Вентиляторы не найдены';

  @override
  String get chart => 'График';

  @override
  String get select => 'Выбрать';

  @override
  String get selectFan => 'Выбрать вентилятор';

  @override
  String selectFanMessage(String manufacturer, String model, String pressure, String power) {
    return 'Вентилятор \"$manufacturer $model\" будет выбран для проекта.\n\nРабочее давление: $pressure Па\nМощность: $power кВт';
  }

  @override
  String fanSelected(String manufacturer, String model) {
    return 'Вентилятор \"$manufacturer $model\" выбран';
  }

  @override
  String get workingPressure => 'Рабочее давление';

  @override
  String get power => 'Мощность';

  @override
  String get calculatorsNotFound => 'Калькуляторы не найдены';

  @override
  String get parameters => 'Параметры:';

  @override
  String get workingPoint => 'Рабочая точка:';

  @override
  String get flow => 'Расход:';

  @override
  String get pressure => 'Давление:';

  @override
  String get systemCurve => 'Кривая системы:';

  @override
  String get constructionCategory => 'Строительство';

  @override
  String get hvacCategory => 'HVAC';

  @override
  String get electricalCategory => 'Электрика';

  @override
  String get convertersCategory => 'Конвертеры';

  @override
  String get suitable => 'Подходит';

  @override
  String get notSuitable => 'Не подходит';
}
