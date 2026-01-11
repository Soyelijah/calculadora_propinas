import 'dart:convert';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:calculadora_propinas/domain/entities/usuario.dart';

/// Tipos de eventos que se pueden auditar
enum TipoEvento { login, logout, calculoPropina, edicionGarzon, eliminacionRegistro, cambioConfiguracion, backup, restauracion }

/// Registro de auditoría
class RegistroAuditoria {
  final String id;
  final DateTime fecha;
  final TipoEvento tipo;
  final String descripcion;
  final String? usuario;
  final String? ip;
  final Map<String, dynamic>? metadata;

  RegistroAuditoria({
    required this.id,
    required this.fecha,
    required this.tipo,
    required this.descripcion,
    this.usuario,
    this.ip,
    this.metadata,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fecha': fecha.toIso8601String(),
      'tipo': tipo.toString(),
      'descripcion': descripcion,
      'usuario': usuario,
      'ip': ip,
      'metadata': metadata,
    };
  }

  factory RegistroAuditoria.fromJson(Map<String, dynamic> json) {
    return RegistroAuditoria(
      id: json['id'],
      fecha: DateTime.parse(json['fecha']),
      tipo: TipoEvento.values.firstWhere(
        (e) => e.toString() == json['tipo'],
        orElse: () => TipoEvento.login,
      ),
      descripcion: json['descripcion'],
      usuario: json['usuario'],
      ip: json['ip'],
      metadata: json['metadata'],
    );
  }
}

/// Servicio de auditoría para registrar eventos importantes
class AuditoriaService {
  static const String _boxName = 'auditoria';
  static const int _maxRegistros = 1000; // Máximo de registros para mantener

  late Box _box;

  /// Inicializa el servicio de auditoría
  Future<void> init() async {
    _box = await Hive.openBox(_boxName);
  }

  /// Registra un evento en la auditoría
  Future<void> registrarEvento({
    required TipoEvento tipo,
    required String descripcion,
    Usuario? usuario,
    String? ip,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      final registro = RegistroAuditoria(
        id: _generarId(),
        fecha: DateTime.now(),
        tipo: tipo,
        descripcion: descripcion,
        usuario: usuario?.nombre,
        ip: ip,
        metadata: metadata,
      );

      // Agregar registro al box
      await _box.put(registro.id, registro.toJson());

      // Mantener solo los últimos N registros
      await _mantenerLimiteRegistros();
    } catch (e) {
      // Si falla el registro, al menos registrar en el logger
      print('Error al registrar evento de auditoría: $e');
    }
  }

  /// Obtiene registros de auditoría
  List<RegistroAuditoria> obtenerRegistros({
    TipoEvento? tipo,
    DateTime? desde,
    DateTime? hasta,
    String? usuario,
    int limite = 50,
  }) {
    final registros = <RegistroAuditoria>[];

    for (final key in _box.keys) {
      final json = _box.get(key) as Map<String, dynamic>;
      final registro = RegistroAuditoria.fromJson(json);

      // Filtrar según criterios
      if ((tipo == null || registro.tipo == tipo) &&
          (desde == null || registro.fecha.isAfter(desde)) &&
          (hasta == null || registro.fecha.isBefore(hasta)) &&
          (usuario == null || registro.usuario == usuario)) {
        registros.add(registro);
      }
    }

    // Ordenar por fecha descendente
    registros.sort((a, b) => b.fecha.compareTo(a.fecha));

    // Limitar cantidad
    if (registros.length > limite) {
      return registros.take(limite).toList();
    }

    return registros;
  }

  /// Obtiene estadísticas de auditoría
  Map<String, int> obtenerEstadisticas() {
    final estadisticas = <String, int>{};

    for (final key in _box.keys) {
      final json = _box.get(key) as Map<String, dynamic>;
      final tipo = json['tipo'] as String;
      estadisticas[tipo] = (estadisticas[tipo] ?? 0) + 1;
    }

    return estadisticas;
  }

  /// Limpia los registros de auditoría
  Future<void> limpiarRegistros() async {
    await _box.clear();
  }

  /// Exporta registros de auditoría a JSON
  String exportarRegistros({
    TipoEvento? tipo,
    DateTime? desde,
    DateTime? hasta,
    String? usuario,
  }) {
    final registros = obtenerRegistros(
      tipo: tipo,
      desde: desde,
      hasta: hasta,
      usuario: usuario,
    );

    final exportData = {
      'fecha_exportacion': DateTime.now().toIso8601String(),
      'total_registros': registros.length,
      'registros': registros.map((r) => r.toJson()).toList(),
    };

    return jsonEncode(exportData);
  }

  /// Genera un ID único para el registro
  String _generarId() {
    return '${DateTime.now().millisecondsSinceEpoch}_${_generarCodigoAleatorio(6)}';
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

  /// Mantiene el límite de registros
  Future<void> _mantenerLimiteRegistros() async {
    if (_box.length > _maxRegistros) {
      // Obtener claves ordenadas por fecha (más antiguas primero)
      final keys = _box.keys.toList();
      keys.sort();

      // Eliminar las más antiguas para mantener el límite
      final exceso = _box.length - _maxRegistros;
      for (int i = 0; i < exceso; i++) {
        await _box.delete(keys[i]);
      }
    }
  }
}