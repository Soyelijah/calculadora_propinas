import 'package:flutter/material.dart';
import 'dart:async';

/// Tipos de notificaciones
enum TipoNotificacion { 
  info, 
  advertencia, 
  error, 
  exito, 
  recordatorio,
  seguridad,
  auditoria
}

/// Modelo de notificación
class Notificacion {
  final String id;
  final DateTime fecha;
  final TipoNotificacion tipo;
  final String titulo;
  final String mensaje;
  final bool leida;
  final String? accionUrl;
  final Map<String, dynamic>? metadata;

  Notificacion({
    required this.id,
    required this.fecha,
    required this.tipo,
    required this.titulo,
    required this.mensaje,
    this.leida = false,
    this.accionUrl,
    this.metadata,
  });

  Notificacion copyWith({bool? leida}) {
    return Notificacion(
      id: id,
      fecha: fecha,
      tipo: tipo,
      titulo: titulo,
      mensaje: mensaje,
      leida: leida ?? this.leida,
      accionUrl: accionUrl,
      metadata: metadata,
    );
  }
}

/// Servicio de notificaciones
class NotificacionService extends ChangeNotifier {
  static NotificacionService? _instance;
  static NotificacionService get instance {
    _instance ??= NotificacionService._internal();
    return _instance!;
  }

  NotificacionService._internal();

  final List<Notificacion> _notificaciones = [];
  final List<Function(Notificacion)> _listeners = [];

  List<Notificacion> get notificaciones => List.unmodifiable(_notificaciones);
  List<Notificacion> get notificacionesNoLeidas => 
    _notificaciones.where((n) => !n.leida).toList();

  /// Registra un listener para recibir notificaciones en tiempo real
  void registrarListener(Function(Notificacion) listener) {
    _listeners.add(listener);
  }

  /// Elimina un listener
  void eliminarListener(Function(Notificacion) listener) {
    _listeners.remove(listener);
  }

  /// Envía una notificación
  void enviarNotificacion({
    required TipoNotificacion tipo,
    required String titulo,
    required String mensaje,
    String? accionUrl,
    Map<String, dynamic>? metadata,
  }) {
    final notificacion = Notificacion(
      id: _generarId(),
      fecha: DateTime.now(),
      tipo: tipo,
      titulo: titulo,
      mensaje: mensaje,
      accionUrl: accionUrl,
      metadata: metadata,
    );

    _notificaciones.insert(0, notificacion); // Insertar al principio
    
    // Notificar a todos los listeners
    for (final listener in _listeners) {
      listener(notificacion);
    }
    
    notifyListeners();
  }

  /// Marca una notificación como leída
  void marcarComoLeida(String id) {
    final index = _notificaciones.indexWhere((n) => n.id == id);
    if (index != -1) {
      _notificaciones[index] = _notificaciones[index].copyWith(leida: true);
      notifyListeners();
    }
  }

  /// Marca todas las notificaciones como leídas
  void marcarTodasComoLeidas() {
    for (int i = 0; i < _notificaciones.length; i++) {
      _notificaciones[i] = _notificaciones[i].copyWith(leida: true);
    }
    notifyListeners();
  }

  /// Elimina una notificación
  void eliminarNotificacion(String id) {
    _notificaciones.removeWhere((n) => n.id == id);
    notifyListeners();
  }

  /// Obtiene notificaciones por tipo
  List<Notificacion> obtenerPorTipo(TipoNotificacion tipo) {
    return _notificaciones.where((n) => n.tipo == tipo).toList();
  }

  /// Obtiene las últimas N notificaciones
  List<Notificacion> obtenerUltimas(int cantidad) {
    if (_notificaciones.length <= cantidad) {
      return List.from(_notificaciones);
    }
    return _notificaciones.take(cantidad).toList();
  }

  /// Limpia notificaciones antiguas (mayores a X días)
  void limpiarNotificacionesAntiguas({int dias = 30}) {
    final limite = DateTime.now().subtract(Duration(days: dias));
    _notificaciones.removeWhere((n) => n.fecha.isBefore(limite));
    notifyListeners();
  }

  /// Genera un ID único para la notificación
  String _generarId() {
    return 'notif_${DateTime.now().millisecondsSinceEpoch}_${_generarCodigoAleatorio(4)}';
  }

