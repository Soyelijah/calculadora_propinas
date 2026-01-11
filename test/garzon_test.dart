import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_propinas/domain/entities/garzon.dart';

void main() {
  group('Entidad Garzon - Validaciones', () {
    test('un garzón con nombre y porcentaje válidos debería ser válido', () {
      final garzon = const Garzon(nombre: 'Ana', porcentaje: 50);
      
      expect(garzon.isValid, true);
      expect(garzon.esPorcentajeValido, true);
    });
    
    test('un garzón con nombre vacío no debería ser válido', () {
      final garzon = const Garzon(nombre: '', porcentaje: 50);
      
      expect(garzon.isValid, false);
    });
    
    test('un garzón con porcentaje negativo no debería ser válido', () {
      final garzon = const Garzon(nombre: 'Ana', porcentaje: -10);
      
      expect(garzon.isValid, false);
      expect(garzon.esPorcentajeValido, false);
    });
    
    test('un garzón con porcentaje mayor a 100 no debería ser válido', () {
      final garzon = const Garzon(nombre: 'Ana', porcentaje: 150);
      
      expect(garzon.isValid, false);
      expect(garzon.esPorcentajeValido, false);
    });
    
    test('un garzón con porcentaje igual a 0 debería ser válido', () {
      final garzon = const Garzon(nombre: 'Ana', porcentaje: 0);
      
      expect(garzon.isValid, true);
      expect(garzon.esPorcentajeValido, true);
    });
    
    test('un garzón con porcentaje igual a 100 debería ser válido', () {
      final garzon = const Garzon(nombre: 'Ana', porcentaje: 100);
      
      expect(garzon.isValid, true);
      expect(garzon.esPorcentajeValido, true);
    });
    
    test('el método copyWith debería funcionar correctamente', () {
      final garzonOriginal = const Garzon(nombre: 'Ana', porcentaje: 50);
      final garzonCopiado = garzonOriginal.copyWith(nombre: 'María', porcentaje: 75);
      
      expect(garzonCopiado.nombre, 'María');
      expect(garzonCopiado.porcentaje, 75);
    });
  });
}