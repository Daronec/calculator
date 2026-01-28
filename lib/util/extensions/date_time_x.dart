import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:calc/l10n/app_localizations.dart';

/// Bunch of useful methods for [DateTime].
extension DateTimeX on DateTime {
  /// Default locale used throughout the app.
  static const defaultLocale = 'ru_RU';

  /// Returns true if this and other date time objects are the same calendar dates.
  bool isSameCalendarDate(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  /// Returns true if this date is between the [startDate] and [endDate].
  bool isWithinDatesRange({
    required DateTime startDate,
    required DateTime endDate,
  }) =>
      isCalendarDateSameOrAfter(startDate) &&
      isCalendarDateSameOrBefore(endDate);

  /// Returns true if this date is same or after the [other].
  bool isCalendarDateSameOrAfter(DateTime other) =>
      isSameCalendarDate(other) || isAfter(other.toCalendarDate());

  /// Returns true if this date is same or before the [other].
  bool isCalendarDateSameOrBefore(DateTime other) =>
      isSameCalendarDate(other) || isBefore(other..toCalendarDate());

  /// Returns this DateTime formatted with 'd MMMM yyyy' format considering [locale].
  ///
  /// Example result: '02 ноября 1997'.
  String formatDayMonthYear({String locale = defaultLocale}) =>
      DateFormat('d MMMM yyyy', locale).format(this);

  /// Returns this DateTime formatted with 'dd.MM.yy' format considering [locale].
  ///
  /// Example result: '02.03.25'.
  String formatDateShort({String locale = defaultLocale}) =>
      DateFormat('dd.MM.yy', locale).format(this);

  /// Returns this DateTime formatted with 'E' format considering [locale].
  ///
  /// Example result: 'ВТ'.
  String formatWeekday({String locale = defaultLocale}) =>
      DateFormat('E', locale).format(this);

  /// Returns this DateTime formatted with 'd MMMM' format considering [locale].
  ///
  /// Example result: '02 ноября'.
  String formatDayMonth({String locale = defaultLocale}) =>
      DateFormat('d MMMM', locale).format(this);

  /// Returns this DateTime formatted with 'HH:mm' format considering [locale].
  ///
  /// Example result: '13  :  45'.
  String formatHoursMinutesLong({String locale = defaultLocale}) =>
      DateFormat('HH  :  mm', locale).format(this);

  /// Returns this DateTime formatted with 'HH:mm' format considering [locale].
  ///
  /// Example result: '13:45'.
  String formatHoursMinutes({String locale = defaultLocale}) =>
      DateFormat('HH:mm', locale).format(this);

  /// Returns this DateTime formatted with 'MMMM' format considering [locale].
  ///
  /// Example result: 'ноябрь'.
  String formatMonth({String locale = defaultLocale}) =>
      DateFormat('MMMM', locale).format(this);

  /// Returns this DateTime formatted with 'MMM' format considering [locale].
  ///
  /// Example result: 'февр'.
  String formatMonthShort({String locale = defaultLocale}) =>
      DateFormat('MMM', locale).format(this);

  /// Returns this DateTime formatted with 'LLLL' or 'LLLL yyyy' format considering [locale].
  ///
  /// Using 'yyyy' depends whether this date year and current device date year matches.
  ///
  /// Example result: 'ноябрь' or 'ноябрь 2023'.
  String formatFullMonth({String locale = defaultLocale}) {
    final now = DateTime.now();

    if (now.year == year) {
      return DateFormat('LLLL', locale).format(this);
    }

    return DateFormat('LLLL yyyy', locale).format(this);
  }

  /// Returns this DateTime formatted with 'EEEE, d MMMM' or 'EEEE, d MMMM y' format considering [locale].
  ///
  /// Using 'yyyy' depends whether this date year and current device date year matches.
  ///
  /// Example result: 'воскресенье, 15 октября' or 'воскресенье, 15 октября 2023'.
  String formatFullCalendar({String locale = defaultLocale}) {
    final now = DateTime.now();

    if (now.year == year) {
      return DateFormat('EEEE, d MMMM', locale).format(this);
    }

    return DateFormat('EEEE, d MMMM y', locale).format(this);
  }

  /// Returns this DateTime formatted with 'd MMMM' or 'd MMMM yyyy' format considering [locale].
  ///
  /// Using 'yyyy' depends whether this date year and current device date year matches.
  ///
  /// Example result: '15 октября' or '15 октября 2024'.
  String formatFullCalendarDateMonthYear({String locale = defaultLocale}) {
    final now = DateTime.now();

    if (now.year == year) {
      return DateFormat('d MMMM', locale).format(this);
    }

    return DateFormat('d MMMM yyyy', locale).format(this);
  }

  /// Returns this DateTime formatted with 'd MMMM, EEEE' format considering [locale].
  ///
  /// Example result: '15 октября, воскресенье'.
  String formatDateWeekDay({String locale = defaultLocale}) {
    return DateFormat('d MMMM, EEEE', locale).format(this);
  }

  /// Returns this DateTime formatted with 'd MMMM' or 'd MMMM y' format.
  ///
  /// Using 'yyyy' depends whether this date year and current device date year matches.
  ///
  /// Example result: '15 октября' or '15 октября 2023'.
  String formatDayMonthOptionalYear({DateTime? dateTimeToCompare}) {
    final other = dateTimeToCompare ?? DateTime.now();

    if (other.year == year) {
      return formatDayMonth();
    }

    return formatDayMonthYear();
  }

  /// Returns this [DateTime] in ISO 8601 format.
  ///
  /// Adds timezone offset to the end of the string
  /// and deletes miliseconds.
  String formatIso8601WithUtc() {
    final formatter = DateFormat("yyyy-MM-dd'T'HH:mm:ss");

    final hoursOffset = timeZoneOffset.inHours.toString().padLeft(2, '0');
    final minutesOffset = (timeZoneOffset.inMinutes % 60).toString().padLeft(
      2,
      '0',
    );
    final sign = timeZoneOffset.isNegative ? '-' : '+';
    final offsetString = '$sign$hoursOffset:$minutesOffset';

    return '${formatter.format(this)}$offsetString';
  }

  /// Returns this DateTime formatted with 'yyyy-MM-dd' format considering [locale].
  ///
  /// Example result: '1997-11-02'.
  String formatDateToBackend({String locale = defaultLocale}) =>
      DateFormat('yyyy-MM-dd', locale).format(this);

  /// Formats the difference between this and [anotherDateTime] in a pretty way.
  String formatPrettyDifference({
    required DateTime anotherDateTime,
    required AppLocalizations l10n,
  }) {
    final duration = difference(anotherDateTime);

    if (duration.inMinutes < 60) {
      return '${duration.inMinutes} ${l10n.shortMin}';
    } else if (duration.inHours < 24) {
      return '${duration.inHours} ${l10n.shortHour}';
    } else if (duration.inDays < 30) {
      return '${duration.inDays} ${l10n.shortDay}';
    }

    return '${(duration.inDays / 30).floor()} ${l10n.shortMonth}';
  }

  /// Formats this DateTime as date with duration.
  String formatDateWithDuration({
    required DateTime start,
    required DateTime end,
    bool includeYear = true,
    String locale = defaultLocale,
  }) {
    final startDate = DateFormat(
      'd MMMM${includeYear ? ' yyyy' : ''}, HH:mm',
      locale,
    ).format(start);
    final endTime = DateFormat('HH:mm', locale).format(end);

    return '$startDate–$endTime';
  }

  /// Formats this DateTime as time left.
  String formatTimeLeft({
    required DateTime start,
    required AppLocalizations l10n,
  }) {
    final remainingDuration = start.difference(this);

    final hours = remainingDuration.inHours;
    final minutes = remainingDuration.inMinutes % 60;

    return '${l10n.through} $hours ${l10n.shortHour} $minutes ${l10n.shortMin}';
  }

  /// Formats this DateTime as date with duration or time left.
  String formatDateWithDurationOrTimeLeft({
    required DateTime start,
    required DateTime end,
    required AppLocalizations l10n,
    bool includeYear = true,
  }) {
    final remainingDuration = start.difference(this);

    if (start.day == end.day && remainingDuration.inHours.abs() < 24) {
      return formatTimeLeft(start: start, l10n: l10n);
    }

    return formatDateWithDuration(
      start: start,
      end: end,
      includeYear: includeYear,
    );
  }

  /// Formats this [DateTime] as day of week.
  ///
  /// 'Monday', etc.
  String formatDayOfWeek({String locale = 'ru_RU'}) {
    return DateFormat('EEEE', locale).format(this);
  }

  /// Returns string formatting 2 dates: start and end.
  ///
  /// Example: '13.01.24 - 13.02.24'.
  static String rangeFormatter(
    DateTime startDate,
    DateTime endDate, {
    String locale = defaultLocale,
  }) {
    final buffer = StringBuffer()
      ..write(startDate.formatDateShort(locale: locale).toUpperCase())
      ..write(' - ')
      ..write(endDate.formatDateShort(locale: locale));

    return buffer.toString();
  }

  /// Returns string formatting 2 dates: start and end.
  ///
  /// Example: 'ВТ, 2 ноября 2024 ∙ 14:00-15:00'.
  static String sameDayRangeFormatter(
    DateTime startDate,
    DateTime endDate, {
    String locale = defaultLocale,
  }) {
    final buffer = StringBuffer()
      ..write(startDate.formatWeekday(locale: locale).toUpperCase())
      ..write(', ')
      ..write(startDate.formatDayMonth(locale: locale));

    final now = DateTime.now();

    if (startDate.year != now.year) {
      buffer
        ..write(' ')
        ..write(startDate.year.toString());
    }

    buffer
      ..write(' ∙ ')
      ..write(startDate.formatHoursMinutes(locale: locale))
      ..write(' - ')
      ..write(endDate.formatHoursMinutes(locale: locale));

    return buffer.toString();
  }

  /// Returns [startDate] and [endDate] formatted with [formatFullCalendarDateMonthYear] considering [locale].
  ///
  /// Applies [formatFullCalendarDateMonthYear] to [startDate].
  ///
  /// Adds [startDate] - [endDate] time range.
  ///
  /// Example result: '15 октября, 13:30-14:00' or '15 октября 2024, 13:30-14:00'.
  static String dateTimeRangeFormatter(
    DateTime startDate,
    DateTime endDate, {
    String locale = defaultLocale,
  }) {
    final buffer = StringBuffer()
      ..write(startDate.formatFullCalendarDateMonthYear(locale: locale))
      ..write(', ')
      ..write(startDate.formatHoursMinutes(locale: locale))
      ..write('-')
      ..write(endDate.formatHoursMinutes(locale: locale));

    return buffer.toString();
  }

  /// Returns the count of days from start of the week the [day] belongs.
  static int getWeekDaysCountBeforeDay(DateTime day) {
    /// Week starts from monday, that's why we have to use daysTillFullPage.
    const daysTillFullPage = DateTime.daysPerWeek - 1;

    return (day.weekday + daysTillFullPage) % DateTime.daysPerWeek;
  }

  /// Returns first day of week the [day] belongs.
  static DateTime firstDayOfWeek(DateTime day) {
    final daysBefore = getWeekDaysCountBeforeDay(day);

    return day.subtract(Duration(days: daysBefore));
  }

  /// Returns the count of days from the [day] till the end of the week it belongs.
  static int getWeekDaysCountAfterDay(DateTime day) {
    return DateTime.daysPerWeek - day.weekday;
  }

  /// Returns amount of dates between [first] and [last].
  static int daysAmountInRange({
    required DateTime first,
    required DateTime last,
  }) => first.isSameCalendarDate(last) ? 1 : last.difference(first).inDays;

  /// Returns [DateTime] list of dates between [first] and [last].
  static List<DateTime> daysInRange({
    required DateTime first,
    required DateTime last,
  }) {
    final daysCount = daysAmountInRange(first: first, last: last);

    return List.generate(
      daysCount,
      (index) => DateTime.utc(first.year, first.month, first.day + index),
    );
  }

  /// Returns true if given [date] belongs to the given [month].
  static bool isDateBelongsToMonth({
    required DateTime date,
    required DateTime month,
  }) {
    return date.month == month.month && date.year == month.year;
  }

  /// Returns this date in UTC format, without its time part.
  DateTime toCalendarDate() {
    return DateTime(year, month, day);
  }

  /// Returns first date of month for the date.
  DateTime firstDateOfMonth() {
    return DateTime(year, month);
  }

  /// Returns the last date of month for the date.
  DateTime lastDateOfMonth() {
    final firstDateOfNextMonth = DateTime(year, month + 1);

    return firstDateOfNextMonth
        .subtract(const Duration(days: 1))
        .toCalendarDate();
  }

  /// Returns the last date of month for the date with time tail.
  ///
  /// Example result: 2025-03-31T23:59:59.999Z.
  DateTime lastDateOfMonthWithTimeTail() {
    final lastDate = lastDateOfMonth();

    return lastDate
        .add(const Duration(days: 1))
        .subtract(const Duration(milliseconds: 1));
  }

  /// Returns first date of week for the date.
  DateTime firstDateOfThisWeek() {
    return subtract(Duration(days: weekday - 1)).toCalendarDate();
  }

  /// Returns last date of week for the date.
  DateTime lastDateOfThisWeek() {
    final firstDayOfWeek = firstDateOfThisWeek();

    return firstDayOfWeek
        .add(const Duration(days: DateTime.daysPerWeek - 1))
        .toCalendarDate();
  }
}

/// Bunch of useful methods for [TimeOfDay].
extension TimeOfDayX on TimeOfDay {
  /// Returns this time of day formatted with 'HH:mm' format.
  ///
  /// Example result: '13:45'.
  String get formatted {
    final stringBuffer = StringBuffer()
      ..write(hour.toString().padLeft(2, '0'))
      ..write(':')
      ..write(minute.toString().padLeft(2, '0'));

    return stringBuffer.toString();
  }

  /// Compares this time to [other].
  int compareInnerTo(TimeOfDay other) {
    final hourValue = hour == 0 ? 24 : hour;
    final otherHourValue = other.hour == 0 ? 24 : other.hour;

    if (hourValue < otherHourValue) return -1;
    if (hourValue > otherHourValue) return 1;
    if (minute < other.minute) return -1;
    if (minute > other.minute) return 1;

    return 0;
  }

  /// Returns true if this time is before or equal to [other].
  bool isInnerBefore(TimeOfDay other) {
    return compareInnerTo(other) < 0;
  }

  /// Returns true if this time is after or equal to [other].
  bool isInnerAfter(TimeOfDay other) {
    return compareInnerTo(other) > 0;
  }
}
