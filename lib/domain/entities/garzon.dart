import 'package:equatable/equatable.dart';

/// Entidad que representa un garzón
class Garzon extends Equatable {
  final String nombre;
  final double porcentaje;

  const Garzon({
    required this.nombre,
    required this.porcentaje,
  });

  @override
  List<Object?> get props => [nombre, porcentaje];

  /// Valida que el garzón tenga un nombre y porcentaje válido
  bool get isValid => _validateNombre() && _validatePorcentaje();

  bool _validateNombre() {
    return nombre.trim().isNotEmpty;
  }

  bool _validatePorcentaje() {
    return porcentaje >= 0 && porcentaje <= 100;
  }

  /// Crea una copia con nuevos valores
  Garzon copyWith({
    String? nombre,
    double? porcentaje,
  }) {
    return Garzon(
      nombre: nombre ?? this.nombre,
      porcentaje: porcentaje ?? this.porcentaje,
    );
  }

  /// Verifica si el porcentaje es válido (entre 0 y 100)
  bool get esPorcentajeValido => porcentaje >= 0 && porcentaje <= 100;
}