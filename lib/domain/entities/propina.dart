import 'package:equatable/equatable.dart';

/// Entidad que representa una propina calculada y validada
class Propina extends Equatable {
  final DateTime fecha;
  final double montoTotal;
  final double montoTransbank;
  final double montoCocina;
  final Map<String, double> montosPorGarzon;

  const Propina({
    required this.fecha,
    required this.montoTotal,
    required this.montoTransbank,
    required this.montoCocina,
    required this.montosPorGarzon,
  });

  @override
  List<Object?> get props => [
        fecha,
        montoTotal,
        montoTransbank,
        montoCocina,
        montosPorGarzon,
      ];

  /// Valida que los montos no sean negativos
  bool get isValid => _validateAmounts();

  bool _validateAmounts() {
    if (montoTotal < 0 || montoTransbank < 0 || montoCocina < 0) {
      return false;
    }
    
    for (final monto in montosPorGarzon.values) {
      if (monto < 0) {
        return false;
      }
    }
    
    return true;
  }

  /// Valida que la suma de montos coincida con el total
  bool get isConsistent => _validateConsistency();

  bool _validateConsistency() {
    final totalDistribuido = montoTransbank + montoCocina + montosPorGarzon.values.fold<double>(0, (sum, value) => sum + value);
    // Permitimos una pequeña diferencia por redondeo
    return (totalDistribuido - montoTotal).abs() < 0.01;
  }

  /// Crea una copia con nuevos valores
  Propina copyWith({
    DateTime? fecha,
    double? montoTotal,
    double? montoTransbank,
    double? montoCocina,
    Map<String, double>? montosPorGarzon,
  }) {
    return Propina(
      fecha: fecha ?? this.fecha,
      montoTotal: montoTotal ?? this.montoTotal,
      montoTransbank: montoTransbank ?? this.montoTransbank,
      montoCocina: montoCocina ?? this.montoCocina,
      montosPorGarzon: montosPorGarzon ?? this.montosPorGarzon,
    );
  }
}