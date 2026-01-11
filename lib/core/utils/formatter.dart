import 'package:intl/intl.dart';

/// Utilidades para formateo de números y cantidades monetarias
class NumberFormatter {
  /// Formatea un número como cantidad monetaria con separadores de miles
  static String formatCurrency(double amount) {
    // Formatear con 2 decimales y separadores de miles
    final formatter = NumberFormat.currency(
      locale: 'es_CL', // Formato para Chile
      symbol: '\$',   // Símbolo de peso chileno
      decimalDigits: 0, // Sin decimales para pesos chilenos
    );

    // Para mantener decimales en ciertos casos, usamos este enfoque
    return '\$ ${amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}';
  }

  /// Formatea un porcentaje con 2 decimales
  static String formatPercentage(double percentage) {
    return '${percentage.toStringAsFixed(2)}%';
  }

  /// Valida si un string representa un número válido
  static bool isValidNumber(String value) {
    final number = double.tryParse(value);
    return number != null && number >= 0;
  }
}