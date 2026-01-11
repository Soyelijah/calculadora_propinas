import 'dart:async';
import 'package:flutter/material.dart';
import 'package:calculadora_propinas/domain/entities/usuario.dart';
import 'package:calculadora_propinas/core/utils/auditoria_service.dart';
import 'package:calculadora_propinas/core/utils/autenticacion_service.dart';

/// Servicio de gestión de sesiones
class SesionService extends ChangeNotifier {
  static SesionService? _instance;
  static SesionService get instance {
    _instance ??= SesionService._internal();
    return _instance!;
  }

  SesionService._internal();
  factory SesionService() => instance;

  Usuario? _usuarioActual;
  DateTime? _horaInicioSesion;
  Timer? _timerSesion;
  bool _sesionActiva = false;
  
  // Duración máxima de sesión (30 minutos por defecto)
  Duration _duracionMaximaSesion = const Duration(minutes: 30);
  
  // Tiempo de inactividad antes de cerrar sesión (15 minutos por defecto)
  Duration _tiempoInactividad = const Duration(minutes: 15);

  Usuario? get usuarioActual => _usuarioActual;
  bool get sesionActiva => _sesionActiva;
  DateTime? get horaInicioSesion => _horaInicioSesion;
  
  Duration get duracionMaximaSesion => _duracionMaximaSesion;
  set duracionMaximaSesion(Duration duration) {
    _duracionMaximaSesion = duration;
    if (_sesionActiva) {
      _reiniciarTimerSesion();
    }
  }
  
  Duration get tiempoInactividad => _tiempoInactividad;
  set tiempoInactividad(Duration duration) {
    _tiempoInactividad = duration;
    if (_sesionActiva) {
      _reiniciarTimerInactividad();
    }
  }

  /// Inicia una nueva sesión para un usuario
  Future<void> iniciarSesion(Usuario usuario) async {
    _usuarioActual = usuario;
    _horaInicioSesion = DateTime.now();
    _sesionActiva = true;
    
    // Registrar evento de inicio de sesión
    await AuditoriaService().registrarEvento(
      tipo: TipoEvento.login,
      descripcion: 'Inicio de sesión para usuario: ${usuario.nombre}',
      usuario: usuario,
    );
    
    // Iniciar temporizadores
    _iniciarTimerSesion();
    _iniciarTimerInactividad();
    
    notifyListeners();
  }

  /// Cierra la sesión actual
  Future<void> cerrarSesion() async {
    if (_sesionActiva && _usuarioActual != null) {
      // Registrar evento de cierre de sesión
      await AuditoriaService().registrarEvento(
        tipo: TipoEvento.logout,
        descripcion: 'Cierre de sesión para usuario: ${_usuarioActual!.nombre}',
        usuario: _usuarioActual,
      );
    }
    
    _limpiarSesion();
    notifyListeners();
  }

  /// Verifica si la sesión ha expirado
  bool get sesionExpirada {
    if (!_sesionActiva || _horaInicioSesion == null) {
      return true;
    }
    
    final ahora = DateTime.now();
    return ahora.difference(_horaInicioSesion!) > _duracionMaximaSesion;
  }

  /// Extiende la sesión actual (por ejemplo, al interactuar con la app)
  void extenderSesion() {
    if (_sesionActiva) {
      _horaInicioSesion = DateTime.now();
      _reiniciarTimerSesion();
      _reiniciarTimerInactividad();
    }
  }

  /// Inicia el temporizador de duración máxima de sesión
  void _iniciarTimerSesion() {
    _timerSesion?.cancel();
    _timerSesion = Timer(_duracionMaximaSesion, () {
      if (_sesionActiva) {
        // Forzar cierre de sesión por tiempo máximo
        cerrarSesion();
      }
    });
  }

  /// Inicia el temporizador de inactividad
  void _iniciarTimerInactividad() {
    _timerSesion?.cancel();
    _timerSesion = Timer(_tiempoInactividad, () {
      if (_sesionActiva) {
        // Cerrar sesión por inactividad
        cerrarSesion();
      }
    });
  }

  /// Reinicia el temporizador de duración de sesión
  void _reiniciarTimerSesion() {
    _timerSesion?.cancel();
    _iniciarTimerSesion();
  }

  /// Reinicia el temporizador de inactividad
  void _reiniciarTimerInactividad() {
    _timerSesion?.cancel();
    _iniciarTimerInactividad();
  }

  /// Limpia todos los datos de la sesión
  void _limpiarSesion() {
    _usuarioActual = null;
    _horaInicioSesion = null;
    _sesionActiva = false;
    _timerSesion?.cancel();
    _timerSesion = null;
  }

  /// Verifica si el usuario tiene permiso para una acción específica
  bool tienePermiso(RolUsuario rolRequerido) {
    if (!_sesionActiva || _usuarioActual == null) {
      return false;
    }
    
    // Los administradores tienen permiso para todo
    if (_usuarioActual!.rol == RolUsuario.admin) {
      return true;
    }
    
    // Verificar si el rol coincide
    return _usuarioActual!.rol == rolRequerido;
  }

  /// Obtiene el tiempo restante antes de que expire la sesión
  Duration get tiempoRestanteSesion {
    if (!_sesionActiva || _horaInicioSesion == null) {
      return Duration.zero;
    }
    
    final transcurrido = DateTime.now().difference(_horaInicioSesion!);
    final restante = _duracionMaximaSesion - transcurrido;
    
    return restante.isNegative ? Duration.zero : restante;
  }

  /// Obtiene el tiempo restante antes de cerrar por inactividad
  Duration get tiempoRestanteInactividad {
    if (!_sesionActiva) {
      return Duration.zero;
    }
    
    // En una implementación real, esto se calcularía desde la última interacción
    return _tiempoInactividad; // Simplificación para este ejemplo
  }
}

/// Mixin para widgets que requieren autenticación
mixin RequiereAutenticacionMixin<T extends StatefulWidget> on State<T> {
  @override
  void initState() {
    super.initState();
    SesionService.instance.addListener(_onSesionCambiada);
  }

  @override
  void dispose() {
    SesionService.instance.removeListener(_onSesionCambiada);
    super.dispose();
  }

  void _onSesionCambiada() {
    if (!SesionService.instance.sesionActiva && mounted) {
      // Redirigir al login si la sesión se cerró
      Navigator.of(context).pushReplacementNamed('/login');
    } else {
      setState(() {}); // Reconstruir si hay cambios en la sesión
    }
  }

  bool get sesionActiva => SesionService.instance.sesionActiva;
  Usuario? get usuarioActual => SesionService.instance.usuarioActual;
}
