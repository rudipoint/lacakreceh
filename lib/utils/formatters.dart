
import 'package:intl/intl.dart';

class AppFormatters {
  static String rupiah(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  static String shortDate(String isoString) {
    final dt = DateTime.tryParse(isoString) ?? DateTime.now();
    return DateFormat('dd MMM yyyy', 'id_ID').format(dt);
  }
}
