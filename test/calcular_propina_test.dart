import 'package:flutter_test/flutter_test.dart';
import 'package:calculadora_propinas/domain/entities/garzon.dart';
import 'package:calculadora_propinas/domain/entities/propina.dart';
import 'package:calculadora_propinas/domain/usecases/calcular_propina_usecase.dart';
import 'package:calculadora_propinas/core/errors/exceptions.dart';

void main() {
  late CalculadoraPropinaService calculadora;

  setUp(() {
    calculadora = CalculadoraPropinaService();
  });

  group('CalculadoraPropinaService - Cálculos Correctos', () {
    test('debería calcular correctamente una propina simple', () {
      final propina = calculadora.calcular(
        montoTotal: 100000,
        porcentajeTransbank: 3.5,
        porcentajeCocina: 10,
        porcentajesGarzones: {'Ana': 30, 'Luis': 56.5},
      );

      // Verificar que la propina sea válida
      expect(propina.isValid, true);
      expect(propina.isConsistent, true);

      // Verificar montos calculados
      expect(propina.montoTotal, 100000);
      expect(propina.montoTransbank, closeTo(3500, 0.01)); // 3.5% de 100000
      expect(propina.montoCocina, closeTo(9650, 0.01)); // 10% del subtotal (96500)
    });

    test('debería distribuir propinas entre garzones proporcionalmente', () {
      final propina = calculadora.calcular(
        montoTotal: 100000,
        porcentajeTransbank: 0,
        porcentajeCocina: 0,
        porcentajesGarzones: {'Ana': 25, 'Luis': 75},
      );

      // Ana debería recibir 25% del total
      expect(propina.montosPorGarzon['Ana'], closeTo(25000, 0.01));
      // Luis debería recibir 75% del total
      expect(propina.montosPorGarzon['Luis'], closeTo(75000, 0.01));
    });

    test('debería manejar correctamente un solo garzón', () {
      final propina = calculadora.calcular(
        montoTotal: 50000,
        porcentajeTransbank: 5,
        porcentajeCocina: 10,
        porcentajesGarzones: {'Carlos': 85},
      );

      expect(propina.montoTotal, 50000);
      expect(propina.montoTransbank, closeTo(2500, 0.01)); // 5% de 50000
      expect(propina.montoCocina, closeTo(4750, 0.01)); // 10% de 47500 (subtotal)
      expect(propina.montosPorGarzon['Carlos'], closeTo(42750, 0.01)); // Resto para Carlos
    });
  });

  group('CalculadoraPropinaService - Validaciones', () {
    test('debería lanzar excepción si la suma de porcentajes excede 100%', () {
      expect(
        () => calculadora.calcular(
          montoTotal: 100000,
          porcentajeTransbank: 3.5,
          porcentajeCocina: 10,
          porcentajesGarzones: {'Ana': 50, 'Luis': 50, 'Pedro': 10}, // Suma 113.5%
        ),
        throwsA(isA<PorcentajesInvalidosException>()),
      );
    });

    test('debería lanzar excepción si se ingresan valores negativos', () {
      expect(
        () => calculadora.calcular(
          montoTotal: -100000,
          porcentajeTransbank: 3.5,
          porcentajeCocina: 10,
          porcentajesGarzones: {'Ana': 30, 'Luis': 70},
        ),
        throwsA(isA<ValoresNegativosException>()),
      );

      expect(
        () => calculadora.calcular(
          montoTotal: 100000,
          porcentajeTransbank: -3.5,
          porcentajeCocina: 10,
          porcentajesGarzones: {'Ana': 30, 'Luis': 70},
        ),
        throwsA(isA<ValoresNegativosException>()),
      );
    });

    test('debería lanzar excepción si no hay garzones', () {
      expect(
        () => calculadora.calcular(
          montoTotal: 100000,
          porcentajeTransbank: 3.5,
          porcentajeCocina: 10,
          porcentajesGarzones: {},
        ),
        throwsA(isA<SinGarzonesException>()),
      );
    });

    test('debería lanzar excepción si un garzón tiene porcentaje negativo', () {
      expect(
        () => calculadora.calcular(
          montoTotal: 100000,
          porcentajeTransbank: 3.5,
          porcentajeCocina: 10,
          porcentajesGarzones: {'Ana': -10, 'Luis': 80},
        ),
        throwsA(isA<ValoresNegativosException>()),
      );
    });

    test('debería lanzar excepción si un garzón tiene porcentaje mayor a 100', () {
      expect(
        () => calculadora.calcular(
          montoTotal: 100000,
          porcentajeTransbank: 3.5,
          porcentajeCocina: 10,
          porcentajesGarzones: {'Ana': 110, 'Luis': 20},
        ),
        throwsA(isA<PorcentajeInvalidoException>()),
      );
    });
  });

  group('Entidad Propina - Validaciones', () {
    test('una propina válida debería pasar la validación', () {
      final propina = Propina(
        fecha: DateTime.now(),
        montoTotal: 100000,
        montoTransbank: 3500,
        montoCocina: 9650,
        montosPorGarzon: {'Ana': 26850, 'Luis': 63150},
      );

      expect(propina.isValid, true);
    });

    test('una propina con montos negativos no debería ser válida', () {
      final propina = Propina(
        fecha: DateTime.now(),
        montoTotal: 100000,
        montoTransbank: -3500, // Negativo
        montoCocina: 9650,
        montosPorGarzon: {'Ana': 26850, 'Luis': 63150},
      );

      expect(propina.isValid, false);
    });
  });
}
