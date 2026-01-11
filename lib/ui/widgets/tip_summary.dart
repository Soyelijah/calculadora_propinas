import 'package:flutter/material.dart';
import '../../domain/entities/propina.dart';

class TipSummary extends StatelessWidget {
  final Propina propina;
  
  const TipSummary({super.key, required this.propina});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Resumen de Propina',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${propina.fecha.day}/${propina.fecha.month}/${propina.fecha.year}',
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSummaryRow('Monto Total:', '\$${propina.montoTotal.toStringAsFixed(0)}'),
            _buildSummaryRow('Transbank:', '\$${propina.montoTransbank.toStringAsFixed(0)}'),
            _buildSummaryRow('Cocina:', '\$${propina.montoCocina.toStringAsFixed(0)}'),
            const Divider(height: 24),
            const Text(
              'Distribución por Garzón:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            ...propina.montosPorGarzon.entries.map((entry) {
              return _buildSummaryRow(
                entry.key,
                '\$${entry.value.toStringAsFixed(0)}',
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}