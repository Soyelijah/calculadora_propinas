#!/bin/bash
# Script de pruebas automatizadas para el proyecto Calculadora de Propinas

echo "==========================================="
echo "Calculadora de Propinas - Suite de Pruebas"
echo "==========================================="

case "$1" in
    "unit")
        echo "Ejecutando pruebas unitarias..."
        flutter test test/calculador_propina_test.dart
        flutter test test/garzon_test.dart
        flutter test test/gestionar_garzones_test.dart
        flutter test test/configuracion_service_test.dart
        echo "✅ Pruebas unitarias completadas"
        ;;
    "integration")
        echo "Ejecutando pruebas de integración..."
        # Aquí se agregarían pruebas de integración cuando se implementen
        echo "⚠️  Pruebas de integración aún no implementadas"
        ;;
    "coverage")
        echo "Generando reporte de cobertura..."
        flutter test --coverage
        echo "✅ Reporte de cobertura generado"
        ;;
    "all")
        echo "Ejecutando todas las pruebas..."
        flutter test
        echo "✅ Todas las pruebas completadas"
        ;;
    *)
        echo "Uso: $0 {unit|integration|coverage|all}"
        echo ""
        echo "Comandos disponibles:"
        echo "  unit        - Ejecuta pruebas unitarias"
        echo "  integration - Ejecuta pruebas de integración"
        echo "  coverage    - Genera reporte de cobertura"
        echo "  all         - Ejecuta todas las pruebas"
        ;;
esac