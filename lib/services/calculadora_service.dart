import '../models/garzon.dart';

class CalculadoraService {
  double calcularTransbank(double total, double porcentaje) =>
      total * porcentaje / 100;

  double calcularCocina(double restante, double porcentaje) =>
      restante * porcentaje / 100;

  Map<String, double> calcularPropinas(
    double restante,
    List<Garzon> garzones,
  ) {
    final resultado = <String, double>{};
    for (var g in garzones) {
      resultado[g.nombre] = restante * g.porcentaje / 100;
    }
    return resultado;
  }
}