import 'package:flutter/material.dart';

class GarzonCard extends StatelessWidget {
  final String nombre;
  final double porcentaje;
  final double? monto;

  const GarzonCard({
    super.key,
    required this.nombre,
    required this.porcentaje,
    this.monto,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        leading: const Icon(Icons.person),
        title: Text(nombre),
        subtitle: Text('Porcentaje: ${porcentaje.toStringAsFixed(1)}%'),
        trailing: monto != null
            ? Text('\$${monto!.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold))
            : null,
      ),
    );
  }
}