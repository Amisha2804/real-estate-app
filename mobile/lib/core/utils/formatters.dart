import 'package:intl/intl.dart';

class Formatters {
  Formatters._();

  /// Indian-style short price: ₹1.2 Cr, ₹45 L, ₹38,000.
  static String price(num value, {String currency = '₹'}) {
    if (value >= 10000000) {
      final cr = value / 10000000;
      return '$currency${_trim(cr)} Cr';
    }
    if (value >= 100000) {
      final l = value / 100000;
      return '$currency${_trim(l)} L';
    }
    return '$currency${NumberFormat.decimalPattern('en_IN').format(value)}';
  }

  /// Rent-style price with /mo suffix.
  static String rent(num value, {String currency = '₹'}) =>
      '${price(value, currency: currency)}/mo';

  static String _trim(double v) {
    final s = v.toStringAsFixed(2);
    return s.endsWith('.00') ? s.substring(0, s.length - 3) : s.replaceAll(RegExp(r'0$'), '');
  }

  static String area(num sqft) =>
      '${NumberFormat.decimalPattern('en_IN').format(sqft)} sq.ft';

  static String compact(num value) => NumberFormat.compact().format(value);

  static String relativeTime(DateTime date) {
    final diff = DateTime.now().difference(date);
    if (diff.inDays > 30) return DateFormat('d MMM').format(date);
    if (diff.inDays >= 1) return '${diff.inDays}d ago';
    if (diff.inHours >= 1) return '${diff.inHours}h ago';
    if (diff.inMinutes >= 1) return '${diff.inMinutes}m ago';
    return 'just now';
  }

  static String time(DateTime date) => DateFormat('h:mm a').format(date);
}
