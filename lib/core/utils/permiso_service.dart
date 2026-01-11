import 'package:flutter/material.dart';
import 'package:calculadora_propinas/domain/entities/usuario.dart';

/// Definición de permisos disponibles en la aplicación
class Permiso {
  final String id;
  final String nombre;
  final String descripcion;

  const Permiso({
    required this.id,
    required this.nombre,
    required this.descripcion,
  });

  // Lista de permisos disponibles
  static const List<Permiso> todos = [
    Permiso(
      id: 'calcular_propina',
      nombre: 'Calcular Propina',
      descripcion: 'Permite calcular distribución de propinas',
    ),
    Permiso(
      id: 'ver_historial',
      nombre: 'Ver Historial',
      descripcion: 'Permite ver el historial de propinas',
    ),
    Permiso(
      id: 'editar_garzones',
      nombre: 'Editar Garzones',
      descripcion: 'Permite editar la información de garzones',
    ),
    Permiso(
      id: 'eliminar_registro',
      nombre: 'Eliminar Registro',
      descripcion: 'Permite eliminar registros del historial',
    ),
    Permiso(
      id: 'exportar_datos',
      nombre: 'Exportar Datos',
      descripcion: 'Permite exportar datos a CSV',
    ),
    Permiso(
      id: 'gestionar_usuarios',
      nombre: 'Gestionar Usuarios',
      descripcion: 'Permite gestionar usuarios y permisos',
    ),
    Permiso(
      id: 'cambiar_configuracion',
      nombre: 'Cambiar Configuración',
      descripcion: 'Permite cambiar la configuración de la aplicación',
    ),
    Permiso(
      id: 'realizar_backup',
      nombre: 'Realizar Backup',
      descripcion: 'Permite crear y restaurar backups',
    ),
    Permiso(
      id: 'ver_estadisticas',
      nombre: 'Ver Estadísticas',
      descripcion: 'Permite ver estadísticas detalladas',
    ),
    Permiso(
      id: 'cambiar_contrasena',
      nombre: 'Cambiar Contraseña',
      descripcion: 'Permite cambiar la contraseña de usuario',
    ),
  ];

  // Obtener un permiso por ID
  static Permiso? getById(String id) {
    return todos.firstWhere(
      (permiso) => permiso.id == id,
      orElse: () => todos.first,
    );
  }
}

/// Rol de usuario con sus permisos asociados
class Rol {
  final String id;
  final String nombre;
  final String descripcion;
  final List<String> permisos;

  const Rol({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.permisos,
  });

  // Roles predefinidos
  static const List<Rol> roles = [
    Rol(
      id: 'garzon',
      nombre: 'Garzón',
      descripcion: 'Rol para garzones con permisos limitados',
      permisos: [
        'calcular_propina',
        'ver_historial',
        'ver_estadisticas',
        'cambiar_contrasena',
      ],
    ),
    Rol(
      id: 'admin',
      nombre: 'Administrador',
      descripcion: 'Rol de administrador con todos los permisos',
      permisos: [
        'calcular_propina',
        'ver_historial',
        'editar_garzones',
        'eliminar_registro',
        'exportar_datos',
        'gestionar_usuarios',
        'cambiar_configuracion',
        'realizar_backup',
        'ver_estadisticas',
        'cambiar_contrasena',
      ],
    ),
  ];

  // Obtener un rol por ID
  static Rol? getById(String id) {
    return roles.firstWhere(
      (rol) => rol.id == id,
      orElse: () => roles.first,
    );
  }
}

/// Servicio de gestión de permisos
class PermisoService {
  static PermisoService? _instance;
  static PermisoService get instance {
    _instance ??= PermisoService._internal();
    return _instance!;
  }

  PermisoService._internal();

  /// Verifica si un usuario tiene un permiso específico
  bool tienePermiso(Usuario usuario, String permisoId) {
    // Buscar el rol del usuario
    final rol = Rol.getById(usuario.rol.name);
    if (rol == null) {
      return false;
    }

    // Verificar si el permiso está en la lista de permisos del rol
    return rol.permisos.contains(permisoId);
  }

  /// Verifica si un usuario tiene múltiples permisos
  bool tienePermisos(Usuario usuario, List<String> permisosIds) {
    return permisosIds.every((permisoId) => tienePermiso(usuario, permisoId));
  }

  /// Obtiene todos los permisos de un usuario
  List<Permiso> getPermisosUsuario(Usuario usuario) {
    final rol = Rol.getById(usuario.rol.name);
    if (rol == null) {
      return [];
    }

    return rol.permisos
        .map((id) => Permiso.getById(id))
        .where((permiso) => permiso != null)
        .cast<Permiso>()
        .toList();
  }

