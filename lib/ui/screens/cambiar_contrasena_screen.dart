import 'package:flutter/material.dart';
import '../../core/utils/autenticacion_service.dart';

class CambiarContrasenaScreen extends StatefulWidget {
  const CambiarContrasenaScreen({super.key});

  @override
  State<CambiarContrasenaScreen> createState() => _CambiarContrasenaScreenState();
}

class _CambiarContrasenaScreenState extends State<CambiarContrasenaScreen> {
  final _usuarioController = TextEditingController();
  final _contrasenaActualController = TextEditingController();
  final _nuevaContrasenaController = TextEditingController();
  final _confirmarContrasenaController = TextEditingController();
  String? _errorMensaje;

  void _cambiarContrasena() async {
    final usuario = _usuarioController.text.trim();
    final contrasenaActual = _contrasenaActualController.text;
    final nuevaContrasena = _nuevaContrasenaController.text;
    final confirmarContrasena = _confirmarContrasenaController.text;

    // Validaciones
    if (usuario.isEmpty || contrasenaActual.isEmpty || nuevaContrasena.isEmpty || confirmarContrasena.isEmpty) {
      setState(() {
        _errorMensaje = 'Por favor complete todos los campos';
      });
      return;
    }

    if (nuevaContrasena.length < 6) {
      setState(() {
        _errorMensaje = 'La nueva contraseña debe tener al menos 6 caracteres';
      });
      return;
    }

    if (nuevaContrasena != confirmarContrasena) {
      setState(() {
        _errorMensaje = 'Las contraseñas nuevas no coinciden';
      });
      return;
    }

    try {
      final exito = await AutenticacionService.instance.cambiarContrasena(
        usuario,
        contrasenaActual,
        nuevaContrasena,
      );

      if (exito) {
        setState(() {
          _errorMensaje = 'Contraseña cambiada exitosamente';
        });
        
        // Limpiar campos
        _usuarioController.clear();
        _contrasenaActualController.clear();
        _nuevaContrasenaController.clear();
        _confirmarContrasenaController.clear();
      } else {
        setState(() {
          _errorMensaje = 'Error al cambiar la contraseña. Verifique sus credenciales.';
        });
      }
    } catch (e) {
      setState(() {
        _errorMensaje = 'Error: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cambiar Contraseña'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _usuarioController,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contrasenaActualController,
              decoration: const InputDecoration(
                labelText: 'Contraseña Actual',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nuevaContrasenaController,
              decoration: const InputDecoration(
                labelText: 'Nueva Contraseña',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _confirmarContrasenaController,
              decoration: const InputDecoration(
                labelText: 'Confirmar Nueva Contraseña',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock_outline),
              ),
              obscureText: true,
            ),
            const SizedBox(height: 16),
            if (_errorMensaje != null)
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: _errorMensaje!.contains('exitosamente') ? Colors.green[100] : Colors.red[100],
                  border: Border.all(
                    color: _errorMensaje!.contains('exitosamente') ? Colors.green : Colors.red,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _errorMensaje!,
                  style: TextStyle(
                    color: _errorMensaje!.contains('exitosamente') ? Colors.green : Colors.red,
                  ),
                ),
              ),
            ElevatedButton(
              onPressed: _cambiarContrasena,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text(
                'Cambiar Contraseña',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Instrucciones:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text('• Ingrese su nombre de usuario'),
                    Text('• Ingrese su contraseña actual'),
                    Text('• Ingrese la nueva contraseña (mínimo 6 caracteres)'),
                    Text('• Confirme la nueva contraseña'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}