import 'package:flutter/material.dart';
import 'package:calculadora_propinas/core/utils/sesion_service.dart';

class InfoSesionWidget extends StatelessWidget {
  const InfoSesionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: Stream.periodic(const Duration(seconds: 1)),
      builder: (context, snapshot) {
        final sesionService = SesionService.instance;
        if (sesionService.usuarioActual != null) {
          return Card(
            color: Colors.blue[50],
            child: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Sesión activa: ${sesionService.usuarioActual!.nombre}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Rol: ${sesionService.usuarioActual!.rol.name}',
                    style: const TextStyle(
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tiempo restante: ${_formatDuration(sesionService.tiempoRestanteSesion)}',
                    style: const TextStyle(
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else {
          return Card(
            color: Colors.grey[100],
            child: Padding(
              padding: EdgeInsets.all(12.0),
              child: Text(
                'No hay sesión activa',
                style: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          );
        }
      },
    );
  }

  String _formatDuration(Duration duration) {
    if (duration.inSeconds <= 0) {
      return 'Sesión expirada';
    }
    
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds.remainder(60);
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')} min';
  }
}