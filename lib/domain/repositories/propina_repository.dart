import '../entities/propina.dart';

/// Contrato para el repositorio de propinas
abstract class PropinaRepository {
  /// Guarda una propina en el almacenamiento persistente
  Future<void> guardarPropina(Propina propina);

  /// Obtiene el historial de propinas
  Future<List<Propina>> obtenerHistorial();

  /// Elimina una propina del historial
  Future<void> eliminarPropina(int index);

  /// Genera un CSV con el historial de propinas
  Future<String> generarCSV();
}