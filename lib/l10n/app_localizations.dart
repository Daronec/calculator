import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru')
  ];

  /// No description provided for @applicationName.
  ///
  /// In en, this message translates to:
  /// **'Engineering Calculator'**
  String get applicationName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @calculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculate;

  /// No description provided for @calculateAirExchange.
  ///
  /// In en, this message translates to:
  /// **'Calculate Air Exchange'**
  String get calculateAirExchange;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategory;

  /// No description provided for @selectUnit.
  ///
  /// In en, this message translates to:
  /// **'Select unit'**
  String get selectUnit;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @requiredFieldError.
  ///
  /// In en, this message translates to:
  /// **'Please fill in the required field'**
  String get requiredFieldError;

  /// No description provided for @invalidFieldValueError.
  ///
  /// In en, this message translates to:
  /// **'Invalid format'**
  String get invalidFieldValueError;

  /// No description provided for @minValueError.
  ///
  /// In en, this message translates to:
  /// **'Minimum value: {value}'**
  String minValueError(String value);

  /// No description provided for @maxValueError.
  ///
  /// In en, this message translates to:
  /// **'Maximum value: {value}'**
  String maxValueError(String value);

  /// No description provided for @valueMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Value must be greater than 0'**
  String get valueMustBePositive;

  /// No description provided for @valueCannotBeNegative.
  ///
  /// In en, this message translates to:
  /// **'Value cannot be negative'**
  String get valueCannotBeNegative;

  /// No description provided for @unitConversionError.
  ///
  /// In en, this message translates to:
  /// **'Unit conversion error'**
  String get unitConversionError;

  /// No description provided for @chartConversionError.
  ///
  /// In en, this message translates to:
  /// **'Failed to convert chart to image'**
  String get chartConversionError;

  /// No description provided for @airFlowUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Air Flow, m³/s'**
  String get airFlowUnitLabel;

  /// No description provided for @pressureUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Pressure, Pa'**
  String get pressureUnitLabel;

  /// No description provided for @powerUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Power, kW'**
  String get powerUnitLabel;

  /// No description provided for @airFlowValue.
  ///
  /// In en, this message translates to:
  /// **'{value} m³/s'**
  String airFlowValue(String value);

  /// No description provided for @pressureValue.
  ///
  /// In en, this message translates to:
  /// **'{value} Pa'**
  String pressureValue(String value);

  /// No description provided for @powerValue.
  ///
  /// In en, this message translates to:
  /// **'{value} kW'**
  String powerValue(String value);

  /// No description provided for @systemCurveCoefficient.
  ///
  /// In en, this message translates to:
  /// **'K = {value} Pa/(m³/s)²'**
  String systemCurveCoefficient(String value);

  /// No description provided for @hvacReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Ventilation Calculation Report'**
  String get hvacReportTitle;

  /// No description provided for @projectLabel.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get projectLabel;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get dateLabel;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get versionLabel;

  /// No description provided for @inputDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Input Data'**
  String get inputDataTitle;

  /// No description provided for @airFlowLabelSimple.
  ///
  /// In en, this message translates to:
  /// **'Air Flow'**
  String get airFlowLabelSimple;

  /// No description provided for @totalPressureLossLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Pressure Loss'**
  String get totalPressureLossLabel;

  /// No description provided for @systemCoefficientLabel.
  ///
  /// In en, this message translates to:
  /// **'System Coefficient (K)'**
  String get systemCoefficientLabel;

  /// No description provided for @calculationResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation Results'**
  String get calculationResultsTitle;

  /// No description provided for @workingPointFlowLabel.
  ///
  /// In en, this message translates to:
  /// **'Working Point (Flow)'**
  String get workingPointFlowLabel;

  /// No description provided for @workingPointPressureLabel.
  ///
  /// In en, this message translates to:
  /// **'Working Point (Pressure)'**
  String get workingPointPressureLabel;

  /// No description provided for @requiredPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Required Power'**
  String get requiredPowerLabel;

  /// No description provided for @equipmentSelectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Equipment Selection'**
  String get equipmentSelectionTitle;

  /// No description provided for @selectedFanLabel.
  ///
  /// In en, this message translates to:
  /// **'Selected Fan'**
  String get selectedFanLabel;

  /// No description provided for @fanComparisonTitle.
  ///
  /// In en, this message translates to:
  /// **'Fan Comparison'**
  String get fanComparisonTitle;

  /// No description provided for @fanLabel.
  ///
  /// In en, this message translates to:
  /// **'Fan'**
  String get fanLabel;

  /// No description provided for @pressureColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Pressure, Pa'**
  String get pressureColumnLabel;

  /// No description provided for @powerColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Power, kW'**
  String get powerColumnLabel;

  /// No description provided for @statusColumnLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusColumnLabel;

  /// No description provided for @formula.
  ///
  /// In en, this message translates to:
  /// **'Formula:'**
  String get formula;

  /// No description provided for @result.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get result;

  /// No description provided for @clearTapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear Tape?'**
  String get clearTapeTitle;

  /// No description provided for @clearTapeMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to clear the entire operation tape?'**
  String get clearTapeMessage;

  /// No description provided for @clearTapeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearTapeConfirm;

  /// No description provided for @paperlessTapeTitle.
  ///
  /// In en, this message translates to:
  /// **'Paperless Tape'**
  String get paperlessTapeTitle;

  /// No description provided for @tapeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Tape is empty'**
  String get tapeEmpty;

  /// No description provided for @tapeEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Perform operations to see them here'**
  String get tapeEmptyHint;

  /// No description provided for @calculatorTab.
  ///
  /// In en, this message translates to:
  /// **'Calculator'**
  String get calculatorTab;

  /// No description provided for @calculationsTab.
  ///
  /// In en, this message translates to:
  /// **'Calculations'**
  String get calculationsTab;

  /// No description provided for @notebookTab.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get notebookTab;

  /// No description provided for @calculatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Engineering Calculator'**
  String get calculatorTitle;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation History'**
  String get historyTitle;

  /// No description provided for @measurementSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Measurement units settings'**
  String get measurementSettingsTooltip;

  /// No description provided for @switchToSimpleModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to simple mode'**
  String get switchToSimpleModeTooltip;

  /// No description provided for @switchToScientificModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Switch to scientific mode'**
  String get switchToScientificModeTooltip;

  /// No description provided for @clearButton.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get clearButton;

  /// No description provided for @backspaceButton.
  ///
  /// In en, this message translates to:
  /// **'⌫'**
  String get backspaceButton;

  /// No description provided for @leftParenthesis.
  ///
  /// In en, this message translates to:
  /// **'('**
  String get leftParenthesis;

  /// No description provided for @rightParenthesis.
  ///
  /// In en, this message translates to:
  /// **')'**
  String get rightParenthesis;

  /// No description provided for @zeroDisplay.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get zeroDisplay;

  /// No description provided for @sinFunction.
  ///
  /// In en, this message translates to:
  /// **'sin'**
  String get sinFunction;

  /// No description provided for @cosFunction.
  ///
  /// In en, this message translates to:
  /// **'cos'**
  String get cosFunction;

  /// No description provided for @tanFunction.
  ///
  /// In en, this message translates to:
  /// **'tan'**
  String get tanFunction;

  /// No description provided for @lnFunction.
  ///
  /// In en, this message translates to:
  /// **'ln'**
  String get lnFunction;

  /// No description provided for @powerOperator.
  ///
  /// In en, this message translates to:
  /// **'^'**
  String get powerOperator;

  /// No description provided for @sqrtFunction.
  ///
  /// In en, this message translates to:
  /// **'√'**
  String get sqrtFunction;

  /// No description provided for @logFunction.
  ///
  /// In en, this message translates to:
  /// **'log'**
  String get logFunction;

  /// No description provided for @piConstant.
  ///
  /// In en, this message translates to:
  /// **'π'**
  String get piConstant;

  /// No description provided for @eConstant.
  ///
  /// In en, this message translates to:
  /// **'e'**
  String get eConstant;

  /// No description provided for @divideOperator.
  ///
  /// In en, this message translates to:
  /// **'÷'**
  String get divideOperator;

  /// No description provided for @multiplyOperator.
  ///
  /// In en, this message translates to:
  /// **'×'**
  String get multiplyOperator;

  /// No description provided for @subtractOperator.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get subtractOperator;

  /// No description provided for @addOperator.
  ///
  /// In en, this message translates to:
  /// **'+'**
  String get addOperator;

  /// No description provided for @equalsOperator.
  ///
  /// In en, this message translates to:
  /// **'='**
  String get equalsOperator;

  /// No description provided for @decimalPoint.
  ///
  /// In en, this message translates to:
  /// **'.'**
  String get decimalPoint;

  /// No description provided for @digit0.
  ///
  /// In en, this message translates to:
  /// **'0'**
  String get digit0;

  /// No description provided for @digit1.
  ///
  /// In en, this message translates to:
  /// **'1'**
  String get digit1;

  /// No description provided for @digit2.
  ///
  /// In en, this message translates to:
  /// **'2'**
  String get digit2;

  /// No description provided for @digit3.
  ///
  /// In en, this message translates to:
  /// **'3'**
  String get digit3;

  /// No description provided for @digit4.
  ///
  /// In en, this message translates to:
  /// **'4'**
  String get digit4;

  /// No description provided for @digit5.
  ///
  /// In en, this message translates to:
  /// **'5'**
  String get digit5;

  /// No description provided for @digit6.
  ///
  /// In en, this message translates to:
  /// **'6'**
  String get digit6;

  /// No description provided for @digit7.
  ///
  /// In en, this message translates to:
  /// **'7'**
  String get digit7;

  /// No description provided for @digit8.
  ///
  /// In en, this message translates to:
  /// **'8'**
  String get digit8;

  /// No description provided for @digit9.
  ///
  /// In en, this message translates to:
  /// **'9'**
  String get digit9;

  /// No description provided for @clearHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear History'**
  String get clearHistoryTitle;

  /// No description provided for @clearHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete all calculation history?'**
  String get clearHistoryMessage;

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clearHistoryConfirm;

  /// No description provided for @deleteItemTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Item'**
  String get deleteItemTitle;

  /// No description provided for @deleteItemMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{expression} = {result}\"?'**
  String deleteItemMessage(Object expression, Object result);

  /// No description provided for @deleteItemConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteItemConfirm;

  /// No description provided for @selectPipeMaterialTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Pipe Material'**
  String get selectPipeMaterialTitle;

  /// No description provided for @selectPipeSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Select Pipe Size'**
  String get selectPipeSizeTitle;

  /// No description provided for @manualPipeSizeInput.
  ///
  /// In en, this message translates to:
  /// **'Enter Pipe Size'**
  String get manualPipeSizeInput;

  /// No description provided for @pipeSizeInInches.
  ///
  /// In en, this message translates to:
  /// **'Size (inches)'**
  String get pipeSizeInInches;

  /// No description provided for @manualInput.
  ///
  /// In en, this message translates to:
  /// **'Manual Input'**
  String get manualInput;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @pipeSizeNotFoundApproximate.
  ///
  /// In en, this message translates to:
  /// **'Specification for size {size}\" not found. Using approximate values.'**
  String pipeSizeNotFoundApproximate(String size);

  /// No description provided for @pipeSizeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get pipeSizeSearch;

  /// No description provided for @pipeSizeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Enter size to search'**
  String get pipeSizeSearchHint;

  /// No description provided for @pipeSizeOd.
  ///
  /// In en, this message translates to:
  /// **'OD:'**
  String get pipeSizeOd;

  /// No description provided for @pipeSizeId.
  ///
  /// In en, this message translates to:
  /// **'ID:'**
  String get pipeSizeId;

  /// No description provided for @pipeSizeThickness.
  ///
  /// In en, this message translates to:
  /// **'Thickness:'**
  String get pipeSizeThickness;

  /// No description provided for @pipeSizeWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight:'**
  String get pipeSizeWeight;

  /// No description provided for @pipeSizeWeightUnit.
  ///
  /// In en, this message translates to:
  /// **'lb/ft'**
  String get pipeSizeWeightUnit;

  /// No description provided for @pipeSizeDisplayFormat.
  ///
  /// In en, this message translates to:
  /// **'Size: {size}\", OD: {od}\", ID: {id}\", Weight: {weight} {unit}'**
  String pipeSizeDisplayFormat(String size, String od, String id, String weight, String unit);

  /// No description provided for @calculationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculations'**
  String get calculationsTitle;

  /// No description provided for @selectCalculationCategory.
  ///
  /// In en, this message translates to:
  /// **'Select calculation category:'**
  String get selectCalculationCategory;

  /// No description provided for @calculationScreenInDevelopment.
  ///
  /// In en, this message translates to:
  /// **'Calculation screen in development'**
  String get calculationScreenInDevelopment;

  /// No description provided for @electricalCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get electricalCategoryName;

  /// No description provided for @electricalCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Electrical parameter calculations'**
  String get electricalCategoryDescription;

  /// No description provided for @electricalCalculationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Electrical Calculations'**
  String get electricalCalculationsTitle;

  /// No description provided for @hvacCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Heating and Air Conditioning'**
  String get hvacCategoryName;

  /// No description provided for @hvacCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Heating and air conditioning system calculations'**
  String get hvacCategoryDescription;

  /// No description provided for @hvacCalculationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Heating and Air Conditioning'**
  String get hvacCalculationsTitle;

  /// No description provided for @phoneMeasurementCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Phone Measurements'**
  String get phoneMeasurementCategoryName;

  /// No description provided for @phoneMeasurementCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Measurements using phone sensors'**
  String get phoneMeasurementCategoryDescription;

  /// No description provided for @phoneMeasurementTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone Measurements'**
  String get phoneMeasurementTitle;

  /// No description provided for @convertersCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Converters'**
  String get convertersCategoryName;

  /// No description provided for @convertersCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Unit conversion'**
  String get convertersCategoryDescription;

  /// No description provided for @convertersTitle.
  ///
  /// In en, this message translates to:
  /// **'Converters'**
  String get convertersTitle;

  /// No description provided for @unitConverterTitle.
  ///
  /// In en, this message translates to:
  /// **'Unit Converter'**
  String get unitConverterTitle;

  /// No description provided for @selectUnitCategory.
  ///
  /// In en, this message translates to:
  /// **'Select unit category'**
  String get selectUnitCategory;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category:'**
  String get categoryLabel;

  /// No description provided for @enterValue.
  ///
  /// In en, this message translates to:
  /// **'Enter value'**
  String get enterValue;

  /// No description provided for @fromLabel.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromLabel;

  /// No description provided for @toLabel.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toLabel;

  /// No description provided for @enterValueAndSelectUnits.
  ///
  /// In en, this message translates to:
  /// **'Enter value and select units'**
  String get enterValueAndSelectUnits;

  /// No description provided for @constructionCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get constructionCategoryName;

  /// No description provided for @constructionCategoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Construction calculations for private house'**
  String get constructionCategoryDescription;

  /// No description provided for @electricalCalculationsSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Electrical Calculations'**
  String get electricalCalculationsSubcategoryName;

  /// No description provided for @hvacExhaustFanByFixturesSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Exhaust Fan Size by Equipment'**
  String get hvacExhaustFanByFixturesSubcategoryName;

  /// No description provided for @hvacExhaustFanByRoomSizeSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Exhaust Fan Size by Room Size'**
  String get hvacExhaustFanByRoomSizeSubcategoryName;

  /// No description provided for @hvacWholeHouseFanSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Whole House Fan'**
  String get hvacWholeHouseFanSubcategoryName;

  /// No description provided for @hvacAirFlowSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Air Flow'**
  String get hvacAirFlowSubcategoryName;

  /// No description provided for @hvacAtticVentilationSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Attic Ventilation'**
  String get hvacAtticVentilationSubcategoryName;

  /// No description provided for @hvacHeatingEstimatorSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Heating Estimator'**
  String get hvacHeatingEstimatorSubcategoryName;

  /// No description provided for @phoneHeightEstimateSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Height Estimate'**
  String get phoneHeightEstimateSubcategoryName;

  /// No description provided for @phoneGradeSlopeSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Grade and Slope'**
  String get phoneGradeSlopeSubcategoryName;

  /// No description provided for @phoneTriangleLevelSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Triangle - Level'**
  String get phoneTriangleLevelSubcategoryName;

  /// No description provided for @phoneTriangleUnevenSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Triangle - Uneven'**
  String get phoneTriangleUnevenSubcategoryName;

  /// No description provided for @phoneHorizontalLevelSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Horizontal Level and Offset'**
  String get phoneHorizontalLevelSubcategoryName;

  /// No description provided for @phoneVerticalLevelSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Vertical Level and Offset'**
  String get phoneVerticalLevelSubcategoryName;

  /// No description provided for @converterAirPressureSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Air Pressure'**
  String get converterAirPressureSubcategoryName;

  /// No description provided for @converterDensitySubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get converterDensitySubcategoryName;

  /// No description provided for @converterElectricalCurrentSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Electrical Current'**
  String get converterElectricalCurrentSubcategoryName;

  /// No description provided for @converterElectricalPowerSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Electrical Power'**
  String get converterElectricalPowerSubcategoryName;

  /// No description provided for @converterElectricalVoltageSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Electrical Voltage'**
  String get converterElectricalVoltageSubcategoryName;

  /// No description provided for @converterFlowRateSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Flow Rate'**
  String get converterFlowRateSubcategoryName;

  /// No description provided for @converterFluidSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Fluid'**
  String get converterFluidSubcategoryName;

  /// No description provided for @converterLengthSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get converterLengthSubcategoryName;

  /// No description provided for @converterMechanicalPowerSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Mechanical Power'**
  String get converterMechanicalPowerSubcategoryName;

  /// No description provided for @converterMomentSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Moment'**
  String get converterMomentSubcategoryName;

  /// No description provided for @converterPressureSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Pressure'**
  String get converterPressureSubcategoryName;

  /// No description provided for @converterTemperatureSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get converterTemperatureSubcategoryName;

  /// No description provided for @converterTorqueSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Torque'**
  String get converterTorqueSubcategoryName;

  /// No description provided for @converterWeightSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get converterWeightSubcategoryName;

  /// No description provided for @converterWeightOfLiquidsSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Weight of Liquids'**
  String get converterWeightOfLiquidsSubcategoryName;

  /// No description provided for @constructionRectangleAreaSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Rectangle Area'**
  String get constructionRectangleAreaSubcategoryName;

  /// No description provided for @constructionTriangleAreaSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Triangle Area'**
  String get constructionTriangleAreaSubcategoryName;

  /// No description provided for @constructionTrapezoidAreaSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Trapezoid Area'**
  String get constructionTrapezoidAreaSubcategoryName;

  /// No description provided for @constructionVolumeBoxSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Box Volume'**
  String get constructionVolumeBoxSubcategoryName;

  /// No description provided for @constructionVolumeCylinderSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Cylinder Volume'**
  String get constructionVolumeCylinderSubcategoryName;

  /// No description provided for @constructionSlopePercentSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Slope Percent'**
  String get constructionSlopePercentSubcategoryName;

  /// No description provided for @constructionElevationSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Elevation Calculation'**
  String get constructionElevationSubcategoryName;

  /// No description provided for @constructionRafterLengthSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Rafter Length'**
  String get constructionRafterLengthSubcategoryName;

  /// No description provided for @constructionRoofAreaSingleSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Roof Area (Single Slope)'**
  String get constructionRoofAreaSingleSubcategoryName;

  /// No description provided for @constructionRoofAreaDoubleSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Roof Area (Double Slope)'**
  String get constructionRoofAreaDoubleSubcategoryName;

  /// No description provided for @constructionConcreteFoundationSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Concrete for Foundation'**
  String get constructionConcreteFoundationSubcategoryName;

  /// No description provided for @constructionBrickCountSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Brick/Block Count'**
  String get constructionBrickCountSubcategoryName;

  /// No description provided for @constructionCementBagsSubcategoryName.
  ///
  /// In en, this message translates to:
  /// **'Cement Bags Count'**
  String get constructionCementBagsSubcategoryName;

  /// No description provided for @radiusLabel.
  ///
  /// In en, this message translates to:
  /// **'Radius'**
  String get radiusLabel;

  /// No description provided for @lengthLabelSimple.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get lengthLabelSimple;

  /// No description provided for @widthLabelSimple.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get widthLabelSimple;

  /// No description provided for @angleLabel.
  ///
  /// In en, this message translates to:
  /// **'Slope angle (degrees)'**
  String get angleLabel;

  /// No description provided for @hvacExhaustFanByRoomSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Air Exchange Calculation by Room Size'**
  String get hvacExhaustFanByRoomSizeTitle;

  /// No description provided for @hvacExhaustFanByEquipmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Exhaust Fan Size by Equipment'**
  String get hvacExhaustFanByEquipmentTitle;

  /// No description provided for @hvacAtticVentilationTitle.
  ///
  /// In en, this message translates to:
  /// **'Attic Ventilation'**
  String get hvacAtticVentilationTitle;

  /// No description provided for @hvacWholeHouseFanTitle.
  ///
  /// In en, this message translates to:
  /// **'Whole House Fan Calculation'**
  String get hvacWholeHouseFanTitle;

  /// No description provided for @wholeHouseFanTitle.
  ///
  /// In en, this message translates to:
  /// **'Whole House Fan'**
  String get wholeHouseFanTitle;

  /// No description provided for @calculationFormula.
  ///
  /// In en, this message translates to:
  /// **'Calculation Formula'**
  String get calculationFormula;

  /// No description provided for @requiredFanSize.
  ///
  /// In en, this message translates to:
  /// **'Required whole house fan size: {value} {unit}'**
  String requiredFanSize(String value, String unit);

  /// No description provided for @airFlowTitle.
  ///
  /// In en, this message translates to:
  /// **'Air Flow'**
  String get airFlowTitle;

  /// No description provided for @airExchangeCalculation.
  ///
  /// In en, this message translates to:
  /// **'Air Exchange Calculation'**
  String get airExchangeCalculation;

  /// No description provided for @airExchangeFormula.
  ///
  /// In en, this message translates to:
  /// **'L = n × V (by air changes) or L = N × L_person (by people)'**
  String get airExchangeFormula;

  /// No description provided for @airExchangeFormulaTooltip.
  ///
  /// In en, this message translates to:
  /// **'L - air flow rate (m³/h)\nn - air change rate (1/h)\nV - room volume (m³)\nN - number of people\nL_person - air rate per person (m³/h)'**
  String get airExchangeFormulaTooltip;

  /// No description provided for @airExchangeDescription.
  ///
  /// In en, this message translates to:
  /// **'Air exchange calculation for normal microclimate: fresh air, removal of carbon dioxide, moisture, odors and harmful substances.'**
  String get airExchangeDescription;

  /// No description provided for @calculationMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation Method'**
  String get calculationMethod;

  /// No description provided for @roomType.
  ///
  /// In en, this message translates to:
  /// **'Room Type'**
  String get roomType;

  /// No description provided for @roomDimensions.
  ///
  /// In en, this message translates to:
  /// **'Room Dimensions'**
  String get roomDimensions;

  /// No description provided for @areaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area ({unit})'**
  String areaLabel(Object unit);

  /// No description provided for @velocityLabel.
  ///
  /// In en, this message translates to:
  /// **'Velocity ({unit})'**
  String velocityLabel(Object unit);

  /// No description provided for @atticAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Attic Area ({unit})'**
  String atticAreaLabel(Object unit);

  /// No description provided for @lengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Length ({unit})'**
  String lengthLabel(Object unit);

  /// No description provided for @widthLabel.
  ///
  /// In en, this message translates to:
  /// **'Width ({unit})'**
  String widthLabel(Object unit);

  /// No description provided for @heightLabel.
  ///
  /// In en, this message translates to:
  /// **'Height ({unit})'**
  String heightLabel(Object unit);

  /// No description provided for @peopleCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of People'**
  String get peopleCountLabel;

  /// No description provided for @roomDimensionsHelper.
  ///
  /// In en, this message translates to:
  /// **'Internal room dimensions'**
  String get roomDimensionsHelper;

  /// No description provided for @peopleCountHelper.
  ///
  /// In en, this message translates to:
  /// **'Number of people in the room'**
  String get peopleCountHelper;

  /// No description provided for @thermalLoadCalculation.
  ///
  /// In en, this message translates to:
  /// **'Ventilation Calculation by Thermal Load'**
  String get thermalLoadCalculation;

  /// No description provided for @thermalLoadFormula.
  ///
  /// In en, this message translates to:
  /// **'CFM = BTU/hour / (1.08 × ΔT)'**
  String get thermalLoadFormula;

  /// No description provided for @thermalLoadFormulaTooltip.
  ///
  /// In en, this message translates to:
  /// **'CFM - air flow rate (cubic feet/min)\nBTU/hour - equipment thermal power\n1.08 - air constant\nΔT - temperature difference (°F)'**
  String get thermalLoadFormulaTooltip;

  /// No description provided for @thermalLoadDescription.
  ///
  /// In en, this message translates to:
  /// **'This calculation determines the required fan capacity to remove heat generated by equipment (stove, oven, dryer, etc.)'**
  String get thermalLoadDescription;

  /// No description provided for @equipmentPowerLabel.
  ///
  /// In en, this message translates to:
  /// **'Equipment Thermal Power ({unit})'**
  String equipmentPowerLabel(Object unit);

  /// No description provided for @equipmentPowerHelper.
  ///
  /// In en, this message translates to:
  /// **'For example: stove 3000 W, oven 2000 W, dryer 5000 W'**
  String get equipmentPowerHelper;

  /// No description provided for @temperatureDifferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Temperature Difference ({unit})'**
  String temperatureDifferenceLabel(Object unit);

  /// No description provided for @temperatureDifferenceHelper.
  ///
  /// In en, this message translates to:
  /// **'For example: 20°C for kitchen, 15°C for bathroom'**
  String get temperatureDifferenceHelper;

  /// No description provided for @wholeHouseFanFormula.
  ///
  /// In en, this message translates to:
  /// **'CFM = House Area × 0.35'**
  String get wholeHouseFanFormula;

  /// No description provided for @wholeHouseFanFormulaTooltip.
  ///
  /// In en, this message translates to:
  /// **'CFM - air flow rate (cubic feet/min)\nHouse Area - total house area (sq ft)\n0.35 - coefficient for residential houses'**
  String get wholeHouseFanFormulaTooltip;

  /// No description provided for @houseAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'House Area ({unit})'**
  String houseAreaLabel(Object unit);

  /// No description provided for @houseAreaHelper.
  ///
  /// In en, this message translates to:
  /// **'Total house area'**
  String get houseAreaHelper;

  /// No description provided for @thermalLoadCalculationTitle.
  ///
  /// In en, this message translates to:
  /// **'Ventilation Calculation by Thermal Load'**
  String get thermalLoadCalculationTitle;

  /// No description provided for @calculateButton.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get calculateButton;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculation Result'**
  String get resultTitle;

  /// No description provided for @airFlowDescriptionMetric.
  ///
  /// In en, this message translates to:
  /// **'cubic meters per minute'**
  String get airFlowDescriptionMetric;

  /// No description provided for @airFlowDescriptionImperial.
  ///
  /// In en, this message translates to:
  /// **'cubic feet per minute'**
  String get airFlowDescriptionImperial;

  /// No description provided for @powerDescriptionMetric.
  ///
  /// In en, this message translates to:
  /// **'watts'**
  String get powerDescriptionMetric;

  /// No description provided for @powerDescriptionImperial.
  ///
  /// In en, this message translates to:
  /// **'British thermal units per hour'**
  String get powerDescriptionImperial;

  /// No description provided for @whereLabel.
  ///
  /// In en, this message translates to:
  /// **'where:'**
  String get whereLabel;

  /// No description provided for @airFlowLabel.
  ///
  /// In en, this message translates to:
  /// **'{unit} - {description}'**
  String airFlowLabel(Object description, Object unit);

  /// No description provided for @powerLabelHvac.
  ///
  /// In en, this message translates to:
  /// **'{unit} - {description}'**
  String powerLabelHvac(Object description, Object unit);

  /// No description provided for @tempLabel.
  ///
  /// In en, this message translates to:
  /// **'{unit} - {description}'**
  String tempLabel(Object description, Object unit);

  /// No description provided for @fanCapacityResult.
  ///
  /// In en, this message translates to:
  /// **'Fan Capacity'**
  String get fanCapacityResult;

  /// No description provided for @fanCapacityDescription.
  ///
  /// In en, this message translates to:
  /// **'Required fan capacity to remove heat from equipment'**
  String get fanCapacityDescription;

  /// No description provided for @voltageLabel.
  ///
  /// In en, this message translates to:
  /// **'Voltage ({unit})'**
  String voltageLabel(Object unit);

  /// No description provided for @powerLabel.
  ///
  /// In en, this message translates to:
  /// **'Power ({unit})'**
  String powerLabel(Object unit);

  /// No description provided for @currentLabel.
  ///
  /// In en, this message translates to:
  /// **'Current ({unit})'**
  String currentLabel(Object unit);

  /// No description provided for @selectCalculationType.
  ///
  /// In en, this message translates to:
  /// **'Select calculation type'**
  String get selectCalculationType;

  /// No description provided for @ampsFromVoltsPower.
  ///
  /// In en, this message translates to:
  /// **'Amps from volts and power'**
  String get ampsFromVoltsPower;

  /// No description provided for @voltsFromAmpsPower.
  ///
  /// In en, this message translates to:
  /// **'Volts from amps and power'**
  String get voltsFromAmpsPower;

  /// No description provided for @powerFromAmpsVolts.
  ///
  /// In en, this message translates to:
  /// **'Power from amps and volts'**
  String get powerFromAmpsVolts;

  /// No description provided for @ampsCalculationDescription.
  ///
  /// In en, this message translates to:
  /// **'Current calculation by formula: I = P / U'**
  String get ampsCalculationDescription;

  /// No description provided for @voltsCalculationDescription.
  ///
  /// In en, this message translates to:
  /// **'Voltage calculation by formula: U = P / I'**
  String get voltsCalculationDescription;

  /// No description provided for @powerCalculationDescription.
  ///
  /// In en, this message translates to:
  /// **'Power calculation by formula: P = U × I'**
  String get powerCalculationDescription;

  /// No description provided for @ampsFormula.
  ///
  /// In en, this message translates to:
  /// **'I = P / U'**
  String get ampsFormula;

  /// No description provided for @voltsFormula.
  ///
  /// In en, this message translates to:
  /// **'U = P / I'**
  String get voltsFormula;

  /// No description provided for @powerFormula.
  ///
  /// In en, this message translates to:
  /// **'P = U × I'**
  String get powerFormula;

  /// No description provided for @ampsResult.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get ampsResult;

  /// No description provided for @voltsResult.
  ///
  /// In en, this message translates to:
  /// **'Voltage'**
  String get voltsResult;

  /// No description provided for @powerResult.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get powerResult;

  /// No description provided for @measurementSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurement Units'**
  String get measurementSettingsTitle;

  /// No description provided for @measurementSystemTitle.
  ///
  /// In en, this message translates to:
  /// **'Measurement System'**
  String get measurementSystemTitle;

  /// No description provided for @measurementSystemDescription.
  ///
  /// In en, this message translates to:
  /// **'Select the measurement system for calculations. This will affect the display of results in various calculators.'**
  String get measurementSystemDescription;

  /// No description provided for @lengthUnitLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Length:'**
  String get lengthUnitLabelShort;

  /// No description provided for @areaUnitLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Area:'**
  String get areaUnitLabelShort;

  /// No description provided for @weightUnitLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Weight:'**
  String get weightUnitLabelShort;

  /// No description provided for @temperatureUnitLabelShort.
  ///
  /// In en, this message translates to:
  /// **'Temperature:'**
  String get temperatureUnitLabelShort;

  /// No description provided for @metricSystemName.
  ///
  /// In en, this message translates to:
  /// **'Metric'**
  String get metricSystemName;

  /// No description provided for @metricSystemDescription.
  ///
  /// In en, this message translates to:
  /// **'Meters, kilograms, liters'**
  String get metricSystemDescription;

  /// No description provided for @imperialSystemName.
  ///
  /// In en, this message translates to:
  /// **'Imperial'**
  String get imperialSystemName;

  /// No description provided for @imperialSystemDescription.
  ///
  /// In en, this message translates to:
  /// **'Feet, pounds, gallons'**
  String get imperialSystemDescription;

  /// No description provided for @englishSystemName.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get englishSystemName;

  /// No description provided for @englishSystemDescription.
  ///
  /// In en, this message translates to:
  /// **'Yards, stones, pints'**
  String get englishSystemDescription;

  /// No description provided for @notebookTitle.
  ///
  /// In en, this message translates to:
  /// **'Notebook'**
  String get notebookTitle;

  /// No description provided for @createNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Create note'**
  String get createNoteTooltip;

  /// No description provided for @searchNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Search notes...'**
  String get searchNotesHint;

  /// No description provided for @noNotes.
  ///
  /// In en, this message translates to:
  /// **'No notes'**
  String get noNotes;

  /// No description provided for @createFirstNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Press + to create your first note'**
  String get createFirstNoteHint;

  /// No description provided for @emptyNote.
  ///
  /// In en, this message translates to:
  /// **'Empty note'**
  String get emptyNote;

  /// No description provided for @newNote.
  ///
  /// In en, this message translates to:
  /// **'New note'**
  String get newNote;

  /// No description provided for @editNote.
  ///
  /// In en, this message translates to:
  /// **'Edit note'**
  String get editNote;

  /// No description provided for @draft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get draft;

  /// No description provided for @exportAsMarkdown.
  ///
  /// In en, this message translates to:
  /// **'Export as Markdown'**
  String get exportAsMarkdown;

  /// No description provided for @exportAsPdf.
  ///
  /// In en, this message translates to:
  /// **'Export as PDF'**
  String get exportAsPdf;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @noteTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Note title...'**
  String get noteTitleHint;

  /// No description provided for @noteContentHint.
  ///
  /// In en, this message translates to:
  /// **'Start writing your note...\n\nMarkdown supported:\n**bold text**\n*italic*\n# heading\n- list\n[link](url)\n`code`'**
  String get noteContentHint;

  /// No description provided for @editModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit mode'**
  String get editModeTooltip;

  /// No description provided for @previewModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewModeTooltip;

  /// No description provided for @saveNoteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get saveNoteTooltip;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String daysAgo(int count);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hours ago'**
  String hoursAgo(int count);

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} minutes ago'**
  String minutesAgo(int count);

  /// No description provided for @errorOpeningNoteEditor.
  ///
  /// In en, this message translates to:
  /// **'Error opening note editor: {error}'**
  String errorOpeningNoteEditor(String error);

  /// No description provided for @deleteNoteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Note?'**
  String get deleteNoteTitle;

  /// No description provided for @deleteNoteMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete note \"{title}\"?'**
  String deleteNoteMessage(Object title);

  /// No description provided for @deleteNoteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteNoteConfirm;

  /// No description provided for @noNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'No Notes'**
  String get noNotesTitle;

  /// No description provided for @noNotesMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first note by pressing the + button'**
  String get noNotesMessage;

  /// No description provided for @selectCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get selectCategoryHint;

  /// No description provided for @enterValueLabel.
  ///
  /// In en, this message translates to:
  /// **'Enter value'**
  String get enterValueLabel;

  /// No description provided for @selectUnitHint.
  ///
  /// In en, this message translates to:
  /// **'Select unit'**
  String get selectUnitHint;

  /// No description provided for @convertButton.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertButton;

  /// No description provided for @resultLabel.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultLabel;

  /// No description provided for @phoneInputInvalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number format'**
  String get phoneInputInvalidPhoneNumber;

  /// No description provided for @phoneInputCountryPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select country'**
  String get phoneInputCountryPickerTitle;

  /// No description provided for @invalidLinkError.
  ///
  /// In en, this message translates to:
  /// **'Invalid link format'**
  String get invalidLinkError;

  /// No description provided for @invalidFieldMaxLengthError.
  ///
  /// In en, this message translates to:
  /// **'No more than {count} characters'**
  String invalidFieldMaxLengthError(Object count);

  /// No description provided for @shortMin.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get shortMin;

  /// No description provided for @shortHour.
  ///
  /// In en, this message translates to:
  /// **'h'**
  String get shortHour;

  /// No description provided for @shortDay.
  ///
  /// In en, this message translates to:
  /// **'d'**
  String get shortDay;

  /// No description provided for @shortMonth.
  ///
  /// In en, this message translates to:
  /// **'mo'**
  String get shortMonth;

  /// No description provided for @through.
  ///
  /// In en, this message translates to:
  /// **'through'**
  String get through;

  /// No description provided for @calculatorError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get calculatorError;

  /// No description provided for @calculationError.
  ///
  /// In en, this message translates to:
  /// **'Calculation error: {error}'**
  String calculationError(Object error);

  /// No description provided for @divisionByZeroError.
  ///
  /// In en, this message translates to:
  /// **'Division by zero'**
  String get divisionByZeroError;

  /// No description provided for @squareRootOfNegativeError.
  ///
  /// In en, this message translates to:
  /// **'Square root of negative number'**
  String get squareRootOfNegativeError;

  /// No description provided for @noDescriptionAvailable.
  ///
  /// In en, this message translates to:
  /// **'No description available'**
  String get noDescriptionAvailable;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @errorLoadingMeasurementSystem.
  ///
  /// In en, this message translates to:
  /// **'Error loading measurement system'**
  String get errorLoadingMeasurementSystem;

  /// No description provided for @errorSettingUnit.
  ///
  /// In en, this message translates to:
  /// **'Error setting unit'**
  String get errorSettingUnit;

  /// No description provided for @errorUnitConversion.
  ///
  /// In en, this message translates to:
  /// **'Error converting units'**
  String get errorUnitConversion;

  /// No description provided for @errorConvertingToBaseUnit.
  ///
  /// In en, this message translates to:
  /// **'Error converting to base unit'**
  String get errorConvertingToBaseUnit;

  /// No description provided for @errorParsingValue.
  ///
  /// In en, this message translates to:
  /// **'Error parsing value'**
  String get errorParsingValue;

  /// No description provided for @errorCalculation.
  ///
  /// In en, this message translates to:
  /// **'Calculation error'**
  String get errorCalculation;

  /// No description provided for @errorCircleCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating Circle'**
  String get errorCircleCalculation;

  /// No description provided for @errorPressureCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating Pressure'**
  String get errorPressureCalculation;

  /// No description provided for @errorForceCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating Force'**
  String get errorForceCalculation;

  /// No description provided for @errorAreaCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating Area'**
  String get errorAreaCalculation;

  /// No description provided for @errorFlowCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating Flow'**
  String get errorFlowCalculation;

  /// No description provided for @errorVelocityCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating Velocity'**
  String get errorVelocityCalculation;

  /// No description provided for @errorAngleCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating angle'**
  String get errorAngleCalculation;

  /// No description provided for @errorToArcCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating T.O./Arc'**
  String get errorToArcCalculation;

  /// No description provided for @errorSelectingMaterial.
  ///
  /// In en, this message translates to:
  /// **'Error selecting material'**
  String get errorSelectingMaterial;

  /// No description provided for @errorSelectingPipeSize.
  ///
  /// In en, this message translates to:
  /// **'Error selecting pipe size'**
  String get errorSelectingPipeSize;

  /// No description provided for @errorSelectingElbowType.
  ///
  /// In en, this message translates to:
  /// **'Error selecting elbow type'**
  String get errorSelectingElbowType;

  /// No description provided for @errorPercentCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating percent'**
  String get errorPercentCalculation;

  /// No description provided for @errorOffsetCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error processing Offset'**
  String get errorOffsetCalculation;

  /// No description provided for @errorRunCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error processing Run'**
  String get errorRunCalculation;

  /// No description provided for @errorTravelCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error processing Travel'**
  String get errorTravelCalculation;

  /// No description provided for @errorCutbackCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating Cutback'**
  String get errorCutbackCalculation;

  /// No description provided for @errorWelderGapSave.
  ///
  /// In en, this message translates to:
  /// **'Error saving Welder\'s Gap'**
  String get errorWelderGapSave;

  /// No description provided for @errorRollSave.
  ///
  /// In en, this message translates to:
  /// **'Error saving Roll'**
  String get errorRollSave;

  /// No description provided for @errorDmsDegConversion.
  ///
  /// In en, this message translates to:
  /// **'Error converting DMS ↔ DEG'**
  String get errorDmsDegConversion;

  /// No description provided for @errorLoadingPipeDatabase.
  ///
  /// In en, this message translates to:
  /// **'Error loading pipe database'**
  String get errorLoadingPipeDatabase;

  /// No description provided for @errorLoadingFittingRadiiDatabase.
  ///
  /// In en, this message translates to:
  /// **'Error loading fitting radii database'**
  String get errorLoadingFittingRadiiDatabase;

  /// No description provided for @errorGettingHistory.
  ///
  /// In en, this message translates to:
  /// **'Error getting history'**
  String get errorGettingHistory;

  /// No description provided for @errorClearingHistory.
  ///
  /// In en, this message translates to:
  /// **'Error clearing history'**
  String get errorClearingHistory;

  /// No description provided for @errorDeletingItem.
  ///
  /// In en, this message translates to:
  /// **'Error deleting item'**
  String get errorDeletingItem;

  /// No description provided for @errorSavingToMemory.
  ///
  /// In en, this message translates to:
  /// **'Error saving to memory'**
  String get errorSavingToMemory;

  /// No description provided for @errorMemoryOperation.
  ///
  /// In en, this message translates to:
  /// **'Error with memory operation'**
  String get errorMemoryOperation;

  /// No description provided for @errorSavingUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Error saving unit cost'**
  String get errorSavingUnitCost;

  /// No description provided for @errorCostCalculation.
  ///
  /// In en, this message translates to:
  /// **'Error calculating cost'**
  String get errorCostCalculation;

  /// No description provided for @materialLabel.
  ///
  /// In en, this message translates to:
  /// **'Material: {material}'**
  String materialLabel(Object material);

  /// No description provided for @materialSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Material: {material}, Size: {size}\"'**
  String materialSizeLabel(Object material, Object size);

  /// No description provided for @materialAvailableLabel.
  ///
  /// In en, this message translates to:
  /// **'Material: {material} (available: {available})'**
  String materialAvailableLabel(Object available, Object material);

  /// No description provided for @constructionCalculationError.
  ///
  /// In en, this message translates to:
  /// **'Calculation error: {error}'**
  String constructionCalculationError(Object error);

  /// No description provided for @lengthWidthHeightMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Length, width and height must be greater than zero'**
  String get lengthWidthHeightMustBePositive;

  /// No description provided for @lengthWidthMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Length and width must be greater than zero'**
  String get lengthWidthMustBePositive;

  /// No description provided for @widthMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Width must be greater than zero'**
  String get widthMustBePositive;

  /// No description provided for @heightMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Height must be greater than zero'**
  String get heightMustBePositive;

  /// No description provided for @baseHeightMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Base and height must be greater than zero'**
  String get baseHeightMustBePositive;

  /// No description provided for @lengthWidthMustBeNonNegative.
  ///
  /// In en, this message translates to:
  /// **'Length and width must be non-negative'**
  String get lengthWidthMustBeNonNegative;

  /// No description provided for @baseHeightMustBeNonNegative.
  ///
  /// In en, this message translates to:
  /// **'Base and height must be non-negative'**
  String get baseHeightMustBeNonNegative;

  /// No description provided for @lengthWidthHeightMustBeNonNegative.
  ///
  /// In en, this message translates to:
  /// **'Length, width and height must be non-negative'**
  String get lengthWidthHeightMustBeNonNegative;

  /// No description provided for @areasMustBePositiveWasteFactorGreaterEqualOne.
  ///
  /// In en, this message translates to:
  /// **'Areas must be greater than zero, waste factor >= 1'**
  String get areasMustBePositiveWasteFactorGreaterEqualOne;

  /// No description provided for @openingAreaCannotExceedWallArea.
  ///
  /// In en, this message translates to:
  /// **'Opening area cannot exceed wall area'**
  String get openingAreaCannotExceedWallArea;

  /// No description provided for @angleMustBeInRange.
  ///
  /// In en, this message translates to:
  /// **'Angle must be in range (0, 90) degrees'**
  String get angleMustBeInRange;

  /// No description provided for @runCannotBeZero.
  ///
  /// In en, this message translates to:
  /// **'Horizontal distance cannot be zero'**
  String get runCannotBeZero;

  /// No description provided for @slopeDistanceMustBeNonNegative.
  ///
  /// In en, this message translates to:
  /// **'Slope and distance must be non-negative'**
  String get slopeDistanceMustBeNonNegative;

  /// No description provided for @allValuesMustBeNonNegative.
  ///
  /// In en, this message translates to:
  /// **'All values must be non-negative'**
  String get allValuesMustBeNonNegative;

  /// No description provided for @brickSizeWithMortarCannotBeZero.
  ///
  /// In en, this message translates to:
  /// **'Brick size with mortar cannot be zero'**
  String get brickSizeWithMortarCannotBeZero;

  /// No description provided for @volumeCementBagWeightMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'All values must be non-negative, bag weight must be greater than zero'**
  String get volumeCementBagWeightMustBePositive;

  /// No description provided for @formulaLabel.
  ///
  /// In en, this message translates to:
  /// **'Formula'**
  String get formulaLabel;

  /// No description provided for @constructionLengthUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Length unit'**
  String get constructionLengthUnitLabel;

  /// No description provided for @constructionAreaUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Area unit'**
  String get constructionAreaUnitLabel;

  /// No description provided for @constructionVolumeUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Volume unit'**
  String get constructionVolumeUnitLabel;

  /// No description provided for @brickCountResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Brick/Block Count'**
  String get brickCountResultLabel;

  /// No description provided for @cementBagsResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of Bags'**
  String get cementBagsResultLabel;

  /// No description provided for @piecesUnit.
  ///
  /// In en, this message translates to:
  /// **'pcs'**
  String get piecesUnit;

  /// No description provided for @bagsUnit.
  ///
  /// In en, this message translates to:
  /// **'bags'**
  String get bagsUnit;

  /// No description provided for @brickCountFormula.
  ///
  /// In en, this message translates to:
  /// **'Count = (wall_area - opening_area) / block_area × waste_factor'**
  String get brickCountFormula;

  /// No description provided for @cementBagsFormula.
  ///
  /// In en, this message translates to:
  /// **'Bags = (concrete_volume × cement_kg_per_m³) / bag_weight'**
  String get cementBagsFormula;

  /// No description provided for @rectangleAreaFormula.
  ///
  /// In en, this message translates to:
  /// **'A = length × width'**
  String get rectangleAreaFormula;

  /// No description provided for @triangleAreaFormula.
  ///
  /// In en, this message translates to:
  /// **'A = (base × height) / 2'**
  String get triangleAreaFormula;

  /// No description provided for @trapezoidAreaFormula.
  ///
  /// In en, this message translates to:
  /// **'A = ((base1 + base2) × height) / 2'**
  String get trapezoidAreaFormula;

  /// No description provided for @boxVolumeFormula.
  ///
  /// In en, this message translates to:
  /// **'V = length × width × height'**
  String get boxVolumeFormula;

  /// No description provided for @cylinderVolumeFormula.
  ///
  /// In en, this message translates to:
  /// **'V = π × radius² × height'**
  String get cylinderVolumeFormula;

  /// No description provided for @baseLabel.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get baseLabel;

  /// No description provided for @heightLabelSimple.
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get heightLabelSimple;

  /// No description provided for @rafterLengthResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Rafter length'**
  String get rafterLengthResultLabel;

  /// No description provided for @slopePercentResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Slope'**
  String get slopePercentResultLabel;

  /// No description provided for @slopeDegreesResultLabel.
  ///
  /// In en, this message translates to:
  /// **'Slope angle'**
  String get slopeDegreesResultLabel;

  /// No description provided for @riseLabel.
  ///
  /// In en, this message translates to:
  /// **'Rise'**
  String get riseLabel;

  /// No description provided for @runLabel.
  ///
  /// In en, this message translates to:
  /// **'Horizontal distance'**
  String get runLabel;

  /// No description provided for @slopeLabel.
  ///
  /// In en, this message translates to:
  /// **'Slope (%)'**
  String get slopeLabel;

  /// No description provided for @distanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distanceLabel;

  /// No description provided for @elevationLabel.
  ///
  /// In en, this message translates to:
  /// **'Elevation'**
  String get elevationLabel;

  /// No description provided for @calculationModeFromDimensions.
  ///
  /// In en, this message translates to:
  /// **'By width and height'**
  String get calculationModeFromDimensions;

  /// No description provided for @calculationModeFromAngle.
  ///
  /// In en, this message translates to:
  /// **'By width and angle'**
  String get calculationModeFromAngle;

  /// No description provided for @elevationFromSlopeMode.
  ///
  /// In en, this message translates to:
  /// **'Calculate elevation'**
  String get elevationFromSlopeMode;

  /// No description provided for @distanceFromElevationMode.
  ///
  /// In en, this message translates to:
  /// **'Calculate distance'**
  String get distanceFromElevationMode;

  /// No description provided for @toggleModeTooltip.
  ///
  /// In en, this message translates to:
  /// **'Toggle mode'**
  String get toggleModeTooltip;

  /// No description provided for @roofAreaSingleFormula.
  ///
  /// In en, this message translates to:
  /// **'A = length × width / cos(angle)'**
  String get roofAreaSingleFormula;

  /// No description provided for @roofAreaDoubleFormula.
  ///
  /// In en, this message translates to:
  /// **'A = 2 × (length × width / cos(angle))'**
  String get roofAreaDoubleFormula;

  /// No description provided for @rafterLengthFromDimensionsFormula.
  ///
  /// In en, this message translates to:
  /// **'L = √(width² + height²)'**
  String get rafterLengthFromDimensionsFormula;

  /// No description provided for @rafterLengthFromAngleFormula.
  ///
  /// In en, this message translates to:
  /// **'L = width / cos(angle)'**
  String get rafterLengthFromAngleFormula;

  /// No description provided for @elevationFromSlopeFormula.
  ///
  /// In en, this message translates to:
  /// **'Elevation = (slope / 100) × distance'**
  String get elevationFromSlopeFormula;

  /// No description provided for @distanceFromElevationFormula.
  ///
  /// In en, this message translates to:
  /// **'Distance = elevation / (slope / 100)'**
  String get distanceFromElevationFormula;

  /// No description provided for @slopePercentFormula.
  ///
  /// In en, this message translates to:
  /// **'Slope (%) = (rise / horizontal distance) × 100'**
  String get slopePercentFormula;

  /// No description provided for @unitNameMm.
  ///
  /// In en, this message translates to:
  /// **'Millimeter'**
  String get unitNameMm;

  /// No description provided for @unitNameCm.
  ///
  /// In en, this message translates to:
  /// **'Centimeter'**
  String get unitNameCm;

  /// No description provided for @unitNameM.
  ///
  /// In en, this message translates to:
  /// **'Meter'**
  String get unitNameM;

  /// No description provided for @unitNameKm.
  ///
  /// In en, this message translates to:
  /// **'Kilometer'**
  String get unitNameKm;

  /// No description provided for @unitNameIn.
  ///
  /// In en, this message translates to:
  /// **'Inch'**
  String get unitNameIn;

  /// No description provided for @unitNameFt.
  ///
  /// In en, this message translates to:
  /// **'Foot'**
  String get unitNameFt;

  /// No description provided for @unitNameYd.
  ///
  /// In en, this message translates to:
  /// **'Yard'**
  String get unitNameYd;

  /// No description provided for @unitNameMi.
  ///
  /// In en, this message translates to:
  /// **'Mile'**
  String get unitNameMi;

  /// No description provided for @unitNameMm2.
  ///
  /// In en, this message translates to:
  /// **'Square millimeter'**
  String get unitNameMm2;

  /// No description provided for @unitNameCm2.
  ///
  /// In en, this message translates to:
  /// **'Square centimeter'**
  String get unitNameCm2;

  /// No description provided for @unitNameM2.
  ///
  /// In en, this message translates to:
  /// **'Square meter'**
  String get unitNameM2;

  /// No description provided for @unitNameKm2.
  ///
  /// In en, this message translates to:
  /// **'Square kilometer'**
  String get unitNameKm2;

  /// No description provided for @unitNameIn2.
  ///
  /// In en, this message translates to:
  /// **'Square inch'**
  String get unitNameIn2;

  /// No description provided for @unitNameFt2.
  ///
  /// In en, this message translates to:
  /// **'Square foot'**
  String get unitNameFt2;

  /// No description provided for @unitNameYd2.
  ///
  /// In en, this message translates to:
  /// **'Square yard'**
  String get unitNameYd2;

  /// No description provided for @unitNameMm3.
  ///
  /// In en, this message translates to:
  /// **'Cubic millimeter'**
  String get unitNameMm3;

  /// No description provided for @unitNameCm3.
  ///
  /// In en, this message translates to:
  /// **'Cubic centimeter'**
  String get unitNameCm3;

  /// No description provided for @unitNameM3.
  ///
  /// In en, this message translates to:
  /// **'Cubic meter'**
  String get unitNameM3;

  /// No description provided for @unitNameL.
  ///
  /// In en, this message translates to:
  /// **'Liter'**
  String get unitNameL;

  /// No description provided for @unitNameIn3.
  ///
  /// In en, this message translates to:
  /// **'Cubic inch'**
  String get unitNameIn3;

  /// No description provided for @unitNameFt3.
  ///
  /// In en, this message translates to:
  /// **'Cubic foot'**
  String get unitNameFt3;

  /// No description provided for @unitNameYd3.
  ///
  /// In en, this message translates to:
  /// **'Cubic yard'**
  String get unitNameYd3;

  /// No description provided for @unitNameGalUs.
  ///
  /// In en, this message translates to:
  /// **'Gallon (US)'**
  String get unitNameGalUs;

  /// No description provided for @unitNameGalUk.
  ///
  /// In en, this message translates to:
  /// **'Gallon (UK)'**
  String get unitNameGalUk;

  /// No description provided for @unitNameCuFt.
  ///
  /// In en, this message translates to:
  /// **'Cubic foot'**
  String get unitNameCuFt;

  /// No description provided for @unitNamePint.
  ///
  /// In en, this message translates to:
  /// **'Pint'**
  String get unitNamePint;

  /// No description provided for @unitNameQuart.
  ///
  /// In en, this message translates to:
  /// **'Quart'**
  String get unitNameQuart;

  /// No description provided for @unitNameKg.
  ///
  /// In en, this message translates to:
  /// **'Kilogram'**
  String get unitNameKg;

  /// No description provided for @unitNameG.
  ///
  /// In en, this message translates to:
  /// **'Gram'**
  String get unitNameG;

  /// No description provided for @unitNameT.
  ///
  /// In en, this message translates to:
  /// **'Tonne'**
  String get unitNameT;

  /// No description provided for @unitNameLb.
  ///
  /// In en, this message translates to:
  /// **'Pound'**
  String get unitNameLb;

  /// No description provided for @unitNameOz.
  ///
  /// In en, this message translates to:
  /// **'Ounce'**
  String get unitNameOz;

  /// No description provided for @unitNameSt.
  ///
  /// In en, this message translates to:
  /// **'Stone'**
  String get unitNameSt;

  /// No description provided for @unitNameCelsius.
  ///
  /// In en, this message translates to:
  /// **'Celsius'**
  String get unitNameCelsius;

  /// No description provided for @unitNameFahrenheit.
  ///
  /// In en, this message translates to:
  /// **'Fahrenheit'**
  String get unitNameFahrenheit;

  /// No description provided for @unitNameKelvin.
  ///
  /// In en, this message translates to:
  /// **'Kelvin'**
  String get unitNameKelvin;

  /// No description provided for @unitNamePa.
  ///
  /// In en, this message translates to:
  /// **'Pascal'**
  String get unitNamePa;

  /// No description provided for @unitNameKpa.
  ///
  /// In en, this message translates to:
  /// **'Kilopascal'**
  String get unitNameKpa;

  /// No description provided for @unitNameBar.
  ///
  /// In en, this message translates to:
  /// **'Bar'**
  String get unitNameBar;

  /// No description provided for @unitNameAtm.
  ///
  /// In en, this message translates to:
  /// **'Atmosphere'**
  String get unitNameAtm;

  /// No description provided for @unitNamePsi.
  ///
  /// In en, this message translates to:
  /// **'PSI'**
  String get unitNamePsi;

  /// No description provided for @unitNameMmhg.
  ///
  /// In en, this message translates to:
  /// **'Millimeter of mercury'**
  String get unitNameMmhg;

  /// No description provided for @unitNameInhg.
  ///
  /// In en, this message translates to:
  /// **'Inch of mercury'**
  String get unitNameInhg;

  /// No description provided for @unitNameNm.
  ///
  /// In en, this message translates to:
  /// **'Newton-meter'**
  String get unitNameNm;

  /// No description provided for @unitNameKgfm.
  ///
  /// In en, this message translates to:
  /// **'Kilogram-force meter'**
  String get unitNameKgfm;

  /// No description provided for @unitNameFtlb.
  ///
  /// In en, this message translates to:
  /// **'Foot-pound'**
  String get unitNameFtlb;

  /// No description provided for @unitNameInlb.
  ///
  /// In en, this message translates to:
  /// **'Inch-pound'**
  String get unitNameInlb;

  /// No description provided for @unitNameA.
  ///
  /// In en, this message translates to:
  /// **'Ampere'**
  String get unitNameA;

  /// No description provided for @unitNameMa.
  ///
  /// In en, this message translates to:
  /// **'Milliampere'**
  String get unitNameMa;

  /// No description provided for @unitNameKa.
  ///
  /// In en, this message translates to:
  /// **'Kiloampere'**
  String get unitNameKa;

  /// No description provided for @unitNameV.
  ///
  /// In en, this message translates to:
  /// **'Volt'**
  String get unitNameV;

  /// No description provided for @unitNameMv.
  ///
  /// In en, this message translates to:
  /// **'Millivolt'**
  String get unitNameMv;

  /// No description provided for @unitNameKv.
  ///
  /// In en, this message translates to:
  /// **'Kilovolt'**
  String get unitNameKv;

  /// No description provided for @unitNameW.
  ///
  /// In en, this message translates to:
  /// **'Watt'**
  String get unitNameW;

  /// No description provided for @unitNameKw.
  ///
  /// In en, this message translates to:
  /// **'Kilowatt'**
  String get unitNameKw;

  /// No description provided for @unitNameMw.
  ///
  /// In en, this message translates to:
  /// **'Megawatt'**
  String get unitNameMw;

  /// No description provided for @unitNameHp.
  ///
  /// In en, this message translates to:
  /// **'Horsepower'**
  String get unitNameHp;

  /// No description provided for @unitNameHpMetric.
  ///
  /// In en, this message translates to:
  /// **'Horsepower (metric)'**
  String get unitNameHpMetric;

  /// No description provided for @unitNameBtuh.
  ///
  /// In en, this message translates to:
  /// **'BTU per hour'**
  String get unitNameBtuh;

  /// No description provided for @unitNameFtLbS.
  ///
  /// In en, this message translates to:
  /// **'Foot-pound per second'**
  String get unitNameFtLbS;

  /// No description provided for @unitNameKgM3.
  ///
  /// In en, this message translates to:
  /// **'Kilogram per cubic meter'**
  String get unitNameKgM3;

  /// No description provided for @unitNameGCm3.
  ///
  /// In en, this message translates to:
  /// **'Gram per cubic centimeter'**
  String get unitNameGCm3;

  /// No description provided for @unitNameLbFt3.
  ///
  /// In en, this message translates to:
  /// **'Pound per cubic foot'**
  String get unitNameLbFt3;

  /// No description provided for @unitNameGMl.
  ///
  /// In en, this message translates to:
  /// **'Gram per milliliter'**
  String get unitNameGMl;

  /// No description provided for @unitNameLps.
  ///
  /// In en, this message translates to:
  /// **'Liters per second'**
  String get unitNameLps;

  /// No description provided for @unitNameM3h.
  ///
  /// In en, this message translates to:
  /// **'Cubic meters per hour'**
  String get unitNameM3h;

  /// No description provided for @unitNameGpm.
  ///
  /// In en, this message translates to:
  /// **'Gallons per minute'**
  String get unitNameGpm;

  /// No description provided for @unitNameCfm.
  ///
  /// In en, this message translates to:
  /// **'Cubic feet per minute'**
  String get unitNameCfm;

  /// No description provided for @unitNameCfs.
  ///
  /// In en, this message translates to:
  /// **'Cubic feet per second'**
  String get unitNameCfs;

  /// No description provided for @unitNameKgL.
  ///
  /// In en, this message translates to:
  /// **'Kilogram per liter'**
  String get unitNameKgL;

  /// No description provided for @unitNameLbGal.
  ///
  /// In en, this message translates to:
  /// **'Pound per gallon'**
  String get unitNameLbGal;

  /// No description provided for @unitNameOzGal.
  ///
  /// In en, this message translates to:
  /// **'Ounce per gallon'**
  String get unitNameOzGal;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Application settings: language, measurement units and other parameters'**
  String get settingsDescription;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageRussian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get languageRussian;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageRussianDescription.
  ///
  /// In en, this message translates to:
  /// **'Russian interface language'**
  String get languageRussianDescription;

  /// No description provided for @languageEnglishDescription.
  ///
  /// In en, this message translates to:
  /// **'English interface language'**
  String get languageEnglishDescription;

  /// No description provided for @languageChanged.
  ///
  /// In en, this message translates to:
  /// **'Language changed to {language}'**
  String languageChanged(Object language);

  /// No description provided for @errorLoadingSettings.
  ///
  /// In en, this message translates to:
  /// **'Error loading settings: {error}'**
  String errorLoadingSettings(Object error);

  /// No description provided for @errorSavingSettings.
  ///
  /// In en, this message translates to:
  /// **'Error saving settings: {error}'**
  String errorSavingSettings(Object error);

  /// No description provided for @getLanguageName.
  ///
  /// In en, this message translates to:
  /// **'{languageCode, select, ru {Russian} en {English} other {Unknown}}'**
  String getLanguageName(String languageCode);

  /// No description provided for @getLanguageDescription.
  ///
  /// In en, this message translates to:
  /// **'{languageCode, select, ru {Russian interface language} en {English interface language} other {Unknown language}}'**
  String getLanguageDescription(String languageCode);

  /// No description provided for @hvacHeatingEstimatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Heating Estimator'**
  String get hvacHeatingEstimatorTitle;

  /// No description provided for @roomAreaHelper.
  ///
  /// In en, this message translates to:
  /// **'Room area'**
  String get roomAreaHelper;

  /// No description provided for @selectRoomTypeHelper.
  ///
  /// In en, this message translates to:
  /// **'Select room type'**
  String get selectRoomTypeHelper;

  /// No description provided for @temperatureDifferenceHelperHeating.
  ///
  /// In en, this message translates to:
  /// **'Difference between desired and outdoor temperature'**
  String get temperatureDifferenceHelperHeating;

  /// No description provided for @ductAreaHelper.
  ///
  /// In en, this message translates to:
  /// **'Duct cross-sectional area or opening'**
  String get ductAreaHelper;

  /// No description provided for @airVelocityHelper.
  ///
  /// In en, this message translates to:
  /// **'Air flow velocity'**
  String get airVelocityHelper;

  /// No description provided for @atticAreaHelper.
  ///
  /// In en, this message translates to:
  /// **'Total attic area'**
  String get atticAreaHelper;

  /// No description provided for @heatingFormulaWhere.
  ///
  /// In en, this message translates to:
  /// **'where:'**
  String get heatingFormulaWhere;

  /// No description provided for @heatingFormulaPowerUnit.
  ///
  /// In en, this message translates to:
  /// **'{unit} - {description}'**
  String heatingFormulaPowerUnit(Object description, Object unit);

  /// No description provided for @heatingFormulaAreaUnit.
  ///
  /// In en, this message translates to:
  /// **'Area in {unit}'**
  String heatingFormulaAreaUnit(Object unit);

  /// No description provided for @heatingFormulaTempUnit.
  ///
  /// In en, this message translates to:
  /// **'Temperature difference in {unit}'**
  String heatingFormulaTempUnit(Object unit);

  /// No description provided for @heatingFormulaCoefficient.
  ///
  /// In en, this message translates to:
  /// **'Coefficient depends on room type'**
  String get heatingFormulaCoefficient;

  /// No description provided for @requiredHeatingPower.
  ///
  /// In en, this message translates to:
  /// **'Required heating power: {value} {unit}'**
  String requiredHeatingPower(String value, String unit);

  /// No description provided for @base1Label.
  ///
  /// In en, this message translates to:
  /// **'Base 1'**
  String get base1Label;

  /// No description provided for @base2Label.
  ///
  /// In en, this message translates to:
  /// **'Base 2'**
  String get base2Label;

  /// No description provided for @horizontalDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Horizontal distance'**
  String get horizontalDistanceLabel;

  /// No description provided for @angleDegreesLabel.
  ///
  /// In en, this message translates to:
  /// **'Slope angle (degrees)'**
  String get angleDegreesLabel;

  /// No description provided for @wallAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Wall area'**
  String get wallAreaLabel;

  /// No description provided for @openingAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Opening area (windows, doors)'**
  String get openingAreaLabel;

  /// No description provided for @openingAreaHelper.
  ///
  /// In en, this message translates to:
  /// **'Leave empty if there are no openings'**
  String get openingAreaHelper;

  /// No description provided for @blockAreaLabel.
  ///
  /// In en, this message translates to:
  /// **'Area of one block/brick'**
  String get blockAreaLabel;

  /// No description provided for @wasteFactorLabel.
  ///
  /// In en, this message translates to:
  /// **'Waste factor'**
  String get wasteFactorLabel;

  /// No description provided for @wasteFactorHelper.
  ///
  /// In en, this message translates to:
  /// **'Usually 1.05-1.10 (5-10% waste)'**
  String get wasteFactorHelper;

  /// No description provided for @concreteVolumeLabel.
  ///
  /// In en, this message translates to:
  /// **'Concrete volume (m³)'**
  String get concreteVolumeLabel;

  /// No description provided for @cementConsumptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Cement consumption (kg/m³)'**
  String get cementConsumptionLabel;

  /// No description provided for @cementConsumptionHelper.
  ///
  /// In en, this message translates to:
  /// **'Usually 300-400 kg/m³ for M300-M400'**
  String get cementConsumptionHelper;

  /// No description provided for @bagWeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Bag weight (kg)'**
  String get bagWeightLabel;

  /// No description provided for @bagWeightHelper.
  ///
  /// In en, this message translates to:
  /// **'Usually 50 kg'**
  String get bagWeightHelper;

  /// No description provided for @foundationLengthLabel.
  ///
  /// In en, this message translates to:
  /// **'Foundation length'**
  String get foundationLengthLabel;

  /// No description provided for @foundationWidthLabel.
  ///
  /// In en, this message translates to:
  /// **'Foundation width'**
  String get foundationWidthLabel;

  /// No description provided for @foundationHeightLabel.
  ///
  /// In en, this message translates to:
  /// **'Foundation height'**
  String get foundationHeightLabel;

  /// No description provided for @areaUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Area unit'**
  String get areaUnitLabel;

  /// No description provided for @lengthUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Length unit'**
  String get lengthUnitLabel;

  /// No description provided for @volumeUnitLabel.
  ///
  /// In en, this message translates to:
  /// **'Volume unit'**
  String get volumeUnitLabel;

  /// No description provided for @enterValueHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter value'**
  String get enterValueHelper;

  /// No description provided for @enterTemperatureHelper.
  ///
  /// In en, this message translates to:
  /// **'Enter temperature to convert'**
  String get enterTemperatureHelper;

  /// No description provided for @unitNameFormat.
  ///
  /// In en, this message translates to:
  /// **'{symbol} - {name}'**
  String unitNameFormat(String symbol, String name);

  /// No description provided for @unitFormat.
  ///
  /// In en, this message translates to:
  /// **'{name} ({symbol})'**
  String unitFormat(String name, String symbol);

  /// No description provided for @swapUnitsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Swap units'**
  String get swapUnitsTooltip;

  /// No description provided for @swapUnits.
  ///
  /// In en, this message translates to:
  /// **'Swap units'**
  String get swapUnits;

  /// No description provided for @converterVolumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Volume Converter'**
  String get converterVolumeTitle;

  /// No description provided for @converterWeightTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight Converter'**
  String get converterWeightTitle;

  /// No description provided for @converterLengthTitle.
  ///
  /// In en, this message translates to:
  /// **'Length Converter'**
  String get converterLengthTitle;

  /// No description provided for @converterPressureTitle.
  ///
  /// In en, this message translates to:
  /// **'Pressure Converter'**
  String get converterPressureTitle;

  /// No description provided for @converterTemperatureTitle.
  ///
  /// In en, this message translates to:
  /// **'Temperature Converter'**
  String get converterTemperatureTitle;

  /// No description provided for @converterTorqueTitle.
  ///
  /// In en, this message translates to:
  /// **'Torque Converter'**
  String get converterTorqueTitle;

  /// No description provided for @converterMomentTitle.
  ///
  /// In en, this message translates to:
  /// **'Moment Converter'**
  String get converterMomentTitle;

  /// No description provided for @converterMechanicalPowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Mechanical Power Converter'**
  String get converterMechanicalPowerTitle;

  /// No description provided for @converterFlowRateTitle.
  ///
  /// In en, this message translates to:
  /// **'Flow Rate Converter'**
  String get converterFlowRateTitle;

  /// No description provided for @converterElectricalVoltageTitle.
  ///
  /// In en, this message translates to:
  /// **'Electrical Voltage Converter'**
  String get converterElectricalVoltageTitle;

  /// No description provided for @converterElectricalPowerTitle.
  ///
  /// In en, this message translates to:
  /// **'Electrical Power Converter'**
  String get converterElectricalPowerTitle;

  /// No description provided for @converterElectricalCurrentTitle.
  ///
  /// In en, this message translates to:
  /// **'Electrical Current Converter'**
  String get converterElectricalCurrentTitle;

  /// No description provided for @converterDensityTitle.
  ///
  /// In en, this message translates to:
  /// **'Density Converter'**
  String get converterDensityTitle;

  /// No description provided for @converterAirPressureTitle.
  ///
  /// In en, this message translates to:
  /// **'Air Pressure Converter'**
  String get converterAirPressureTitle;

  /// No description provided for @converterFluidTitle.
  ///
  /// In en, this message translates to:
  /// **'Fluid Converter'**
  String get converterFluidTitle;

  /// No description provided for @converterWeightOfLiquidsTitle.
  ///
  /// In en, this message translates to:
  /// **'Weight of Liquids Converter'**
  String get converterWeightOfLiquidsTitle;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results:'**
  String get results;

  /// No description provided for @fanCatalog.
  ///
  /// In en, this message translates to:
  /// **'Fan Catalog'**
  String get fanCatalog;

  /// No description provided for @suitableFans.
  ///
  /// In en, this message translates to:
  /// **'Suitable Fans'**
  String get suitableFans;

  /// No description provided for @unsuitableFans.
  ///
  /// In en, this message translates to:
  /// **'Unsuitable Fans'**
  String get unsuitableFans;

  /// No description provided for @fansNotFound.
  ///
  /// In en, this message translates to:
  /// **'Fans not found'**
  String get fansNotFound;

  /// No description provided for @chart.
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get chart;

  /// No description provided for @select.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// No description provided for @selectFan.
  ///
  /// In en, this message translates to:
  /// **'Select Fan'**
  String get selectFan;

  /// No description provided for @selectFanMessage.
  ///
  /// In en, this message translates to:
  /// **'Fan \"{manufacturer} {model}\" will be selected for the project.\n\nWorking pressure: {pressure} Pa\nPower: {power} kW'**
  String selectFanMessage(String manufacturer, String model, String pressure, String power);

  /// No description provided for @fanSelected.
  ///
  /// In en, this message translates to:
  /// **'Fan \"{manufacturer} {model}\" selected'**
  String fanSelected(String manufacturer, String model);

  /// No description provided for @workingPressure.
  ///
  /// In en, this message translates to:
  /// **'Working Pressure'**
  String get workingPressure;

  /// No description provided for @power.
  ///
  /// In en, this message translates to:
  /// **'Power'**
  String get power;

  /// No description provided for @calculatorsNotFound.
  ///
  /// In en, this message translates to:
  /// **'Calculators not found'**
  String get calculatorsNotFound;

  /// No description provided for @parameters.
  ///
  /// In en, this message translates to:
  /// **'Parameters:'**
  String get parameters;

  /// No description provided for @workingPoint.
  ///
  /// In en, this message translates to:
  /// **'Working Point:'**
  String get workingPoint;

  /// No description provided for @flow.
  ///
  /// In en, this message translates to:
  /// **'Flow:'**
  String get flow;

  /// No description provided for @pressure.
  ///
  /// In en, this message translates to:
  /// **'Pressure:'**
  String get pressure;

  /// No description provided for @systemCurve.
  ///
  /// In en, this message translates to:
  /// **'System Curve:'**
  String get systemCurve;

  /// No description provided for @constructionCategory.
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get constructionCategory;

  /// No description provided for @hvacCategory.
  ///
  /// In en, this message translates to:
  /// **'HVAC'**
  String get hvacCategory;

  /// No description provided for @electricalCategory.
  ///
  /// In en, this message translates to:
  /// **'Electrical'**
  String get electricalCategory;

  /// No description provided for @convertersCategory.
  ///
  /// In en, this message translates to:
  /// **'Converters'**
  String get convertersCategory;

  /// No description provided for @suitable.
  ///
  /// In en, this message translates to:
  /// **'Suitable'**
  String get suitable;

  /// No description provided for @notSuitable.
  ///
  /// In en, this message translates to:
  /// **'Not Suitable'**
  String get notSuitable;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ru': return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
