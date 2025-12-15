import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final NumberFormat _formatter = NumberFormat.currency(
    symbol: '\$',
    decimalDigits: 2,
    locale: 'es_CO', // Formato colombiano
  );

  static String format(double amount) {
    return _formatter.format(amount);
  }

  static String formatWithoutSymbol(double amount) {
    return NumberFormat('#,##0.00', 'es_CO').format(amount);
  }

  static double parse(String text) {
    try {
      // Remover símbolos de moneda y espacios
      String cleanText = text.replaceAll(RegExp(r'[^\d,.-]'), '');
      // Reemplazar coma por punto si es necesario
      cleanText = cleanText.replaceAll(',', '.');
      return double.parse(cleanText);
    } catch (e) {
      return 0.0;
    }
  }
}