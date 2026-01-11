import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_propinas/domain/entities/garzon.dart';
import 'package:calculadora_propinas/domain/usecases/gestionar_garzones_usecase.dart';
import 'package:calculadora_propinas/core/errors/exceptions.dart';

void main() {
  late GestionarGarzonesService gestionarGarzones;

  setUp(() {
    gestionarGarzones = GestionarGarzonesService();
  });

  group('GestionarGarzonesService - Validaciones', () {
    test('debería validar correctamente un garzón válido', () {
      final garzon = const Garzon(nombre: 'Ana', porcentaje: 50);
      final resultado = gestionarGarzones.validarGarzon(garzon);
      
      expect(resultado, true);
    });

    test('no debería validar un garzón con nombre vacío', () {
      final garzon = const Garzon(nombre: '', porcentaje: 50);
      final resultado = gestionarGarzones.validarGarzon(garzon);
      
      expect(resultado, false);
    });

    test('debería calcular correctamente el porcentaje total', () {
      final garzones = [
        const Garzon(nombre: 'Ana', porcentaje: 30),
        const Garzon(nombre: 'Luis', porcentaje: 70),
      ];
      
      final total = gestionarGarzones.calcularPorcentajeTotal(garzones);
      
      expect(total, 100.0);
    });

    test('debería detectar cuando el porcentaje total excede 100%', () {
      final garzones = [
        const Garzon(nombre: 'Ana', porcentaje: 60),
        const Garzon(nombre: 'Luis', porcentaje: 50),
      ];
      
      final valido = gestionarGarzones.verificarPorcentajeTotal(garzones);
      
      expect(valido, false);
    });

    test('debería aceptar cuando el porcentaje total es menor a 100%', () {
      final garzones = [
        const Garzon(nombre: 'Ana', porcentaje: 30),
        const Garzon(nombre: 'Luis', porcentaje: 40),
      ];
      
      final valido = gestionarGarzones.verificarPorcentajeTotal(garzones);
      
      expect(valido, true);
    });
  });

  group('GestionarGarzonesService - Operaciones CRUD', () {
    test('debería agregar un garzón válido a la lista', () {
      final garzonesIniciales = [
        const Garzon(nombre: 'Ana', porcentaje: 30),
      ];
      
      final nuevoGarzon = const Garzon(nombre: 'Luis', porcentaje: 40);
      final nuevosGarzones = gestionarGarzones.agregarGarzon(garzonesIniciales, nuevoGarzon);
      
      expect(nuevosGarzones.length, 2);
      expect(nuevosGarzones.last.nombre, 'Luis');
    });

    test('no debería agregar un garzón si excede el 100% total', () {
      final garzonesIniciales = [
        const Garzon(nombre: 'Ana', porcentaje: 70),
      ];
      
      final nuevoGarzon = const Garzon(nombre: 'Luis', porcentaje: 40); // Esto haría 110%
      
      expect(
        () => gestionarGarzones.agregarGarzon(garzonesIniciales, nuevoGarzon),
        throwsA(isA<PorcentajesInvalidosException>()),
      );
    });

    test('debería actualizar un garzón existente', () {
      final garzonesIniciales = [
        const Garzon(nombre: 'Ana', porcentaje: 30),
        const Garzon(nombre: 'Luis', porcentaje: 40),
      ];
      
      final garzonActualizado = const Garzon(nombre: 'Luis', porcentaje: 50);
      final nuevosGarzones = gestionarGarzones.actualizarGarzon(
        garzonesIniciales, 
        'Luis', 
        garzonActualizado
      );
      
      expect(nuevosGarzones.length, 2);
      expect(nuevosGarzones[1].porcentaje, 50);
    });

    test('debería actualizar un garzón sin exceder el 100% total', () {
      final garzonesIniciales = [
        const Garzon(nombre: 'Ana', porcentaje: 60),
        const Garzon(nombre: 'Luis', porcentaje: 30),
      ];
      
      final garzonActualizado = const Garzon(nombre: 'Ana', porcentaje: 70);
      
      final nuevosGarzones = gestionarGarzones.actualizarGarzon(
        garzonesIniciales, 
        'Ana', 
        garzonActualizado
      );
      
      expect(nuevosGarzones.length, 2);
      expect(nuevosGarzones.first.nombre, 'Ana');
      expect(nuevosGarzones.first.porcentaje, 70);
    });

    test('debería eliminar un garzón de la lista', () {
      final garzonesIniciales = [
        const Garzon(nombre: 'Ana', porcentaje: 30),
        const Garzon(nombre: 'Luis', porcentaje: 40),
      ];
      
      final nuevosGarzones = gestionarGarzones.eliminarGarzon(garzonesIniciales, 'Ana');
      
      expect(nuevosGarzones.length, 1);
      expect(nuevosGarzones.first.nombre, 'Luis');
    });
  });
}
