import 'package:intl/intl.dart';

/// Utilidades para formateo de fechas
class DateFormatter {
  /// Formato corto: DD/MM/AAAA
  static String formatoCorto(DateTime date) {
    return DateFormat('dd/MM/yyyy').format(date);
  }

  /// Formato largo: DD de Mes de AAAA
  static String formatoLargo(DateTime date) {
    return DateFormat('dd \'de\' MMMM \'de\' yyyy', 'es_ES').format(date);
  }

  /// Formato con hora: DD/MM/AAAA HH:MM
  static String formatoConHora(DateTime date) {
    return DateFormat('dd/MM/yyyy HH:mm').format(date);
  }
}