import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/propina.dart';
import '../../services/database_service.dart';
import '../widgets/estadisticas_chart.dart';

class EstadisticasScreen extends ConsumerWidget {
  const EstadisticasScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Estadísticas de Propinas'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: FutureBuilder<List<Propina>>(
        future: DatabaseService().obtenerHistorial(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Error al cargar las estadísticas'));
          }

          final propinas = snapshot.data!;

          if (propinas.isEmpty) {
            return const Center(
              child: Text(
                'No hay datos suficientes para mostrar estadísticas',
                textAlign: TextAlign.center,
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Gráfico de distribución
                  EstadisticasChart(propinas: propinas),

                  const SizedBox(height: 24),

                  const Text(
                    'Resumen por Garzón',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Lista de garzones con sus totales
                  ..._crearListaGarzones(propinas),

                  const SizedBox(height: 24),

                  // Totales generales
                  _crearResumenGeneral(propinas),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  List<Widget> _crearListaGarzones(List<Propina> propinas) {
    // Calcular totales por garzón
    final totalesGarzones = <String, double>{};

    for (final propina in propinas) {
      for (final entry in propina.montosPorGarzon.entries) {
        totalesGarzones[entry.key] = (totalesGarzones[entry.key] ?? 0) + entry.value;
      }
    }

    return totalesGarzones.entries
        .map((entry) => Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(entry.key),
                trailing: Text(
                  '\$${entry.value.toStringAsFixed(0)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ))
        .toList();
  }

  Widget _crearResumenGeneral(List<Propina> propinas) {
    double totalGeneral = 0;
    double totalTransbank = 0;
    double totalCocina = 0;

    for (final propina in propinas) {
      totalGeneral += propina.montoTotal;
      totalTransbank += propina.montoTransbank;
      totalCocina += propina.montoCocina;
    }

    return Card(
      color: Colors.grey[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Resumen General',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _crearFilaResumen('Total Propinas:', '\$${totalGeneral.toStringAsFixed(0)}'),
            _crearFilaResumen('Total Transbank:', '\$${totalTransbank.toStringAsFixed(0)}'),
            _crearFilaResumen('Total Cocina:', '\$${totalCocina.toStringAsFixed(0)}'),
            _crearFilaResumen(
              'Total Garzones:',
              '\$${(totalGeneral - totalTransbank - totalCocina).toStringAsFixed(0)}'
            ),
            _crearFilaResumen('Número de Cálculos:', '${propinas.length}'),
          ],
        ),
      ),
    );
  }

  Widget _crearFilaResumen(String etiqueta, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(etiqueta),
          Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}