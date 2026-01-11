import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:calculadora_propinas/models/usuario.dart';
import 'package:calculadora_propinas/services/database_service.dart';
import 'package:calculadora_propinas/ui/screens/home_screen.dart';
import 'package:calculadora_propinas/ui/screens/garzon_detail_screen.dart';
import 'package:calculadora_propinas/ui/screens/historial_screen.dart';
import 'package:calculadora_propinas/ui/screens/estadisticas_screen.dart';
import 'package:calculadora_propinas/ui/screens/login_screen.dart';
import 'package:calculadora_propinas/ui/screens/gestionar_garzones_screen.dart';
import 'package:calculadora_propinas/ui/screens/configuracion_screen.dart';
import 'package:calculadora_propinas/ui/screens/backup_screen.dart';
import 'package:calculadora_propinas/ui/screens/cambiar_contrasena_screen.dart';

// 👤 Usuario actual (mutable)
late Usuario usuarioActual;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  final box = await Hive.openBox('historial');
  await DatabaseService.init(box);

  // Valor inicial vacío (se asigna en login)
  usuarioActual = Usuario(nombre: '', rol: RolUsuario.garzon);

  runApp(const ProviderScope(child: CalculadoraApp()));
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
    GoRoute(path: '/garzon/:nombre', builder: (context, state) {
      final nombre = state.pathParameters['nombre']!;
      return GarzonDetailScreen(nombre: nombre);
    }),
    GoRoute(path: '/historial', builder: (context, state) => const HistorialScreen()),
    GoRoute(path: '/estadisticas', builder: (context, state) => const EstadisticasScreen()),
    GoRoute(path: '/gestionar-garzones', builder: (context, state) => const GestionarGarzonesScreen()),
    GoRoute(path: '/configuracion', builder: (context, state) => const ConfiguracionScreen()),
    GoRoute(path: '/backup', builder: (context, state) => const BackupScreen()),
    GoRoute(path: '/cambiar-contrasena', builder: (context, state) => const CambiarContrasenaScreen()),
  ],
);

class CalculadoraApp extends StatelessWidget {
  const CalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Calculadora de Propinas',
      theme: ThemeData(useMaterial3: true, fontFamily: 'Roboto'),
      routerConfig: _router,
    );
  }
}