// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get applicationName => 'Engineering Calculator';

  @override
  String get ok => 'OK';

  @override
  String get done => 'Done';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get edit => 'Edit';

  @override
  String get save => 'Save';

  @override
  String get calculate => 'Calculate';

  @override
  String get calculateAirExchange => 'Calculate Air Exchange';

  @override
  String get selectCategory => 'Select category';

  @override
  String get selectUnit => 'Select unit';

  @override
  String get back => 'Back';

  @override
  String get requiredFieldError => 'Please fill in the required field';

  @override
  String get invalidFieldValueError => 'Invalid format';

  @override
  String minValueError(String value) {
    return 'Minimum value: $value';
  }

  @override
  String maxValueError(String value) {
    return 'Maximum value: $value';
  }

  @override
  String get valueMustBePositive => 'Value must be greater than 0';

  @override
  String get valueCannotBeNegative => 'Value cannot be negative';

  @override
  String get unitConversionError => 'Unit conversion error';

  @override
  String get chartConversionError => 'Failed to convert chart to image';

  @override
  String get airFlowUnitLabel => 'Air Flow, m³/s';

  @override
  String get pressureUnitLabel => 'Pressure, Pa';

  @override
  String get powerUnitLabel => 'Power, kW';

  @override
  String airFlowValue(String value) {
    return '$value m³/s';
  }

  @override
  String pressureValue(String value) {
    return '$value Pa';
  }

  @override
  String powerValue(String value) {
    return '$value kW';
  }

  @override
  String systemCurveCoefficient(String value) {
    return 'K = $value Pa/(m³/s)²';
  }

  @override
  String get hvacReportTitle => 'Ventilation Calculation Report';

  @override
  String get projectLabel => 'Project';

  @override
  String get dateLabel => 'Date';

  @override
  String get versionLabel => 'Version';

  @override
  String get inputDataTitle => 'Input Data';

  @override
  String get airFlowLabelSimple => 'Air Flow';

  @override
  String get totalPressureLossLabel => 'Total Pressure Loss';

  @override
  String get systemCoefficientLabel => 'System Coefficient (K)';

  @override
  String get calculationResultsTitle => 'Calculation Results';

  @override
  String get workingPointFlowLabel => 'Working Point (Flow)';

  @override
  String get workingPointPressureLabel => 'Working Point (Pressure)';

  @override
  String get requiredPowerLabel => 'Required Power';

  @override
  String get equipmentSelectionTitle => 'Equipment Selection';

  @override
  String get selectedFanLabel => 'Selected Fan';

  @override
  String get fanComparisonTitle => 'Fan Comparison';

  @override
  String get fanLabel => 'Fan';

  @override
  String get pressureColumnLabel => 'Pressure, Pa';

  @override
  String get powerColumnLabel => 'Power, kW';

  @override
  String get statusColumnLabel => 'Status';

  @override
  String get formula => 'Formula:';

  @override
  String get result => 'Result';

  @override
  String get clearTapeTitle => 'Clear Tape?';

  @override
  String get clearTapeMessage => 'Are you sure you want to clear the entire operation tape?';

  @override
  String get clearTapeConfirm => 'Clear';

  @override
  String get paperlessTapeTitle => 'Paperless Tape';

  @override
  String get tapeEmpty => 'Tape is empty';

  @override
  String get tapeEmptyHint => 'Perform operations to see them here';

  @override
  String get calculatorTab => 'Calculator';

  @override
  String get calculationsTab => 'Calculations';

  @override
  String get notebookTab => 'Notebook';

  @override
  String get calculatorTitle => 'Engineering Calculator';

  @override
  String get historyTitle => 'Calculation History';

  @override
  String get measurementSettingsTooltip => 'Measurement units settings';

  @override
  String get switchToSimpleModeTooltip => 'Switch to simple mode';

  @override
  String get switchToScientificModeTooltip => 'Switch to scientific mode';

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
  String get clearHistoryTitle => 'Clear History';

  @override
  String get clearHistoryMessage => 'Are you sure you want to delete all calculation history?';

  @override
  String get clearHistoryConfirm => 'Clear';

  @override
  String get deleteItemTitle => 'Delete Item';

  @override
  String deleteItemMessage(Object expression, Object result) {
    return 'Delete \"$expression = $result\"?';
  }

  @override
  String get deleteItemConfirm => 'Delete';

  @override
  String get selectPipeMaterialTitle => 'Select Pipe Material';

  @override
  String get selectPipeSizeTitle => 'Select Pipe Size';

  @override
  String get manualPipeSizeInput => 'Enter Pipe Size';

  @override
  String get pipeSizeInInches => 'Size (inches)';

  @override
  String get manualInput => 'Manual Input';

  @override
  String get confirm => 'Confirm';

  @override
  String pipeSizeNotFoundApproximate(String size) {
    return 'Specification for size $size\" not found. Using approximate values.';
  }

  @override
  String get pipeSizeSearch => 'Search';

  @override
  String get pipeSizeSearchHint => 'Enter size to search';

  @override
  String get pipeSizeOd => 'OD:';

  @override
  String get pipeSizeId => 'ID:';

  @override
  String get pipeSizeThickness => 'Thickness:';

  @override
  String get pipeSizeWeight => 'Weight:';

  @override
  String get pipeSizeWeightUnit => 'lb/ft';

  @override
  String pipeSizeDisplayFormat(String size, String od, String id, String weight, String unit) {
    return 'Size: $size\", OD: $od\", ID: $id\", Weight: $weight $unit';
  }

  @override
  String get calculationsTitle => 'Calculations';

  @override
  String get selectCalculationCategory => 'Select calculation category:';

  @override
  String get calculationScreenInDevelopment => 'Calculation screen in development';

  @override
  String get electricalCategoryName => 'Electrical';

  @override
  String get electricalCategoryDescription => 'Electrical parameter calculations';

  @override
  String get electricalCalculationsTitle => 'Electrical Calculations';

  @override
  String get hvacCategoryName => 'Heating and Air Conditioning';

  @override
  String get hvacCategoryDescription => 'Heating and air conditioning system calculations';

  @override
  String get hvacCalculationsTitle => 'Heating and Air Conditioning';

  @override
  String get phoneMeasurementCategoryName => 'Phone Measurements';

  @override
  String get phoneMeasurementCategoryDescription => 'Measurements using phone sensors';

  @override
  String get phoneMeasurementTitle => 'Phone Measurements';

  @override
  String get convertersCategoryName => 'Converters';

  @override
  String get convertersCategoryDescription => 'Unit conversion';

  @override
  String get convertersTitle => 'Converters';

  @override
  String get unitConverterTitle => 'Unit Converter';

  @override
  String get selectUnitCategory => 'Select unit category';

  @override
  String get categoryLabel => 'Category:';

  @override
  String get enterValue => 'Enter value';

  @override
  String get fromLabel => 'From';

  @override
  String get toLabel => 'To';

  @override
  String get enterValueAndSelectUnits => 'Enter value and select units';

  @override
  String get constructionCategoryName => 'Construction';

  @override
  String get constructionCategoryDescription => 'Construction calculations for private house';

  @override
  String get electricalCalculationsSubcategoryName => 'Electrical Calculations';

  @override
  String get hvacExhaustFanByFixturesSubcategoryName => 'Exhaust Fan Size by Equipment';

  @override
  String get hvacExhaustFanByRoomSizeSubcategoryName => 'Exhaust Fan Size by Room Size';

  @override
  String get hvacWholeHouseFanSubcategoryName => 'Whole House Fan';

  @override
  String get hvacAirFlowSubcategoryName => 'Air Flow';

  @override
  String get hvacAtticVentilationSubcategoryName => 'Attic Ventilation';

  @override
  String get hvacHeatingEstimatorSubcategoryName => 'Heating Estimator';

  @override
  String get phoneHeightEstimateSubcategoryName => 'Height Estimate';

  @override
  String get phoneGradeSlopeSubcategoryName => 'Grade and Slope';

  @override
  String get phoneTriangleLevelSubcategoryName => 'Triangle - Level';

  @override
  String get phoneTriangleUnevenSubcategoryName => 'Triangle - Uneven';

  @override
  String get phoneHorizontalLevelSubcategoryName => 'Horizontal Level and Offset';

  @override
  String get phoneVerticalLevelSubcategoryName => 'Vertical Level and Offset';

  @override
  String get converterAirPressureSubcategoryName => 'Air Pressure';

  @override
  String get converterDensitySubcategoryName => 'Density';

  @override
  String get converterElectricalCurrentSubcategoryName => 'Electrical Current';

  @override
  String get converterElectricalPowerSubcategoryName => 'Electrical Power';

  @override
  String get converterElectricalVoltageSubcategoryName => 'Electrical Voltage';

  @override
  String get converterFlowRateSubcategoryName => 'Flow Rate';

  @override
  String get converterFluidSubcategoryName => 'Fluid';

  @override
  String get converterLengthSubcategoryName => 'Length';

  @override
  String get converterMechanicalPowerSubcategoryName => 'Mechanical Power';

  @override
  String get converterMomentSubcategoryName => 'Moment';

  @override
  String get converterPressureSubcategoryName => 'Pressure';

  @override
  String get converterTemperatureSubcategoryName => 'Temperature';

  @override
  String get converterTorqueSubcategoryName => 'Torque';

  @override
  String get converterWeightSubcategoryName => 'Weight';

  @override
  String get converterWeightOfLiquidsSubcategoryName => 'Weight of Liquids';

  @override
  String get constructionRectangleAreaSubcategoryName => 'Rectangle Area';

  @override
  String get constructionTriangleAreaSubcategoryName => 'Triangle Area';

  @override
  String get constructionTrapezoidAreaSubcategoryName => 'Trapezoid Area';

  @override
  String get constructionVolumeBoxSubcategoryName => 'Box Volume';

  @override
  String get constructionVolumeCylinderSubcategoryName => 'Cylinder Volume';

  @override
  String get constructionSlopePercentSubcategoryName => 'Slope Percent';

  @override
  String get constructionElevationSubcategoryName => 'Elevation Calculation';

  @override
  String get constructionRafterLengthSubcategoryName => 'Rafter Length';

  @override
  String get constructionRoofAreaSingleSubcategoryName => 'Roof Area (Single Slope)';

  @override
  String get constructionRoofAreaDoubleSubcategoryName => 'Roof Area (Double Slope)';

  @override
  String get constructionConcreteFoundationSubcategoryName => 'Concrete for Foundation';

  @override
  String get constructionBrickCountSubcategoryName => 'Brick/Block Count';

  @override
  String get constructionCementBagsSubcategoryName => 'Cement Bags Count';

  @override
  String get radiusLabel => 'Radius';

  @override
  String get lengthLabelSimple => 'Length';

  @override
  String get widthLabelSimple => 'Width';

  @override
  String get angleLabel => 'Slope angle (degrees)';

  @override
  String get hvacExhaustFanByRoomSizeTitle => 'Air Exchange Calculation by Room Size';

  @override
  String get hvacExhaustFanByEquipmentTitle => 'Exhaust Fan Size by Equipment';

  @override
  String get hvacAtticVentilationTitle => 'Attic Ventilation';

  @override
  String get hvacWholeHouseFanTitle => 'Whole House Fan Calculation';

  @override
  String get wholeHouseFanTitle => 'Whole House Fan';

  @override
  String get calculationFormula => 'Calculation Formula';

  @override
  String requiredFanSize(String value, String unit) {
    return 'Required whole house fan size: $value $unit';
  }

  @override
  String get airFlowTitle => 'Air Flow';

  @override
  String get airExchangeCalculation => 'Air Exchange Calculation';

  @override
  String get airExchangeFormula => 'L = n × V (by air changes) or L = N × L_person (by people)';

  @override
  String get airExchangeFormulaTooltip => 'L - air flow rate (m³/h)\nn - air change rate (1/h)\nV - room volume (m³)\nN - number of people\nL_person - air rate per person (m³/h)';

  @override
  String get airExchangeDescription => 'Air exchange calculation for normal microclimate: fresh air, removal of carbon dioxide, moisture, odors and harmful substances.';

  @override
  String get calculationMethod => 'Calculation Method';

  @override
  String get roomType => 'Room Type';

  @override
  String get roomDimensions => 'Room Dimensions';

  @override
  String areaLabel(Object unit) {
    return 'Area ($unit)';
  }

  @override
  String velocityLabel(Object unit) {
    return 'Velocity ($unit)';
  }

  @override
  String atticAreaLabel(Object unit) {
    return 'Attic Area ($unit)';
  }

  @override
  String lengthLabel(Object unit) {
    return 'Length ($unit)';
  }

  @override
  String widthLabel(Object unit) {
    return 'Width ($unit)';
  }

  @override
  String heightLabel(Object unit) {
    return 'Height ($unit)';
  }

  @override
  String get peopleCountLabel => 'Number of People';

  @override
  String get roomDimensionsHelper => 'Internal room dimensions';

  @override
  String get peopleCountHelper => 'Number of people in the room';

  @override
  String get thermalLoadCalculation => 'Ventilation Calculation by Thermal Load';

  @override
  String get thermalLoadFormula => 'CFM = BTU/hour / (1.08 × ΔT)';

  @override
  String get thermalLoadFormulaTooltip => 'CFM - air flow rate (cubic feet/min)\nBTU/hour - equipment thermal power\n1.08 - air constant\nΔT - temperature difference (°F)';

  @override
  String get thermalLoadDescription => 'This calculation determines the required fan capacity to remove heat generated by equipment (stove, oven, dryer, etc.)';

  @override
  String equipmentPowerLabel(Object unit) {
    return 'Equipment Thermal Power ($unit)';
  }

  @override
  String get equipmentPowerHelper => 'For example: stove 3000 W, oven 2000 W, dryer 5000 W';

  @override
  String temperatureDifferenceLabel(Object unit) {
    return 'Temperature Difference ($unit)';
  }

  @override
  String get temperatureDifferenceHelper => 'For example: 20°C for kitchen, 15°C for bathroom';

  @override
  String get wholeHouseFanFormula => 'CFM = House Area × 0.35';

  @override
  String get wholeHouseFanFormulaTooltip => 'CFM - air flow rate (cubic feet/min)\nHouse Area - total house area (sq ft)\n0.35 - coefficient for residential houses';

  @override
  String houseAreaLabel(Object unit) {
    return 'House Area ($unit)';
  }

  @override
  String get houseAreaHelper => 'Total house area';

  @override
  String get thermalLoadCalculationTitle => 'Ventilation Calculation by Thermal Load';

  @override
  String get calculateButton => 'Calculate';

  @override
  String get resultTitle => 'Calculation Result';

  @override
  String get airFlowDescriptionMetric => 'cubic meters per minute';

  @override
  String get airFlowDescriptionImperial => 'cubic feet per minute';

  @override
  String get powerDescriptionMetric => 'watts';

  @override
  String get powerDescriptionImperial => 'British thermal units per hour';

  @override
  String get whereLabel => 'where:';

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
  String get fanCapacityResult => 'Fan Capacity';

  @override
  String get fanCapacityDescription => 'Required fan capacity to remove heat from equipment';

  @override
  String voltageLabel(Object unit) {
    return 'Voltage ($unit)';
  }

  @override
  String powerLabel(Object unit) {
    return 'Power ($unit)';
  }

  @override
  String currentLabel(Object unit) {
    return 'Current ($unit)';
  }

  @override
  String get selectCalculationType => 'Select calculation type';

  @override
  String get ampsFromVoltsPower => 'Amps from volts and power';

  @override
  String get voltsFromAmpsPower => 'Volts from amps and power';

  @override
  String get powerFromAmpsVolts => 'Power from amps and volts';

  @override
  String get ampsCalculationDescription => 'Current calculation by formula: I = P / U';

  @override
  String get voltsCalculationDescription => 'Voltage calculation by formula: U = P / I';

  @override
  String get powerCalculationDescription => 'Power calculation by formula: P = U × I';

  @override
  String get ampsFormula => 'I = P / U';

  @override
  String get voltsFormula => 'U = P / I';

  @override
  String get powerFormula => 'P = U × I';

  @override
  String get ampsResult => 'Current';

  @override
  String get voltsResult => 'Voltage';

  @override
  String get powerResult => 'Power';

  @override
  String get measurementSettingsTitle => 'Measurement Units';

  @override
  String get measurementSystemTitle => 'Measurement System';

  @override
  String get measurementSystemDescription => 'Select the measurement system for calculations. This will affect the display of results in various calculators.';

  @override
  String get lengthUnitLabelShort => 'Length:';

  @override
  String get areaUnitLabelShort => 'Area:';

  @override
  String get weightUnitLabelShort => 'Weight:';

  @override
  String get temperatureUnitLabelShort => 'Temperature:';

  @override
  String get metricSystemName => 'Metric';

  @override
  String get metricSystemDescription => 'Meters, kilograms, liters';

  @override
  String get imperialSystemName => 'Imperial';

  @override
  String get imperialSystemDescription => 'Feet, pounds, gallons';

  @override
  String get englishSystemName => 'English';

  @override
  String get englishSystemDescription => 'Yards, stones, pints';

  @override
  String get notebookTitle => 'Notebook';

  @override
  String get createNoteTooltip => 'Create note';

  @override
  String get searchNotesHint => 'Search notes...';

  @override
  String get noNotes => 'No notes';

  @override
  String get createFirstNoteHint => 'Press + to create your first note';

  @override
  String get emptyNote => 'Empty note';

  @override
  String get newNote => 'New note';

  @override
  String get editNote => 'Edit note';

  @override
  String get draft => 'Draft';

  @override
  String get exportAsMarkdown => 'Export as Markdown';

  @override
  String get exportAsPdf => 'Export as PDF';

  @override
  String get export => 'Export';

  @override
  String get noteTitleHint => 'Note title...';

  @override
  String get noteContentHint => 'Start writing your note...\n\nMarkdown supported:\n**bold text**\n*italic*\n# heading\n- list\n[link](url)\n`code`';

  @override
  String get editModeTooltip => 'Edit mode';

  @override
  String get previewModeTooltip => 'Preview';

  @override
  String get saveNoteTooltip => 'Save note';

  @override
  String get justNow => 'Just now';

  @override
  String daysAgo(int count) {
    return '$count days ago';
  }

  @override
  String hoursAgo(int count) {
    return '$count hours ago';
  }

  @override
  String minutesAgo(int count) {
    return '$count minutes ago';
  }

  @override
  String errorOpeningNoteEditor(String error) {
    return 'Error opening note editor: $error';
  }

  @override
  String get deleteNoteTitle => 'Delete Note?';

  @override
  String deleteNoteMessage(Object title) {
    return 'Are you sure you want to delete note \"$title\"?';
  }

  @override
  String get deleteNoteConfirm => 'Delete';

  @override
  String get noNotesTitle => 'No Notes';

  @override
  String get noNotesMessage => 'Create your first note by pressing the + button';

  @override
  String get selectCategoryHint => 'Select category';

  @override
  String get enterValueLabel => 'Enter value';

  @override
  String get selectUnitHint => 'Select unit';

  @override
  String get convertButton => 'Convert';

  @override
  String get resultLabel => 'Result';

  @override
  String get phoneInputInvalidPhoneNumber => 'Invalid phone number format';

  @override
  String get phoneInputCountryPickerTitle => 'Select country';

  @override
  String get invalidLinkError => 'Invalid link format';

  @override
  String invalidFieldMaxLengthError(Object count) {
    return 'No more than $count characters';
  }

  @override
  String get shortMin => 'min';

  @override
  String get shortHour => 'h';

  @override
  String get shortDay => 'd';

  @override
  String get shortMonth => 'mo';

  @override
  String get through => 'through';

  @override
  String get calculatorError => 'Error';

  @override
  String calculationError(Object error) {
    return 'Calculation error: $error';
  }

  @override
  String get divisionByZeroError => 'Division by zero';

  @override
  String get squareRootOfNegativeError => 'Square root of negative number';

  @override
  String get noDescriptionAvailable => 'No description available';

  @override
  String get close => 'Close';

  @override
  String get errorLoadingMeasurementSystem => 'Error loading measurement system';

  @override
  String get errorSettingUnit => 'Error setting unit';

  @override
  String get errorUnitConversion => 'Error converting units';

  @override
  String get errorConvertingToBaseUnit => 'Error converting to base unit';

  @override
  String get errorParsingValue => 'Error parsing value';

  @override
  String get errorCalculation => 'Calculation error';

  @override
  String get errorCircleCalculation => 'Error calculating Circle';

  @override
  String get errorPressureCalculation => 'Error calculating Pressure';

  @override
  String get errorForceCalculation => 'Error calculating Force';

  @override
  String get errorAreaCalculation => 'Error calculating Area';

  @override
  String get errorFlowCalculation => 'Error calculating Flow';

  @override
  String get errorVelocityCalculation => 'Error calculating Velocity';

  @override
  String get errorAngleCalculation => 'Error calculating angle';

  @override
  String get errorToArcCalculation => 'Error calculating T.O./Arc';

  @override
  String get errorSelectingMaterial => 'Error selecting material';

  @override
  String get errorSelectingPipeSize => 'Error selecting pipe size';

  @override
  String get errorSelectingElbowType => 'Error selecting elbow type';

  @override
  String get errorPercentCalculation => 'Error calculating percent';

  @override
  String get errorOffsetCalculation => 'Error processing Offset';

  @override
  String get errorRunCalculation => 'Error processing Run';

  @override
  String get errorTravelCalculation => 'Error processing Travel';

  @override
  String get errorCutbackCalculation => 'Error calculating Cutback';

  @override
  String get errorWelderGapSave => 'Error saving Welder\'s Gap';

  @override
  String get errorRollSave => 'Error saving Roll';

  @override
  String get errorDmsDegConversion => 'Error converting DMS ↔ DEG';

  @override
  String get errorLoadingPipeDatabase => 'Error loading pipe database';

  @override
  String get errorLoadingFittingRadiiDatabase => 'Error loading fitting radii database';

  @override
  String get errorGettingHistory => 'Error getting history';

  @override
  String get errorClearingHistory => 'Error clearing history';

  @override
  String get errorDeletingItem => 'Error deleting item';

  @override
  String get errorSavingToMemory => 'Error saving to memory';

  @override
  String get errorMemoryOperation => 'Error with memory operation';

  @override
  String get errorSavingUnitCost => 'Error saving unit cost';

  @override
  String get errorCostCalculation => 'Error calculating cost';

  @override
  String materialLabel(Object material) {
    return 'Material: $material';
  }

  @override
  String materialSizeLabel(Object material, Object size) {
    return 'Material: $material, Size: $size\"';
  }

  @override
  String materialAvailableLabel(Object available, Object material) {
    return 'Material: $material (available: $available)';
  }

  @override
  String constructionCalculationError(Object error) {
    return 'Calculation error: $error';
  }

  @override
  String get lengthWidthHeightMustBePositive => 'Length, width and height must be greater than zero';

  @override
  String get lengthWidthMustBePositive => 'Length and width must be greater than zero';

  @override
  String get widthMustBePositive => 'Width must be greater than zero';

  @override
  String get heightMustBePositive => 'Height must be greater than zero';

  @override
  String get baseHeightMustBePositive => 'Base and height must be greater than zero';

  @override
  String get lengthWidthMustBeNonNegative => 'Length and width must be non-negative';

  @override
  String get baseHeightMustBeNonNegative => 'Base and height must be non-negative';

  @override
  String get lengthWidthHeightMustBeNonNegative => 'Length, width and height must be non-negative';

  @override
  String get areasMustBePositiveWasteFactorGreaterEqualOne => 'Areas must be greater than zero, waste factor >= 1';

  @override
  String get openingAreaCannotExceedWallArea => 'Opening area cannot exceed wall area';

  @override
  String get angleMustBeInRange => 'Angle must be in range (0, 90) degrees';

  @override
  String get runCannotBeZero => 'Horizontal distance cannot be zero';

  @override
  String get slopeDistanceMustBeNonNegative => 'Slope and distance must be non-negative';

  @override
  String get allValuesMustBeNonNegative => 'All values must be non-negative';

  @override
  String get brickSizeWithMortarCannotBeZero => 'Brick size with mortar cannot be zero';

  @override
  String get volumeCementBagWeightMustBePositive => 'All values must be non-negative, bag weight must be greater than zero';

  @override
  String get formulaLabel => 'Formula';

  @override
  String get constructionLengthUnitLabel => 'Length unit';

  @override
  String get constructionAreaUnitLabel => 'Area unit';

  @override
  String get constructionVolumeUnitLabel => 'Volume unit';

  @override
  String get brickCountResultLabel => 'Brick/Block Count';

  @override
  String get cementBagsResultLabel => 'Number of Bags';

  @override
  String get piecesUnit => 'pcs';

  @override
  String get bagsUnit => 'bags';

  @override
  String get brickCountFormula => 'Count = (wall_area - opening_area) / block_area × waste_factor';

  @override
  String get cementBagsFormula => 'Bags = (concrete_volume × cement_kg_per_m³) / bag_weight';

  @override
  String get rectangleAreaFormula => 'A = length × width';

  @override
  String get triangleAreaFormula => 'A = (base × height) / 2';

  @override
  String get trapezoidAreaFormula => 'A = ((base1 + base2) × height) / 2';

  @override
  String get boxVolumeFormula => 'V = length × width × height';

  @override
  String get cylinderVolumeFormula => 'V = π × radius² × height';

  @override
  String get baseLabel => 'Base';

  @override
  String get heightLabelSimple => 'Height';

  @override
  String get rafterLengthResultLabel => 'Rafter length';

  @override
  String get slopePercentResultLabel => 'Slope';

  @override
  String get slopeDegreesResultLabel => 'Slope angle';

  @override
  String get riseLabel => 'Rise';

  @override
  String get runLabel => 'Horizontal distance';

  @override
  String get slopeLabel => 'Slope (%)';

  @override
  String get distanceLabel => 'Distance';

  @override
  String get elevationLabel => 'Elevation';

  @override
  String get calculationModeFromDimensions => 'By width and height';

  @override
  String get calculationModeFromAngle => 'By width and angle';

  @override
  String get elevationFromSlopeMode => 'Calculate elevation';

  @override
  String get distanceFromElevationMode => 'Calculate distance';

  @override
  String get toggleModeTooltip => 'Toggle mode';

  @override
  String get roofAreaSingleFormula => 'A = length × width / cos(angle)';

  @override
  String get roofAreaDoubleFormula => 'A = 2 × (length × width / cos(angle))';

  @override
  String get rafterLengthFromDimensionsFormula => 'L = √(width² + height²)';

  @override
  String get rafterLengthFromAngleFormula => 'L = width / cos(angle)';

  @override
  String get elevationFromSlopeFormula => 'Elevation = (slope / 100) × distance';

  @override
  String get distanceFromElevationFormula => 'Distance = elevation / (slope / 100)';

  @override
  String get slopePercentFormula => 'Slope (%) = (rise / horizontal distance) × 100';

  @override
  String get unitNameMm => 'Millimeter';

  @override
  String get unitNameCm => 'Centimeter';

  @override
  String get unitNameM => 'Meter';

  @override
  String get unitNameKm => 'Kilometer';

  @override
  String get unitNameIn => 'Inch';

  @override
  String get unitNameFt => 'Foot';

  @override
  String get unitNameYd => 'Yard';

  @override
  String get unitNameMi => 'Mile';

  @override
  String get unitNameMm2 => 'Square millimeter';

  @override
  String get unitNameCm2 => 'Square centimeter';

  @override
  String get unitNameM2 => 'Square meter';

  @override
  String get unitNameKm2 => 'Square kilometer';

  @override
  String get unitNameIn2 => 'Square inch';

  @override
  String get unitNameFt2 => 'Square foot';

  @override
  String get unitNameYd2 => 'Square yard';

  @override
  String get unitNameMm3 => 'Cubic millimeter';

  @override
  String get unitNameCm3 => 'Cubic centimeter';

  @override
  String get unitNameM3 => 'Cubic meter';

  @override
  String get unitNameL => 'Liter';

  @override
  String get unitNameIn3 => 'Cubic inch';

  @override
  String get unitNameFt3 => 'Cubic foot';

  @override
  String get unitNameYd3 => 'Cubic yard';

  @override
  String get unitNameGalUs => 'Gallon (US)';

  @override
  String get unitNameGalUk => 'Gallon (UK)';

  @override
  String get unitNameCuFt => 'Cubic foot';

  @override
  String get unitNamePint => 'Pint';

  @override
  String get unitNameQuart => 'Quart';

  @override
  String get unitNameKg => 'Kilogram';

  @override
  String get unitNameG => 'Gram';

  @override
  String get unitNameT => 'Tonne';

  @override
  String get unitNameLb => 'Pound';

  @override
  String get unitNameOz => 'Ounce';

  @override
  String get unitNameSt => 'Stone';

  @override
  String get unitNameCelsius => 'Celsius';

  @override
  String get unitNameFahrenheit => 'Fahrenheit';

  @override
  String get unitNameKelvin => 'Kelvin';

  @override
  String get unitNamePa => 'Pascal';

  @override
  String get unitNameKpa => 'Kilopascal';

  @override
  String get unitNameBar => 'Bar';

  @override
  String get unitNameAtm => 'Atmosphere';

  @override
  String get unitNamePsi => 'PSI';

  @override
  String get unitNameMmhg => 'Millimeter of mercury';

  @override
  String get unitNameInhg => 'Inch of mercury';

  @override
  String get unitNameNm => 'Newton-meter';

  @override
  String get unitNameKgfm => 'Kilogram-force meter';

  @override
  String get unitNameFtlb => 'Foot-pound';

  @override
  String get unitNameInlb => 'Inch-pound';

  @override
  String get unitNameA => 'Ampere';

  @override
  String get unitNameMa => 'Milliampere';

  @override
  String get unitNameKa => 'Kiloampere';

  @override
  String get unitNameV => 'Volt';

  @override
  String get unitNameMv => 'Millivolt';

  @override
  String get unitNameKv => 'Kilovolt';

  @override
  String get unitNameW => 'Watt';

  @override
  String get unitNameKw => 'Kilowatt';

  @override
  String get unitNameMw => 'Megawatt';

  @override
  String get unitNameHp => 'Horsepower';

  @override
  String get unitNameHpMetric => 'Horsepower (metric)';

  @override
  String get unitNameBtuh => 'BTU per hour';

  @override
  String get unitNameFtLbS => 'Foot-pound per second';

  @override
  String get unitNameKgM3 => 'Kilogram per cubic meter';

  @override
  String get unitNameGCm3 => 'Gram per cubic centimeter';

  @override
  String get unitNameLbFt3 => 'Pound per cubic foot';

  @override
  String get unitNameGMl => 'Gram per milliliter';

  @override
  String get unitNameLps => 'Liters per second';

  @override
  String get unitNameM3h => 'Cubic meters per hour';

  @override
  String get unitNameGpm => 'Gallons per minute';

  @override
  String get unitNameCfm => 'Cubic feet per minute';

  @override
  String get unitNameCfs => 'Cubic feet per second';

  @override
  String get unitNameKgL => 'Kilogram per liter';

  @override
  String get unitNameLbGal => 'Pound per gallon';

  @override
  String get unitNameOzGal => 'Ounce per gallon';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsDescription => 'Application settings: language, measurement units and other parameters';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageRussian => 'Russian';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageRussianDescription => 'Russian interface language';

  @override
  String get languageEnglishDescription => 'English interface language';

  @override
  String languageChanged(Object language) {
    return 'Language changed to $language';
  }

  @override
  String errorLoadingSettings(Object error) {
    return 'Error loading settings: $error';
  }

  @override
  String errorSavingSettings(Object error) {
    return 'Error saving settings: $error';
  }

  @override
  String getLanguageName(String languageCode) {
    String _temp0 = intl.Intl.selectLogic(
      languageCode,
      {
        'ru': 'Russian',
        'en': 'English',
        'other': 'Unknown',
      },
    );
    return '$_temp0';
  }

  @override
  String getLanguageDescription(String languageCode) {
    String _temp0 = intl.Intl.selectLogic(
      languageCode,
      {
        'ru': 'Russian interface language',
        'en': 'English interface language',
        'other': 'Unknown language',
      },
    );
    return '$_temp0';
  }

  @override
  String get hvacHeatingEstimatorTitle => 'Heating Estimator';

  @override
  String get roomAreaHelper => 'Room area';

  @override
  String get selectRoomTypeHelper => 'Select room type';

  @override
  String get temperatureDifferenceHelperHeating => 'Difference between desired and outdoor temperature';

  @override
  String get ductAreaHelper => 'Duct cross-sectional area or opening';

  @override
  String get airVelocityHelper => 'Air flow velocity';

  @override
  String get atticAreaHelper => 'Total attic area';

  @override
  String get heatingFormulaWhere => 'where:';

  @override
  String heatingFormulaPowerUnit(Object description, Object unit) {
    return '$unit - $description';
  }

  @override
  String heatingFormulaAreaUnit(Object unit) {
    return 'Area in $unit';
  }

  @override
  String heatingFormulaTempUnit(Object unit) {
    return 'Temperature difference in $unit';
  }

  @override
  String get heatingFormulaCoefficient => 'Coefficient depends on room type';

  @override
  String requiredHeatingPower(String value, String unit) {
    return 'Required heating power: $value $unit';
  }

  @override
  String get base1Label => 'Base 1';

  @override
  String get base2Label => 'Base 2';

  @override
  String get horizontalDistanceLabel => 'Horizontal distance';

  @override
  String get angleDegreesLabel => 'Slope angle (degrees)';

  @override
  String get wallAreaLabel => 'Wall area';

  @override
  String get openingAreaLabel => 'Opening area (windows, doors)';

  @override
  String get openingAreaHelper => 'Leave empty if there are no openings';

  @override
  String get blockAreaLabel => 'Area of one block/brick';

  @override
  String get wasteFactorLabel => 'Waste factor';

  @override
  String get wasteFactorHelper => 'Usually 1.05-1.10 (5-10% waste)';

  @override
  String get concreteVolumeLabel => 'Concrete volume (m³)';

  @override
  String get cementConsumptionLabel => 'Cement consumption (kg/m³)';

  @override
  String get cementConsumptionHelper => 'Usually 300-400 kg/m³ for M300-M400';

  @override
  String get bagWeightLabel => 'Bag weight (kg)';

  @override
  String get bagWeightHelper => 'Usually 50 kg';

  @override
  String get foundationLengthLabel => 'Foundation length';

  @override
  String get foundationWidthLabel => 'Foundation width';

  @override
  String get foundationHeightLabel => 'Foundation height';

  @override
  String get areaUnitLabel => 'Area unit';

  @override
  String get lengthUnitLabel => 'Length unit';

  @override
  String get volumeUnitLabel => 'Volume unit';

  @override
  String get enterValueHelper => 'Enter value';

  @override
  String get enterTemperatureHelper => 'Enter temperature to convert';

  @override
  String unitNameFormat(String symbol, String name) {
    return '$symbol - $name';
  }

  @override
  String unitFormat(String name, String symbol) {
    return '$name ($symbol)';
  }

  @override
  String get swapUnitsTooltip => 'Swap units';

  @override
  String get swapUnits => 'Swap units';

  @override
  String get converterVolumeTitle => 'Volume Converter';

  @override
  String get converterWeightTitle => 'Weight Converter';

  @override
  String get converterLengthTitle => 'Length Converter';

  @override
  String get converterPressureTitle => 'Pressure Converter';

  @override
  String get converterTemperatureTitle => 'Temperature Converter';

  @override
  String get converterTorqueTitle => 'Torque Converter';

  @override
  String get converterMomentTitle => 'Moment Converter';

  @override
  String get converterMechanicalPowerTitle => 'Mechanical Power Converter';

  @override
  String get converterFlowRateTitle => 'Flow Rate Converter';

  @override
  String get converterElectricalVoltageTitle => 'Electrical Voltage Converter';

  @override
  String get converterElectricalPowerTitle => 'Electrical Power Converter';

  @override
  String get converterElectricalCurrentTitle => 'Electrical Current Converter';

  @override
  String get converterDensityTitle => 'Density Converter';

  @override
  String get converterAirPressureTitle => 'Air Pressure Converter';

  @override
  String get converterFluidTitle => 'Fluid Converter';

  @override
  String get converterWeightOfLiquidsTitle => 'Weight of Liquids Converter';

  @override
  String get results => 'Results:';

  @override
  String get fanCatalog => 'Fan Catalog';

  @override
  String get suitableFans => 'Suitable Fans';

  @override
  String get unsuitableFans => 'Unsuitable Fans';

  @override
  String get fansNotFound => 'Fans not found';

  @override
  String get chart => 'Chart';

  @override
  String get select => 'Select';

  @override
  String get selectFan => 'Select Fan';

  @override
  String selectFanMessage(String manufacturer, String model, String pressure, String power) {
    return 'Fan \"$manufacturer $model\" will be selected for the project.\n\nWorking pressure: $pressure Pa\nPower: $power kW';
  }

  @override
  String fanSelected(String manufacturer, String model) {
    return 'Fan \"$manufacturer $model\" selected';
  }

  @override
  String get workingPressure => 'Working Pressure';

  @override
  String get power => 'Power';

  @override
  String get calculatorsNotFound => 'Calculators not found';

  @override
  String get parameters => 'Parameters:';

  @override
  String get workingPoint => 'Working Point:';

  @override
  String get flow => 'Flow:';

  @override
  String get pressure => 'Pressure:';

  @override
  String get systemCurve => 'System Curve:';

  @override
  String get constructionCategory => 'Construction';

  @override
  String get hvacCategory => 'HVAC';

  @override
  String get electricalCategory => 'Electrical';

  @override
  String get convertersCategory => 'Converters';

  @override
  String get suitable => 'Suitable';

  @override
  String get notSuitable => 'Not Suitable';
}
