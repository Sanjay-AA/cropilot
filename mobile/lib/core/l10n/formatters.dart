import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Locale-aware number, unit, date, time, and currency formatters (Western digits).
class AppFormatters {
  const AppFormatters._();

  static String _localeTag(BuildContext context) {
    final code = Localizations.localeOf(context).languageCode;
    // Keep Western digits across en/ta/hi for Indian farmer readability.
    switch (code) {
      case 'ta':
        return 'ta_IN';
      case 'hi':
        return 'hi_IN';
      default:
        return 'en_IN';
    }
  }

  static String formatDecimal(BuildContext context, num value, {int decimals = 1}) {
    final pattern = decimals <= 0 ? '#,##0' : '#,##0.${'0' * decimals}';
    return NumberFormat(pattern, 'en_IN').format(value);
  }

  static String formatTempC(BuildContext context, num? tempC) {
    if (tempC == null) return '--';
    return '${formatDecimal(context, tempC, decimals: 1)}°C';
  }

  static String formatRainMm(BuildContext context, num? mm) {
    if (mm == null) return '--';
    return '${formatDecimal(context, mm, decimals: 1)} mm';
  }

  static String formatPercent(BuildContext context, num? pct) {
    if (pct == null) return '--';
    return '${formatDecimal(context, pct, decimals: 0)}%';
  }

  static String formatCurrencyInr(BuildContext context, num amount) {
    return NumberFormat.currency(
      locale: 'en_IN',
      symbol: '₹',
      decimalDigits: amount % 1 == 0 ? 0 : 2,
    ).format(amount);
  }

  static String formatDateShort(BuildContext context, DateTime dt) {
    return DateFormat.yMMMd(_localeTag(context)).format(dt.toLocal());
  }

  static String formatTimeShort(BuildContext context, DateTime dt) {
    return DateFormat.Hm(_localeTag(context)).format(dt.toLocal());
  }
}
