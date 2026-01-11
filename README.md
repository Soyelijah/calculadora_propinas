# Calculadora de Propinas

Una aplicación Flutter completa para calcular y distribuir propinas en restaurantes, con funcionalidades avanzadas de seguridad, autenticación y gestión de datos.

## Características Principales

- 🧮 **Cálculo de Propinas**: Distribución precisa considerando porcentajes para Transbank, cocina y garzones
- 🔐 **Autenticación Segura**: Login con contraseñas encriptadas y control de roles
- 👥 **Gestión de Usuarios**: Diferentes niveles de acceso (administrador/garzón)
- 💾 **Almacenamiento Local**: Base de datos Hive para persistencia de datos
- 📊 **Estadísticas**: Visualización de datos y tendencias
- 📁 **Backup y Restauración**: Sistema completo de respaldo de datos
- 🎨 **Temas**: Modo claro/oscuro con personalización
- 🔔 **Notificaciones**: Sistema de alertas para eventos importantes
- 🔒 **Control de Permisos**: Acceso granular basado en roles
- 🚀 **Rendimiento**: Sistema de cache para datos frecuentes
- 📈 **Exportación**: Generación de reportes CSV
- 🛡️ **Auditoría**: Registro completo de eventos y acciones

## Arquitectura

El proyecto sigue el patrón de Arquitectura Limpia (Clean Architecture) con las siguientes capas:

```
lib/
├── domain/                 # Lógica de negocio
│   ├── entities/           # Modelos de dominio
│   ├── repositories/       # Interfaces de repositorio
│   └── usecases/           # Casos de uso
├── data/                   # Capa de datos
│   ├── datasources/
│   ├── models/
│   └── repositories/
├── presentation/           # Capa de presentación
│   ├── providers/
│   ├── screens/
│   └── widgets/
├── core/                   # Componentes transversales
│   ├── errors/
│   └── utils/
└── services/               # Servicios de negocio
```

## Tecnologías Utilizadas

- **Flutter**: SDK multiplataforma
- **Dart**: Lenguaje de programación
- **Riverpod**: Gestión de estado
- **Go Router**: Navegación declarativa
- **Hive**: Base de datos local
- **Shared Preferences**: Configuración persistente
- **Crypto**: Encriptación de contraseñas
- **FL Chart**: Visualización de gráficos
- **File Saver/Pickers**: Gestión de archivos

## Instalación

1. Clona el repositorio:
```bash
git clone <url-del-repositorio>
```

2. Navega al directorio del proyecto:
```bash
cd calculadora_propinas
```

3. Instala las dependencias:
```bash
flutter pub get
```

4. Ejecuta la aplicación:
```bash
flutter run
```

## Scripts de Automatización

El proyecto incluye scripts para automatizar tareas comunes:

- `scripts/automatizacion.bat`: Configuración, limpieza, pruebas, etc.
- `scripts/pruebas.bat`: Ejecución de pruebas unitarias e integración
- `scripts/versiones.bat`: Gestión de versiones y CHANGELOG

## Usuarios de Prueba

- **Administrador**: `admin` / `admin123`
- **Garzón 1**: `ana` / `ana123`
- **Garzón 2**: `luis` / `luis123`

## Contribuciones

Las contribuciones son bienvenidas. Por favor, sigue las guías de estilo y buenas prácticas documentadas en `guia_estilo.md`.

## Licencia

Este proyecto es de uso privado.

---

**Versión**: 1.0.0  
**Fecha de Creación**: Enero 2026