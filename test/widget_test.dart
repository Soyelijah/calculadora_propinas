import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calculadora_propinas/main.dart' as main_app;
import 'package:calculadora_propinas/models/usuario.dart';
import 'package:calculadora_propinas/core/utils/configuracion_service.dart';

void main() {
  setUp(() async {
    // PRIMERO: Mock ANTES de init
    SharedPreferences.setMockInitialValues({});

    // Inicializar usuarioActual ANTES de servicios
    main_app.usuarioActual = const Usuario(
      nombre: 'Usuario Test',
      rol: RolUsuario.admin,
    );

    // SEGUNDO: Init DESPUÉS de mock
    await ConfiguracionService.instance.init();
  });

  testWidgets('App loads smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: main_app.CalculadoraApp()));

    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
