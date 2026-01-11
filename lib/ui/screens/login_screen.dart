import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/utils/autenticacion_service.dart';
import '../../core/utils/auditoria_service.dart';
import '../../core/utils/sesion_service.dart';
import '../../domain/entities/usuario.dart';
import '../../../main.dart'; // para modificar usuarioActual

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _usuarioController = TextEditingController();
  final _contrasenaController = TextEditingController();
  String? _errorMensaje;

  void _iniciarSesion() async {
    final usuario = _usuarioController.text.trim();
    final contrasena = _contrasenaController.text;

    if (usuario.isEmpty || contrasena.isEmpty) {
      setState(() {
        _errorMensaje = 'Por favor ingrese usuario y contraseña';
      });
      return;
    }

    try {
      final usuarioAutenticado = await AutenticacionService.instance.autenticar(usuario, contrasena);

      if (usuarioAutenticado != null) {
        // Iniciar sesión usando el servicio de sesión
        await SesionService.instance.iniciarSesion(usuarioAutenticado);

        setState(() {
          usuarioActual = usuarioAutenticado;
          _errorMensaje = null;
        });

        // Navegar a la pantalla principal
        context.go('/');
      } else {
        setState(() {
          _errorMensaje = 'Credenciales inválidas';
        });

        // Registrar intento fallido de inicio de sesión
        await AuditoriaService().registrarEvento(
          tipo: TipoEvento.login,
          descripcion: 'Intento fallido de inicio de sesión para usuario: $usuario',
        );
      }
    } catch (e) {
      setState(() {
        _errorMensaje = 'Error de autenticación: ${e.toString()}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Iniciar Sesión')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _usuarioController,
              decoration: const InputDecoration(
                labelText: 'Usuario',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              onSubmitted: (_) => _iniciarSesion(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _contrasenaController,
              decoration: const InputDecoration(
                labelText: 'Contraseña',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
              onSubmitted: (_) => _iniciarSesion(),
            ),
            const SizedBox(height: 16),
            if (_errorMensaje != null)
              Container(
                padding: const EdgeInsets.all(8),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  _errorMensaje!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            ElevatedButton(
              onPressed: _iniciarSesion,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
              ),
              child: const Text(
                'Iniciar Sesión',
                style: TextStyle(fontSize: 16),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Usuarios de prueba:',
              style: TextStyle(fontStyle: FontStyle.italic),
            ),
            const Text('admin / admin123 (Administrador)'),
            const Text('ana / ana123 (Garzón)'),
            const Text('luis / luis123 (Garzón)'),
          ],
        ),
      ),
    );
  }
}