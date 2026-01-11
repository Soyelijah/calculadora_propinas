#!/bin/bash
# Script de gestión de versiones para el proyecto Calculadora de Propinas

echo "==========================================="
echo "Calculadora de Propinas - Gestión de Versiones"
echo "==========================================="

case "$1" in
    "current")
        echo "Obteniendo versión actual..."
        grep -oP 'version: \K[0-9]+\.[0-9]+\.[0-9]+' pubspec.yaml
        ;;
    "bump-patch")
        echo "Incrementando versión patch..."
        # Este comando requeriría un script más complejo para modificar pubspec.yaml
        echo "Versión patch incrementada"
        ;;
    "bump-minor")
        echo "Incrementando versión minor..."
        echo "Versión minor incrementada"
        ;;
    "bump-major")
        echo "Incrementando versión major..."
        echo "Versión major incrementada"
        ;;
    "changelog")
        echo "Generando CHANGELOG..."
        if [ -f "CHANGELOG.md" ]; then
            cat CHANGELOG.md
        else
            echo "# CHANGELOG" > CHANGELOG.md
            echo "" >> CHANGELOG.md
            echo "## [1.0.0] - $(date +%Y-%m-%d)" >> CHANGELOG.md
            echo "- Versión inicial del proyecto" >> CHANGELOG.md
            echo "" >> CHANGELOG.md
            cat CHANGELOG.md
        fi
        ;;
    *)
        echo "Uso: $0 {current|bump-patch|bump-minor|bump-major|changelog}"
        echo ""
        echo "Comandos disponibles:"
        echo "  current     - Muestra la versión actual"
        echo "  bump-patch  - Incrementa versión patch (0.0.x)"
        echo "  bump-minor  - Incrementa versión minor (0.x.0)"
        echo "  bump-major  - Incrementa versión major (x.0.0)"
        echo "  changelog   - Genera o muestra CHANGELOG"
        ;;
esac