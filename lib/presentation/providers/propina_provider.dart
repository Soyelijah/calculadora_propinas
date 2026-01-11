import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/propina.dart';
import '../../domain/usecases/calcular_propina_usecase.dart';

// Estado para el cálculo de propinas
final propinaStateProvider = StateProvider<AsyncValue<Propina>?>((ref) => null);

// Provider para el servicio de cálculo de propinas
final calcularPropinaServiceProvider = Provider<CalculadoraPropinaService>((ref) {
  return CalculadoraPropinaService();
});

// Función para calcular propina
final calcularPropinaProvider = FutureProvider.family<Propina, ({double montoTotal, double porcentajeTransbank, double porcentajeCocina, Map<String, double> porcentajesGarzones})>(
  (ref, params) async {
    final service = ref.read(calcularPropinaServiceProvider);
    return service.calcular(
      montoTotal: params.montoTotal,
      porcentajeTransbank: params.porcentajeTransbank,
      porcentajeCocina: params.porcentajeCocina,
      porcentajesGarzones: params.porcentajesGarzones,
    );
  },
);