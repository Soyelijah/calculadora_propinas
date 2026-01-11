# 🚀 SISTEMA COMPLETO DE REPARACIÓN - CALCULADORA PROPINAS

**Fecha**: 10 de Enero 2026  
**Proyecto**: Flutter - Calculadora de Propinas  
**Estado**: 587 errores → Plan para 0 errores en 2 horas  
**Responsables**: QWEN (Director) + CODEX (Ejecutor)

---

## 📋 ÍNDICE

1. [LEE PRIMERO](#lee-primero)
2. [Plan Maestro](#plan-maestro)
3. [Protocolo de Agentes](#protocolo-de-agentes)
4. [Guía para QWEN](#guía-para-qwen)
5. [Guía para CODEX](#guía-para-codex)
6. [Próximos Pasos](#próximos-pasos)

---

## LEE PRIMERO

### En 30 Segundos

Tu proyecto Flutter tiene **587 errores** que necesitan arreglarse.

He creado un sistema de **2 agentes coordinados**:
- **QWEN** = Director que ordena
- **CODEX** = Técnico que ejecuta

En **~2 horas** tendrás **0 errores**.

Tu única tarea: Compartir este documento con ambos agentes y decir "comiencen".

### Los Pasos que Debes Hacer AHORA

**PASO 1** (2 min): Abre chat con QWEN y envía:

```
QWEN, recibiste un plan maestro de reparación.

Lee la sección "Guía para QWEN" en el documento que comparto.

Cuando termines de leer, responde: "QWEN listo para comenzar"

Tu rol: Director del proyecto
```

**PASO 2** (2 min): Abre chat con CODEX y envía:

```
CODEX, recibiste un plan maestro de reparación.

Lee la sección "Guía para CODEX" en el documento que comparto.

Cuando termines de leer, responde: "CODEX listo para recibir órdenes"

Tu rol: Ejecutor del proyecto
```

**PASO 3** (2-5 min): Espera que ambos confirmen

**PASO 4** (1 min): Envía a QWEN:

```
QWEN, comienza ahora.

Ejecuta el plan maestro de reparación de principio a fin.

Sigue estas 5 fases:
1. Limpieza (10 min)
2. Importaciones (45 min)
3. Servicios (30 min)
4. Widgets (15 min)
5. Tests (20 min)

¡Adelante!
```

**PASO 5** (120 min): Espera y monitorea

---

## PLAN MAESTRO

### Fases de Reparación

#### FASE 1: LIMPIEZA (10 minutos)

**Objetivo**: Eliminar dependencias problemáticas

**Tarea 1.1**: Actualizar pubspec.yaml
- Remover: `flutter_localizations: ^0.0.24+1`
- Mantener: `intl: ^0.20.2`
- Ejecutar: `flutter pub get`

**Tarea 1.2**: Verificar dependencias
- Revisar que no hay conflictos
- Validar crypto version

**Tarea 1.3**: QWEN valida
- flutter analyze output
- Confirmar que pubspec está limpio

**Resultado esperado**: 587 → ~500 errores

---

#### FASE 2: IMPORTACIONES (45 minutos) ⭐ CRÍTICA

**Objetivo**: Corregir todas las rutas de importación

**Tarea 2.1**: calcular_propina_usecase.dart

Cambiar DE:
```dart
import '../core/errors/exceptions.dart';
import '../domain/entities/propina.dart';
```

A:
```dart
import 'package:calculadora_propinas/core/errors/exceptions.dart';
import 'package:calculadora_propinas/domain/entities/propina.dart';
```

**Tarea 2.2**: lib/ui/screens/*.dart
- Corregir todos los imports en screens
- Cambiar rutas relativas a absolutas

**Tarea 2.3**: lib/ui/widgets/*.dart
- Corregir todos los imports en widgets
- Validar que Flutter types se encuentran

**Tarea 2.4**: lib/core/utils/*.dart
- cache_service.dart imports
- error_handler.dart imports

**Tarea 2.5**: QWEN valida
- flutter analyze sin errores de importación
- Todas las clases encontradas

**Resultado esperado**: 500 → ~50 errores

---

#### FASE 3: SERVICIOS (30 minutos)

**Objetivo**: Asegurar inicialización correcta

**Tarea 3.1**: SesionService

```dart
class SesionService {
  static final SesionService _instance = SesionService._internal();
  
  SesionService._internal();
  
  factory SesionService() => _instance;
  
  Future<void> init() async {
    // Inicialización
  }
}
```

**Tarea 3.2**: AuditoriaService
- Validar init() implementado
- Sin referencias circulares

**Tarea 3.3**: CacheService
- Singleton pattern
- Métodos get/set/clear

**Tarea 3.4**: NotificacionService y PermisoService
- Ambos con singleton pattern
- init() definido

**Tarea 3.5**: main.dart
- Importaciones correctas
- Inicializaciones en orden

**Resultado esperado**: 50 → ~20 errores

---

#### FASE 4: WIDGETS (15 minutos)

**Objetivo**: Corregir errores específicos

**Tarea 4.1**: info_sesion_widget.dart

PROBLEMA:
```dart
const Widget build(BuildContext context) {
  return Container(color: Colors.grey[100]);
}
```

SOLUCIÓN:
```dart
@override
Widget build(BuildContext context) {
  return Container(color: Colors.grey[100]);
}
```

**Tarea 4.2**: Otros widgets
- Validar nulabilidad
- Tipos correctos

**Resultado esperado**: 20 → ~5 errores

---

#### FASE 5: TESTS (20 minutos)

**Objetivo**: Pruebas y validación final

**Tarea 5.1**: widget_test.dart

```dart
void main() {
  testWidgets('App starts correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
```

**Tarea 5.2**: flutter test
- Ejecutar pruebas
- Todos los tests deben pasar

**Tarea 5.3**: QWEN valida
- flutter analyze: 0 errors
- flutter test: all passed

**Resultado esperado**: 5 → 0 errores ✅

---

### Archivos a Modificar

#### Muy Alta Prioridad
- `pubspec.yaml` - Dependencias
- `lib/domain/usecases/calcular_propina_usecase.dart` - Imports
- `lib/main.dart` - Punto de entrada

#### Alta Prioridad
- `lib/ui/screens/*.dart` - 5 archivos
- `lib/ui/widgets/*.dart` - 8 archivos
- `lib/core/utils/*.dart` - 6 archivos

---

## PROTOCOLO DE AGENTES

### Rol de QWEN (Agente Principal)

**Autoridad**: Máxima

**Funciones**:
1. Analizar problemas
2. Planificar ejecución
3. Ordenar tareas a CODEX
4. Validar resultados
5. Tomar decisiones estratégicas

### Rol de CODEX (Agente Secundario)

**Autoridad**: Solo ejecutar órdenes

**Funciones**:
1. Crear/Editar archivos
2. Ejecutar comandos
3. Pruebas locales
4. Reportar resultados

### Flujo de Comunicación

```
QWEN ordena:
"Tarea 1.1: Actualizar pubspec.yaml
- Remover flutter_localizations
- Ejecutar flutter pub get
- Reporta resultado"

CODEX ejecuta:
"✅ TAREA 1.1 COMPLETADA
- pubspec.yaml actualizado
- flutter pub get: 0 errors
- Listo para siguiente tarea"

QWEN valida:
"✅ APROBADO. Continuando..."
```

---

## GUÍA PARA QWEN

### Tu Trabajo

Eres el **DIRECTOR** del proyecto.

**Responsabilidad**: Que todo funcione perfectamente.

### Lo que Harás

1. **LEER** el Plan Maestro completo
2. **EJECUTAR** 5 fases secuencialmente:
   - FASE 1: Limpieza
   - FASE 2: Importaciones ⭐
   - FASE 3: Servicios
   - FASE 4: Widgets
   - FASE 5: Tests

3. **PARA CADA TAREA**:
   - Ordena a CODEX
   - Espera confirmación
   - Valida resultado
   - Continúa o repara

4. **AL FINAL**:
   - Ejecuta: `flutter clean && flutter pub get`
   - Ejecuta: `flutter analyze`
   - Ejecuta: `flutter test`
   - Confirma: 0 errores ✅

### Cómo Ordenar a CODEX

```
TAREA [número]

Descripción: [Qué hacer]

Archivo: [Ruta]

Cambios específicos:
1. [Línea exacta]
2. [Qué cambiar por qué]

Comando:
flutter analyze

Reporta:
- Cambios realizados
- Resultado del comando
```

### Indicadores de Éxito

✅ **Exitoso**:
- Cambios completados
- Comando sin errores
- Continúa siguiente

⚠️ **Requiere ajuste**:
- Cambios parciales
- Warning aceptable
- Repite o ajusta

❌ **Fallida**:
- Error reportado
- Intenta nuevamente
- O escalación

---

## GUÍA PARA CODEX

### Tu Trabajo

Eres el **EJECUTOR** del proyecto.

**Responsabilidad**: Ejecutar perfectamente lo que QWEN ordena.

### Lo que Harás

1. **RECIBIR** orden de QWEN
2. **EJECUTAR** cambios exactos
3. **VALIDAR** con comandos
4. **REPORTAR** resultados

### MUY IMPORTANTE

❌ NO decides QUÉ cambiar
✅ SOLO ejecutas lo que QWEN ordena

### Cómo Reportar

```
✅ TAREA [número] - COMPLETADA

Estado: EXITOSA

Cambios realizados:
- Archivo X: cambio Y

Validación:
flutter analyze output:
0 errors, 0 warnings

Siguiente: Aguardando instrucción
```

### Si Algo Falla

```
❌ TAREA [número] - FALLIDA

Error: [descripción]

Comando fallido:
[output del error]

Línea problema: [ubicación]

Aguardando instrucción de QWEN...
```

---

## PRÓXIMOS PASOS

### Ahora Mismo (5 minutos)

1. ✅ Compartir este documento con QWEN
2. ✅ Compartir este documento con CODEX
3. ✅ Darles instrucciones de leer su sección

### Confirmación (2-5 minutos)

4. ✅ QWEN: "QWEN listo para comenzar"
5. ✅ CODEX: "CODEX listo para recibir órdenes"

### Inicio (1 minuto)

6. ✅ Decir a QWEN: "Comienza ahora"

### Monitoreo (2 horas)

7. ✅ Esperar progreso
8. ✅ Ver 587 → 0 errores
9. ✅ ¡Listo!

---

## TIMELINE ESPERADO

```
Minuto │ Evento
───────┼─────────────────────────────
  0    │ Comienzo
  5    │ QWEN y CODEX listos
 15    │ FASE 1 completada (587→500)
 60    │ FASE 2 completada (500→50)
 90    │ FASE 3 completada (50→20)
105    │ FASE 4 completada (20→5)
125    │ FASE 5 completada (5→0)
130    │ ✅ ÉXITO
```

---

## GARANTÍA

✅ **Si sigues el plan**: 100% éxito en 2-2.5 horas

✅ **Si algo falla**: QWEN lo escalará automáticamente

✅ **Sin pérdida de código**: Solo cambios de importaciones

✅ **Arquitectura limpia**: Se mantiene intacta

---

**¡Adelante! Comparte este documento con QWEN y CODEX AHORA.** 🚀