  /// Genera un código aleatorio
  String _generarCodigoAleatorio(int longitud) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    final random = DateTime.now().microsecondsSinceEpoch;
    final buffer = StringBuffer();

    for (int i = 0; i < longitud; i++) {
      buffer.write(chars[(random + i) % chars.length]);
    }

    return buffer.toString();
  }

  /// Envía una notificación de recordatorio
  void enviarRecordatorio({
    required String titulo,
    required String mensaje,
    Duration duracion = const Duration(seconds: 5),
  }) {
    enviarNotificacion(
      tipo: TipoNotificacion.recordatorio,
      titulo: titulo,
      mensaje: mensaje,
    );

    // Auto-eliminar después de cierto tiempo
    Timer(duracion, () {
      if (_notificaciones.isNotEmpty) {
        eliminarNotificacion(_notificaciones.last.id);
      }
    });
  }

  /// Envía una notificación de error
  void enviarError({
    required String mensaje,
    String titulo = 'Error',
    String? accionUrl,
  }) {
    enviarNotificacion(
      tipo: TipoNotificacion.error,
      titulo: titulo,
      mensaje: mensaje,
      accionUrl: accionUrl,
    );
  }

  /// Envía una notificación de éxito
  void enviarExito({
    required String mensaje,
    String titulo = 'Éxito',
    String? accionUrl,
  }) {
    enviarNotificacion(
      tipo: TipoNotificacion.exito,
      titulo: titulo,
      mensaje: mensaje,
      accionUrl: accionUrl,
    );
  }

  /// Envía una notificación de advertencia
  void enviarAdvertencia({
    required String mensaje,
    String titulo = 'Advertencia',
    String? accionUrl,
  }) {
    enviarNotificacion(
      tipo: TipoNotificacion.advertencia,
      titulo: titulo,
      mensaje: mensaje,
      accionUrl: accionUrl,
    );
  }

  /// Envía una notificación de información
  void enviarInfo({
    required String mensaje,
    String titulo = 'Información',
    String? accionUrl,
  }) {
    enviarNotificacion(
      tipo: TipoNotificacion.info,
      titulo: titulo,
      mensaje: mensaje,
      accionUrl: accionUrl,
    );
  }
}

/// Widget para mostrar una notificación
class NotificacionWidget extends StatelessWidget {
  final Notificacion notificacion;
  final Function(String)? onMarcarLeida;
  final Function(String)? onEliminar;

  const NotificacionWidget({
    super.key,
    required this.notificacion,
    this.onMarcarLeida,
    this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    Color colorBorde = _getColorPorTipo(notificacion.tipo);
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      elevation: 2,
      child: Container(
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: colorBorde,
              width: 4,
            ),
          ),
          color: notificacion.leida ? Colors.grey[50] : null,
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      notificacion.titulo,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      notificacion.leida 
                        ? Icons.check_box_outline_blank 
                        : Icons.check_box,
                      color: colorBorde,
                      size: 20,
                    ),
                    onPressed: () => onMarcarLeida?.call(notificacion.id),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      size: 20,
                    ),
                    onPressed: () => onEliminar?.call(notificacion.id),
                  ),
                ],
              ),
              Text(
                notificacion.mensaje,
                style: const TextStyle(fontSize: 14),
              ),
              if (notificacion.fecha != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Hace ${_formatTiempo(notificacion.fecha)}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getColorPorTipo(TipoNotificacion tipo) {
    switch (tipo) {
      case TipoNotificacion.exito:
        return Colors.green;
      case TipoNotificacion.error:
        return Colors.red;
      case TipoNotificacion.advertencia:
        return Colors.orange;
      case TipoNotificacion.info:
        return Colors.blue;
      case TipoNotificacion.recordatorio:
        return Colors.purple;
      case TipoNotificacion.seguridad:
        return Colors.deepOrange;
      case TipoNotificacion.auditoria:
        return Colors.indigo;
    }
  }

  String _formatTiempo(DateTime fecha) {
    final ahora = DateTime.now();
    final diferencia = ahora.difference(fecha);
    
    if (diferencia.inDays > 0) {
      return '${diferencia.inDays}d';
    } else if (diferencia.inHours > 0) {
      return '${diferencia.inHours}h';
    } else if (diferencia.inMinutes > 0) {
      return '${diferencia.inMinutes}m';
    } else {
      return 'ahora';
    }
  }
}