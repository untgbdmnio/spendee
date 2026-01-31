import 'package:intl/intl.dart';

class CurrencyFormat {
  static String convertToIdr(dynamic number, int decimalDigit) {
    NumberFormat currencyFormatter = NumberFormat.currency(
      locale: 'id',
      symbol: 'Rp ',
      decimalDigits: decimalDigit,
    );
    return currencyFormatter.format(number);
  }

  static double parseIdr(String amountString) {
    try {
      String cleanedString = amountString.replaceAll(RegExp(r'[^0-9]'), '');
      return double.parse(cleanedString);
    } catch (e) {
      return 0.0;
    }
  }
}


class DateFormatter {
  /// Fungsi fleksibel dengan default format 'dd MMM yyyy'
  /// Contoh penggunaan: 
  /// 1. DateFormatter.format(date) -> 31 Jan 2026
  /// 2. DateFormatter.format(date, pattern: 'EEEE, dd MMMM') -> Sabtu, 31 Januari
  static String format(DateTime date, {String pattern = 'dd MMM yyyy', String locale = 'id_ID'}) {
    try {
      return DateFormat(pattern, locale).format(date);
    } catch (e) {
      return date.toString(); // Fallback jika pattern salah
    }
  }

  /// Khusus untuk format Jam
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }
}