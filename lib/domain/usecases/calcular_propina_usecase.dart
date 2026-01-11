import 'package:calculadora_propinas/core/errors/exceptions.dart';
import 'package:calculadora_propinas/domain/entities/propina.dart';

/// Servicio encargado de realizar cálculos de propinas con validaciones robustas
class CalculadoraPropinaService {
  /// Calcula la distribución de propinas según los parámetros dados
  /// 
  /// [montoTotal] Monto total sobre el cual se calcularán las propinas
  /// [porcentajeTransbank] Porcentaje para Transbank
  /// [porcentajeCocina] Porcentaje para cocina
  /// [porcentajesGarzones] Mapa con los porcentajes para cada garzón
  /// 
  /// Lanza excepciones si los parámetros no cumplen con las reglas de negocio
  Propina calcular({
    required double montoTotal,
    required double porcentajeTransbank,
    required double porcentajeCocina,
    required Map<String, double> porcentajesGarzones,
  }) {
    // Validaciones de entrada
    _validarEntradas(montoTotal, porcentajeTransbank, porcentajeCocina, porcentajesGarzones);

    // Validación de porcentajes totales
    final porcentajeTotal = porcentajeTransbank + porcentajeCocina + porcentajesGarzones.values.fold<double>(0, (sum, value) => sum + value);
    if (porcentajeTotal > 100.0) {
      throw PorcentajesInvalidosException(
        "La suma de porcentajes (${porcentajeTotal.toStringAsFixed(2)}%) excede el 100%"
      );
    }

    // Cálculos
    final montoTransbank = montoTotal * (porcentajeTransbank / 100);
    final subtotal = montoTotal - montoTransbank;
    final montoCocina = subtotal * (porcentajeCocina / 100);
    final restante = subtotal - montoCocina;

    // Calcular puntos proporcionales para cada garzón
    final totalPuntos = porcentajesGarzones.values.fold<double>(0.0, (a, b) => a + b);

    // Distribuir proporcionalmente el resto entre los garzones
    final montosPorGarzon = <String, double>{};
    for (final entry in porcentajesGarzones.entries) {
      final porcentaje = entry.value;
      montosPorGarzon[entry.key] = restante * (porcentaje / totalPuntos);
    }

    // Crear y retornar la entidad Propina
    final propina = Propina(
      fecha: DateTime.now(),
      montoTotal: montoTotal,
      montoTransbank: montoTransbank,
      montoCocina: montoCocina,
      montosPorGarzon: montosPorGarzon,
    );

    // Validar que la propina cumpla con las reglas de negocio
    if (!propina.isValid) {
      throw ValoresNegativosException("La propina calculada contiene valores inválidos");
    }

    if (!propina.isConsistent) {
      throw Exception("La propina calculada no es consistente");
    }

    return propina;
  }

  /// Valida los parámetros de entrada
  void _validarEntradas(
    double montoTotal,
    double porcentajeTransbank,
    double porcentajeCocina,
    Map<String, double> porcentajesGarzones,
  ) {
    // Validar que los montos no sean negativos
    if (montoTotal < 0) {
      throw ValoresNegativosException("El monto total no puede ser negativo");
    }

    if (porcentajeTransbank < 0) {
      throw ValoresNegativosException("El porcentaje de Transbank no puede ser negativo");
    }

    if (porcentajeCocina < 0) {
      throw ValoresNegativosException("El porcentaje de cocina no puede ser negativo");
    }

    for (final entry in porcentajesGarzones.entries) {
      if (entry.value < 0) {
        throw ValoresNegativosException("El porcentaje para ${entry.key} no puede ser negativo");
      }
      
      if (entry.value > 100) {
        throw PorcentajeInvalidoException("El porcentaje para ${entry.key} no puede exceder 100%");
      }
    }

    // Validar que haya al menos un garzón
    if (porcentajesGarzones.isEmpty) {
      throw SinGarzonesException();
    }

    // Validar que todos los nombres de garzones no estén vacíos
    for (final nombre in porcentajesGarzones.keys) {
      if (nombre.trim().isEmpty) {
        throw Exception("Los nombres de los garzones no pueden estar vacíos");
      }
    }
  }
}