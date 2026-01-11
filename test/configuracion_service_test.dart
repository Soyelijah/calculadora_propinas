import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calculadora_propinas/core/utils/configuracion_service.dart';

void main() {
  group('ConfiguracionService - Pruebas Unitarias', () {
    setUp(() {
      // Inicializar SharedPreferences con valores simulados
      SharedPreferences.setMockInitialValues({});
    });

    test('debería inicializar correctamente', () async {
      final config = ConfiguracionService.instance;
      await config.init();
      
      // Verificar que se pueda acceder a los valores predeterminados
      expect(config.getPorcentajeTransbank(), 3.5);
      expect(config.getPorcentajeCocina(), 10.0);
      expect(config.getUltimoUsuario(), '');
      expect(config.getModoOscuro(), false);
    });

    test('debería guardar y recuperar porcentaje de Transbank', () async {
      final config = ConfiguracionService.instance;
      await config.init();
      
      await config.setPorcentajeTransbank(5.0);
      final valorGuardado = config.getPorcentajeTransbank();
      
      expect(valorGuardado, 5.0);
    });

    test('debería guardar y recuperar porcentaje de Cocina', () async {
      final config = ConfiguracionService.instance;
      await config.init();
      
      await config.setPorcentajeCocina(15.0);
      final valorGuardado = config.getPorcentajeCocina();
      
      expect(valorGuardado, 15.0);
    });

    test('debería guardar y recuperar nombre de usuario', () async {
      final config = ConfiguracionService.instance;
      await config.init();
      
      await config.setUltimoUsuario('Juan');
      final valorGuardado = config.getUltimoUsuario();
      
      expect(valorGuardado, 'Juan');
    });

    test('debería guardar y recuperar modo oscuro', () async {
      final config = ConfiguracionService.instance;
      await config.init();
      
      await config.setModoOscuro(true);
      final valorGuardado = config.getModoOscuro();
      
      expect(valorGuardado, true);
    });

    test('debería restaurar valores predeterminados', () async {
      final config = ConfiguracionService.instance;
      await config.init();
      
      // Cambiar algunos valores
      await config.setPorcentajeTransbank(7.0);
      await config.setPorcentajeCocina(20.0);
      
      // Restaurar valores predeterminados
      await config.restaurarValoresPredeterminados();
      
      // Verificar que se hayan restaurado
      expect(config.getPorcentajeTransbank(), 3.5);
      expect(config.getPorcentajeCocina(), 10.0);
    });
  });
}