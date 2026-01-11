import 'package:flutter/material.dart';

class GarzonDetailScreen extends StatelessWidget {
  final String nombre;

  const GarzonDetailScreen({super.key, required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Detalle de $nombre')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Historial de propinas para $nombre',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 16),
            const Text('Aquí se mostrará el historial guardado.'),
            const SizedBox(height: 8),
            const Text('Conectaremos Hive en el siguiente paso.'),
          ],
        ),
      ),
    );
  }
}