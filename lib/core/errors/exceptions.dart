/// Excepción lanzada cuando los porcentajes exceden el 100%
class PorcentajesInvalidosException implements Exception {
  final String message;
  
  PorcentajesInvalidosException([this.message = "La suma de porcentajes excede el 100%"]);
  
  @override
  String toString() => message;
}

/// Excepción lanzada cuando se ingresan valores negativos
class ValoresNegativosException implements Exception {
  final String message;
  
  ValoresNegativosException([this.message = "No se permiten valores negativos"]);
  
  @override
  String toString() => message;
}

/// Excepción lanzada cuando no hay garzones para distribuir
class SinGarzonesException implements Exception {
  final String message;
  
  SinGarzonesException([this.message = "Debe haber al menos un garzón para distribuir la propina"]);
  
  @override
  String toString() => message;
}

/// Excepción lanzada cuando los porcentajes son inválidos
class PorcentajeInvalidoException implements Exception {
  final String message;
  
  PorcentajeInvalidoException([this.message = "Uno o más porcentajes están fuera del rango válido (0-100)"]);
  
  @override
  String toString() => message;
}