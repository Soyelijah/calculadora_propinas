import 'package:intl/intl.dart';

class DateFormatter {
  static String formatoCorto(DateTime fecha) {
    return DateFormat('dd/MM/yyyy').format(fecha);
  }

  static String formatoLargo(DateTime fecha) {
    return DateFormat('EEEE dd MMMM yyyy', 'es_CL').format(fecha);
  }
}