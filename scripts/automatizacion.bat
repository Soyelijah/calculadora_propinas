#!/bin/bash
# Script de automatización para el proyecto Calculadora de Propinas

echo "==========================================="
echo "Calculadora de Propinas - Scripts de Automatización"
echo "==========================================="

case "$1" in
    "setup")
        echo "Configurando el entorno de desarrollo..."
        flutter pub get
        echo "✅ Dependencias instaladas"
        ;;
    "clean")
        echo "Limpiando el proyecto..."
        flutter clean
        echo "✅ Proyecto limpio"
        ;;
    "test")
        echo "Ejecutando pruebas..."
        flutter test
        echo "✅ Pruebas ejecutadas"
        ;;
    "analyze")
        echo "Analizando el código..."
        flutter analyze
        echo "✅ Análisis completado"
        ;;
    "build")
        echo "Construyendo la aplicación..."
        flutter build apk --debug
        echo "✅ Aplicación construida"
        ;;
    "run")
        echo "Ejecutando la aplicación..."
        flutter run
        echo "✅ Aplicación ejecutada"
        ;;
    "docs")
        echo "Generando documentación..."
        dart doc .
        echo "✅ Documentación generada"
        ;;
    "format")
        echo "Formateando el código..."
        dart format lib/
        echo "✅ Código formateado"
        ;;
    "fix")
        echo "Corrigiendo problemas de estilo..."
        dart fix --apply lib/
        echo "✅ Problemas de estilo corregidos"
        ;;
    *)
        echo "Uso: $0 {setup|clean|test|analyze|build|run|docs|format|fix}"
        echo ""
        echo "Comandos disponibles:"
        echo "  setup    - Configura el entorno de desarrollo"
        echo "  clean    - Limpia el proyecto"
        echo "  test     - Ejecuta las pruebas"
        echo "  analyze  - Analiza el código"
        echo "  build    - Construye la aplicación"
        echo "  run      - Ejecuta la aplicación"
        echo "  docs     - Genera documentación"
        echo "  format   - Formatea el código"
        echo "  fix      - Corrige problemas de estilo"
        ;;
esac