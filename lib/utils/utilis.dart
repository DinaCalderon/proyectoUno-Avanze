// lib/utils/utils.dart
import 'package:intl/intl.dart';

class Utils {
  /// Convierte un número a formato moneda COP (Pesos Colombianos)
  static String formatCOP(num valor) {
    final formato = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return formato.format(valor);
  }
}
