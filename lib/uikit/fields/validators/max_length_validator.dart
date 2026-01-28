import 'package:calc/l10n/app_localizations.dart';
import 'package:calc/uikit/fields/validators/field_validator.dart';


/// {@template max_length_validator.class}
/// Validator that checks max allowed length of a string.
/// {@endtemplate}
class MaxLengthValidator<T extends Object> extends FieldValidator<T> {
  /// Localizations.
  final AppLocalizations localizations;

  /// Max allowed length.
  final int maxLength;

  /// Creates an instance of [MaxLengthValidator].
  const MaxLengthValidator(this.localizations, {required this.maxLength});

  @override
  String? validate(Object? value) {
    if (value != null && value is String && value.trim().length > maxLength) {
      return localizations.invalidFieldMaxLengthError(maxLength);
    }

    return null;
  }
}
