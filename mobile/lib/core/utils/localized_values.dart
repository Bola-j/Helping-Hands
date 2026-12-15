import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

String localizedNumber(num value, Locale locale) =>
    NumberFormat.decimalPattern(locale.toLanguageTag()).format(value);

String isolateLtr(String value) => '\u2068$value\u2069';

TextAlign ltrTextAlignForLocale(BuildContext context) =>
    Localizations.localeOf(context).languageCode == 'ar'
    ? TextAlign.right
    : TextAlign.left;
