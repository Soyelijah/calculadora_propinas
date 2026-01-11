import '../entities/garzon.dart';
import '../../core/errors/exceptions.dart';

/// Servicio para gestionar garzones
class GestionarGarzonesService {
  /// Valida un garzón antes de agregarlo
  bool validarGarzon(Garzon garzon) {
    return garzon.isValid;
  }

  /// Calcula el porcentaje total de todos los garzones
  double calcularPorcentajeTotal(List<Garzon> garzones) {
    return garzones.fold<double>(0, (sum, garzon) => sum + garzon.porcentaje);
  }

  /// Verifica que el porcentaje total no exceda 100%
  bool verificarPorcentajeTotal(List<Garzon> garzones) {
    final total = calcularPorcentajeTotal(garzones);
    return total <= 100.0;
  }

  /// Agrega un garzón a la lista si es válido
  List<Garzon> agregarGarzon(List<Garzon> garzones, Garzon nuevoGarzon) {
    if (!validarGarzon(nuevoGarzon)) {
      throw Exception("El garzón no es válido");
    }

    final nuevosGarzones = List<Garzon>.from(garzones);
    nuevosGarzones.add(nuevoGarzon);

    if (!verificarPorcentajeTotal(nuevosGarzones)) {
      throw PorcentajesInvalidosException("Agregar este garzón excedería el 100% total");
    }

    return nuevosGarzones;
  }

  /// Actualiza un garzón existente
  List<Garzon> actualizarGarzon(List<Garzon> garzones, String nombreAntiguo, Garzon garzonActualizado) {
    if (!validarGarzon(garzonActualizado)) {
      throw Exception("El garzón no es válido");
    }

    final nuevosGarzones = List<Garzon>.from(garzones);
    final index = nuevosGarzones.indexWhere((g) => g.nombre == nombreAntiguo);

    if (index == -1) {
      throw Exception("El garzón no existe");
    }

    // Reemplazar el garzón
    nuevosGarzones[index] = garzonActualizado;

    if (!verificarPorcentajeTotal(nuevosGarzones)) {
      throw PorcentajesInvalidosException("Actualizar este garzón excedería el 100% total");
    }

    return nuevosGarzones;
  }

  /// Elimina un garzón de la lista
  List<Garzon> eliminarGarzon(List<Garzon> garzones, String nombreGarzon) {
    final nuevosGarzones = List<Garzon>.from(garzones);
    nuevosGarzones.removeWhere((g) => g.nombre == nombreGarzon);

    return nuevosGarzones;
  }
}