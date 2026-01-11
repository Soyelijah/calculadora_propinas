import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/garzon.dart';
import '../../domain/usecases/gestionar_garzones_usecase.dart';

// Provider para la lista de garzones
final garzonesProvider = StateProvider<List<Garzon>>((ref) {
  // Inicializar con garzones por defecto
  return [
    const Garzon(nombre: 'Ana', porcentaje: 30),
    const Garzon(nombre: 'Luis', porcentaje: 70),
  ];
});

// Provider para el servicio de gestión de garzones
final gestionarGarzonesServiceProvider = Provider<GestionarGarzonesService>((ref) {
  return GestionarGarzonesService();
});

// Provider para el total de porcentaje
final porcentajeTotalProvider = Provider<double>((ref) {
  final garzones = ref.watch(garzonesProvider);
  final service = ref.watch(gestionarGarzonesServiceProvider);
  return service.calcularPorcentajeTotal(garzones);
});

// Provider para verificar si el total excede 100%
final esPorcentajeValidoProvider = Provider<bool>((ref) {
  final garzones = ref.watch(garzonesProvider);
  final service = ref.watch(gestionarGarzonesServiceProvider);
  return service.verificarPorcentajeTotal(garzones);
});