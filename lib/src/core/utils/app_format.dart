import 'dart:ui';

import 'package:intl/intl.dart';

class AppFormat {
  const AppFormat._();

  /// `$69.00`: two decimals, so prices line up in lists.
  static String price(num value) =>
      NumberFormat.currency(locale: 'en_US', symbol: r'$').format(value);

  /// `05/10/2026` from an ISO date; empty when there is none.
  static String date(String? iso) {
    final DateTime? day = DateTime.tryParse(iso ?? '');

    return day == null ? '' : DateFormat('dd/MM/yyyy').format(day);
  }

  /// `940`, `1.2k`, `12k`: counts on product cards.
  static String compactCount(int value) {
    if (value < 1000) return '$value';
    final thousands = value / 1000;
    final text = thousands >= 10
        ? thousands.round().toString()
        : thousands.toStringAsFixed(1).replaceAll(RegExp(r'\.0$'), '');
    return '${text}k';
  }

  /// `#504EB7` from the catalog as a colour; the brand purple when it cannot be read.
  static Color color(String hex) {
    return Color(
      int.tryParse('FF${hex.replaceFirst('#', '')}', radix: 16) ?? 0xFF504EB7,
    );
  }
}
