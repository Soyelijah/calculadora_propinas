# Documentación del Código - Calculadora de Propinas

## Introducción

Este documento proporciona una guía detallada sobre la estructura y funcionamiento del código de la aplicación "Calculadora de Propinas". La aplicación sigue principios de Clean Architecture y está desarrollada en Flutter con Dart.

## Estructura del Proyecto

### Domain Layer
Contiene la lógica de negocio y entidades del dominio:

#### Entidades
- `propina.dart`: Representa una propina con validaciones
  - Campos: fecha, montoTotal, montoTransbank, montoCocina, montosPorGarzon
  - Métodos: isValid, isConsistent, copyWith

- `usuario.dart`: Representa un usuario del sistema
  - Campos: nombre, rol (admin/garzon)
  - Métodos: isValid, isAdmin, isGarzon, copyWith

- `garzon.dart`: Representa un garzón con su porcentaje
  - Campos: nombre, porcentaje
  - Métodos: isValid, esPorcentajeValido, copyWith

#### Use Cases
- `calcular_propina_usecase.dart`: Contiene la lógica de cálculo de propinas
  - Valida entradas
  - Realiza cálculos matemáticos
  - Devuelve una entidad Propina válida

- `gestionar_garzones_usecase.dart`: Maneja operaciones CRUD de garzones
  - Agregar, actualizar, eliminar garzones
  - Validar porcentajes totales

### Data Layer
Responsable del acceso a datos y comunicación con fuentes externas:

#### Repositories
- `propina_repository_impl.dart`: Implementación del repositorio de propinas
  - Interactúa con Hive para persistencia local
  - Implementa métodos CRUD para propinas

#### Models (Legacy)
- `propina.dart`, `usuario.dart`, `garzon.dart`: Exportan entidades del dominio

### Presentation Layer
Contiene la lógica de presentación y UI:

#### Providers
- `garzones_provider.dart`: StateProvider para manejar la lista de garzones
- `propina_provider.dart`: FutureProvider para cálculos de propinas

#### Screens
- `home_screen.dart`: Pantalla principal con cálculo de propinas
- `historial_screen.dart`: Vista del historial de propinas
- `estadisticas_screen.dart`: Visualización de estadísticas
- `configuracion_screen.dart`: Configuración de la aplicación
- `backup_screen.dart`: Gestión de backups
- Otros: login, detalle de garzones, etc.

#### Widgets
- `garzon_card.dart`: Tarjeta para mostrar información de garzones
- `estadisticas_chart.dart`: Gráfico de estadísticas
- `tip_summary.dart`: Resumen de propinas

### Core Layer
Componentes transversales a toda la aplicación:

#### Utils
- `configuracion_service.dart`: Manejo de preferencias persistentes
- `logging_service.dart`: Sistema de logging
- `backup_service.dart`: Funcionalidad de backup y restauración
- `error_handler.dart`: Manejo global de errores
- `formatter.dart`: Utilidades de formateo
- `date_formatter.dart`: Formateo de fechas

#### Errors
- `exceptions.dart`: Excepciones personalizadas
  - PorcentajesInvalidosException
  - ValoresNegativosException
  - SinGarzonesException
  - PorcentajeInvalidoException

### Services
- `database_service.dart`: Servicio principal de base de datos
  - Implementa PropinaRepository
  - Interactúa con Hive

## Principales Funcionalidades

### Cálculo de Propinas
1. Validación de entradas (montos, porcentajes)
2. Cálculo de Transbank (porcentaje del total)
3. Cálculo de Cocina (porcentaje del subtotal)
4. Distribución proporcional entre garzones
5. Validación de resultados

### Gestión de Garzones
1. Validación de porcentajes (0-100%, total ≤ 100%)
2. Operaciones CRUD (Agregar, editar, eliminar)
3. Control de consistencia

### Persistencia de Datos
1. Almacenamiento local con Hive
2. Serialización de entidades
3. Backup y restauración de datos

### Configuración
1. Preferencias persistentes con SharedPreferences
2. Valores predeterminados
3. Configuración de la interfaz

## Patrones de Diseño Implementados

### Repository Pattern
- Separación entre lógica de negocio y acceso a datos
- Interfaz en domain, implementación en data

### State Management con Riverpod
- Providers para manejo de estado reactivo
- Separación entre estado local y global

### Dependency Injection
- Inyección de dependencias a través de Riverpod
- Facilita testing y mantenimiento

### Singleton Pattern
- Servicios como ConfiguracionService y LoggingService
- Acceso global controlado

## Validaciones Implementadas

### Reglas de Negocio
- Suma de porcentajes ≤ 100%
- Valores no negativos
- Garzones con nombres válidos
- Consistencia de cálculos

### Validaciones en Entidades
- Cada entidad tiene métodos de validación
- Validación de integridad de datos
- Control de rangos válidos

## Manejo de Errores

### Excepciones Personalizadas
- Tipos específicos para diferentes errores
- Mensajes claros para el usuario
- Facilitan debugging

### Manejo Global
- Captura de excepciones no manejadas
- Logging de errores
- Recuperación elegante

## Pruebas

### Pruebas Unitarias
- Cobertura para lógica de negocio
- Validación de entidades
- Servicios de negocio
- Configuración

## Buenas Prácticas Implementadas

### Clean Architecture
- Separación clara de responsabilidades
- Independencia de frameworks
- Testabilidad

### Código Limpio
- Nombres descriptivos
- Funciones pequeñas y enfocadas
- Comentarios donde es necesario

### Seguridad
- Validación de entradas
- Control de acceso
- Protección de datos sensibles

## Consideraciones de Rendimiento

### Optimización de UI
- Uso eficiente de widgets
- Manejo adecuado de listas largas
- Animaciones suaves

### Gestión de Memoria
- Recursos liberados adecuadamente
- Evitar fugas de memoria
- Uso eficiente de colecciones

## Mantenimiento

### Escalabilidad
- Arquitectura modular
- Fácil adición de nuevas funcionalidades
- Configuración flexible

### Documentación
- Comentarios en el código
- Documentación del proyecto
- Guía para nuevos desarrolladores