  /// Obtiene todos los permisos disponibles para un rol
  List<Permiso> getPermisosPorRol(RolUsuario rolUsuario) {
    final rol = Rol.getById(rolUsuario.name);
    if (rol == null) {
      return [];
    }

    return rol.permisos
        .map((id) => Permiso.getById(id))
        .where((permiso) => permiso != null)
        .cast<Permiso>()
        .toList();
  }

  /// Verifica si un usuario es administrador
  bool esAdministrador(Usuario usuario) {
    return usuario.rol == RolUsuario.admin;
  }

  /// Verifica si un usuario es garzón
  bool esGarzon(Usuario usuario) {
    return usuario.rol == RolUsuario.garzon;
  }

  /// Obtiene el rol de un usuario
  Rol? getRolUsuario(Usuario usuario) {
    return Rol.getById(usuario.rol.name);
  }

  /// Verifica si un usuario puede acceder a una funcionalidad específica
  bool puedeAcceder(Usuario usuario, String funcionalidad) {
    // Algunas funcionalidades pueden tener reglas especiales
    switch (funcionalidad) {
      case 'gestionar_usuarios':
      case 'realizar_backup':
      case 'editar_garzones':
        return esAdministrador(usuario);
      default:
        return tienePermiso(usuario, funcionalidad);
    }
  }

  /// Obtiene una descripción del rol de un usuario
  String getDescripcionRol(Usuario usuario) {
    final rol = getRolUsuario(usuario);
    return rol?.descripcion ?? 'Rol desconocido';
  }

  /// Obtiene permisos faltantes para un usuario
  List<Permiso> getPermisosFaltantes(Usuario usuario, List<String> permisosRequeridos) {
    return permisosRequeridos
        .where((permisoId) => !tienePermiso(usuario, permisoId))
        .map((id) => Permiso.getById(id))
        .where((permiso) => permiso != null)
        .cast<Permiso>()
        .toList();
  }

  /// Verifica si un usuario puede realizar una acción específica
  bool puedeRealizarAccion(Usuario usuario, String accion, {Map<String, dynamic>? contexto}) {
    // Verificar permiso básico
    if (!tienePermiso(usuario, accion)) {
      return false;
    }

    // Reglas de negocio adicionales pueden ir aquí
    switch (accion) {
      case 'eliminar_registro':
        // Solo administradores pueden eliminar registros antiguos
        if (contexto != null && contexto['antiguedad'] != null) {
          final antiguedad = contexto['antiguedad'] as int;
          if (antiguedad > 30 && !esAdministrador(usuario)) {
            return false;
          }
        }
        break;
      case 'editar_garzones':
        // Los garzones solo pueden editar su propia información
        if (contexto != null && contexto['accion'] == 'editar_propio' && esGarzon(usuario)) {
          return contexto['nombre_garzon'] == usuario.nombre;
        }
        break;
    }

    return true;
  }
}

/// Mixin para widgets que requieren verificación de permisos
mixin RequierePermisoMixin<T extends StatefulWidget> on State<T> {
  bool tienePermiso(String permisoId) {
    final usuario = ModalRoute.of(context)?.settings.arguments as Usuario?;
    if (usuario == null) return false;
    
    return PermisoService.instance.tienePermiso(usuario, permisoId);
  }

  bool puedeAcceder(String funcionalidad) {
    final usuario = ModalRoute.of(context)?.settings.arguments as Usuario?;
    if (usuario == null) return false;
    
    return PermisoService.instance.puedeAcceder(usuario, funcionalidad);
  }

  @override
  Widget build(BuildContext context);
}

/// Widget que condicionalmente muestra contenido basado en permisos
class RequierePermiso extends StatelessWidget {
  final String permiso;
  final Widget child;
  final Widget? fallback;
  final String? funcionalidad;

  const RequierePermiso({
    super.key,
    required this.permiso,
    required this.child,
    this.fallback,
    this.funcionalidad,
  });

  @override
  Widget build(BuildContext context) {
    final usuario = /* Obtener usuario actual */ null; // En una implementación real, esto vendría del provider o servicio
    
    final puedeAcceder = funcionalidad != null
        ? PermisoService.instance.puedeAcceder(usuario!, funcionalidad!)
        : PermisoService.instance.tienePermiso(usuario!, permiso);

    if (puedeAcceder) {
      return child;
    } else {
      return fallback ?? const SizedBox.shrink();
    }
  }
}
