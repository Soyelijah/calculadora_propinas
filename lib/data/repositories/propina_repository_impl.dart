import 'package:hive/hive.dart';
import '../../domain/entities/propina.dart';
import '../../domain/repositories/propina_repository.dart';

/// Implementación del repositorio de propinas usando Hive
class PropinaRepositoryImpl implements PropinaRepository {
  final Box box;

  PropinaRepositoryImpl(this.box);

  @override
  Future<void> guardarPropina(Propina propina) async {
    await box.add({
      'fecha': propina.fecha.toIso8601String(),
      'montoTotal': propina.montoTotal,
      'montoTransbank': propina.montoTransbank,
      'montoCocina': propina.montoCocina,
      'montosPorGarzon': propina.montosPorGarzon,
    });
  }

  @override
  Future<List<Propina>> obtenerHistorial() async {
    final items = box.values.cast<Map>().toList();
    final propinas = <Propina>[];

    for (final item in items) {
      propinas.add(Propina(
        fecha: DateTime.parse(item['fecha']),
        montoTotal: item['montoTotal'],
        montoTransbank: item['montoTransbank'],
        montoCocina: item['montoCocina'],
        montosPorGarzon: Map<String, double>.from(item['montosPorGarzon']),
      ));
    }

    return propinas;
  }

  @override
  Future<void> eliminarPropina(int index) async {
    await box.deleteAt(index);
  }

  @override
  Future<String> generarCSV() async {
    final historial = await obtenerHistorial();
    final buffer = StringBuffer();
    buffer.writeln('Fecha,Monto Total,Transbank,Cocina,Garzones');

    for (final propina in historial) {
      final fecha = propina.fecha.toIso8601String();
      final total = propina.montoTotal;
      final transbank = propina.montoTransbank;
      final cocina = propina.montoCocina;
      final resumen = propina.montosPorGarzon.entries
          .map((e) => '${e.key}: \$${(e.value).toStringAsFixed(2)}')
          .join(' | ');

      buffer.writeln('$fecha,$total,$transbank,$cocina,"$resumen"');
    }

    return buffer.toString();
  }
}