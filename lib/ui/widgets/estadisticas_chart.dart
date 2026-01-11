import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../domain/entities/propina.dart';

class EstadisticasChart extends StatelessWidget {
  final List<Propina> propinas;
  
  const EstadisticasChart({super.key, required this.propinas});

  @override
  Widget build(BuildContext context) {
    if (propinas.isEmpty) {
      return const Center(
        child: Text('No hay datos suficientes para mostrar estadísticas'),
      );
    }

    // Calcular totales por categoría
    double totalTransbank = 0;
    double totalCocina = 0;
    final totalesGarzones = <String, double>{};

    for (final propina in propinas) {
      totalTransbank += propina.montoTransbank;
      totalCocina += propina.montoCocina;
      
      for (final entry in propina.montosPorGarzon.entries) {
        totalesGarzones[entry.key] = (totalesGarzones[entry.key] ?? 0) + entry.value;
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Distribución Total de Propinas',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        
        // Gráfico circular
        AspectRatio(
          aspectRatio: 1.0,
          child: PieChart(
            PieChartData(
              sections: _crearSeccionesGrafico(totalTransbank, totalCocina, totalesGarzones),
              centerSpaceRadius: 40,
              sectionsSpace: 2,
            ),
          ),
        ),
        
        const SizedBox(height: 16),
        
        // Leyenda
        Wrap(
          spacing: 8,
          children: [
            _crearItemLeyenda('Transbank', Colors.blue),
            _crearItemLeyenda('Cocina', Colors.green),
            ...totalesGarzones.keys.map((nombre) => 
              _crearItemLeyenda(nombre, _getColorParaGarzon(nombre))
            ),
          ],
        ),
      ],
    );
  }

  List<PieChartSectionData> _crearSeccionesGrafico(
    double totalTransbank, 
    double totalCocina, 
    Map<String, double> totalesGarzones
  ) {
    final sections = <PieChartSectionData>[];
    var index = 0;
    
    // Sección para Transbank
    if (totalTransbank > 0) {
      sections.add(
        PieChartSectionData(
          color: Colors.blue,
          value: totalTransbank,
          title: '${totalTransbank.toStringAsFixed(0)}',
          radius: 80,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
      index++;
    }
    
    // Sección para Cocina
    if (totalCocina > 0) {
      sections.add(
        PieChartSectionData(
          color: Colors.green,
          value: totalCocina,
          title: '${totalCocina.toStringAsFixed(0)}',
          radius: 80,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
      index++;
    }
    
    // Secciones para garzones
    for (final entry in totalesGarzones.entries) {
      if (entry.value > 0) {
        sections.add(
          PieChartSectionData(
            color: _getColorParaGarzon(entry.key),
            value: entry.value,
            title: '${entry.value.toStringAsFixed(0)}',
            radius: 80,
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
        index++;
      }
    }
    
    return sections;
  }

  Widget _crearItemLeyenda(String titulo, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Text(titulo, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  Color _getColorParaGarzon(String nombre) {
    // Generar un color basado en el hash del nombre para consistencia
    final hash = nombre.hashCode;
    final r = (hash >> 16) % 256;
    final g = (hash >> 8) % 256;
    final b = hash % 256;
    return Color.fromARGB(255, r, g, b);
  }
}