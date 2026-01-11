import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/propina.dart';
import '../../services/database_service.dart';

/// Servicio para realizar backup y restauración de datos
class BackupService {
  static const String _backupFileName = 'backup_propinas.json';
  
  /// Crea un backup de todos los datos de propinas
  Future<bool> crearBackup() async {
    try {
      // Obtener todos los datos de propinas
      final propinas = await DatabaseService().obtenerHistorial();
      
      // Convertir a formato serializable
      final backupData = {
        'fecha_backup': DateTime.now().toIso8601String(),
        'version': '1.0',
        'propinas': propinas.map((propina) => _propinaToJson(propina)).toList(),
      };
      
      // Convertir a JSON
      final jsonString = jsonEncode(backupData);
      
      // Obtener directorio de documentos
      final directory = await getApplicationDocumentsDirectory();
      final file = File('${directory.path}/$_backupFileName');
      
      // Escribir archivo
      await file.writeAsString(jsonString);
      
      return true;
    } catch (e) {
      print('Error al crear backup: $e');
      return false;
    }
  }
  
  /// Restaura los datos desde un archivo de backup
  Future<bool> restaurarDesdeArchivo(String filePath) async {
    try {
      final file = File(filePath);
      final contents = await file.readAsString();
      final jsonData = jsonDecode(contents);
      
      // Validar estructura del backup
      if (jsonData['version'] != '1.0' || !jsonData.containsKey('propinas')) {
        throw Exception('Archivo de backup inválido');
      }
      
      // Limpiar datos actuales (opcional, se podría preguntar al usuario)
      // await _limpiarDatosActuales();
      
      // Restaurar propinas
      final propinasJson = jsonData['propinas'] as List;
      for (final propinaJson in propinasJson) {
        final propina = _propinaFromJson(propinaJson);
        await DatabaseService().guardarPropina(propina);
      }
      
      return true;
    } catch (e) {
      print('Error al restaurar backup: $e');
      return false;
    }
  }
  
  /// Permite al usuario seleccionar un archivo de backup para restaurar
  Future<bool> restaurarDesdeSeleccion() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        dialogTitle: 'Seleccionar archivo de backup',
      );
      
      if (result != null && result.files.single.path != null) {
        final filePath = result.files.single.path!;
        return await restaurarDesdeArchivo(filePath);
      }
      
      return false; // Usuario canceló la selección
    } catch (e) {
      print('Error al seleccionar archivo de backup: $e');
      return false;
    }
  }
  
  /// Obtiene la ruta del archivo de backup
  Future<String> getRutaBackup() async {
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/$_backupFileName';
  }
  
  /// Verifica si existe un archivo de backup
  Future<bool> existeBackup() async {
    final ruta = await getRutaBackup();
    final file = File(ruta);
    return await file.exists();
  }
  
  /// Obtiene información del último backup
  Future<Map<String, dynamic>?> getInfoUltimoBackup() async {
    if (!await existeBackup()) {
      return null;
    }
    
    try {
      final ruta = await getRutaBackup();
      final file = File(ruta);
      final contents = await file.readAsString();
      final jsonData = jsonDecode(contents);
      
      return {
        'fecha_backup': jsonData['fecha_backup'],
        'version': jsonData['version'],
        'cantidad_registros': (jsonData['propinas'] as List).length,
        'tamanio_bytes': await file.length(),
      };
    } catch (e) {
      print('Error al leer info del backup: $e');
      return null;
    }
  }
  
  /// Convierte una propina a formato JSON
  Map<String, dynamic> _propinaToJson(Propina propina) {
    return {
      'fecha': propina.fecha.toIso8601String(),
      'montoTotal': propina.montoTotal,
      'montoTransbank': propina.montoTransbank,
      'montoCocina': propina.montoCocina,
      'montosPorGarzon': propina.montosPorGarzon,
    };
  }
  
  /// Convierte un objeto JSON a una propina
  Propina _propinaFromJson(Map<String, dynamic> json) {
    return Propina(
      fecha: DateTime.parse(json['fecha']),
      montoTotal: json['montoTotal'],
      montoTransbank: json['montoTransbank'],
      montoCocina: json['montoCocina'],
      montosPorGarzon: Map<String, double>.from(json['montosPorGarzon']),
    );
  }
  
  /// Limpia los datos actuales (método auxiliar)
  Future<void> _limpiarDatosActuales() async {
    // Esta implementación dependerá de cómo se manejen los datos en DatabaseService
    // Por ahora, simplemente eliminaría todos los registros
    // NOTA: Esto es peligroso, en la práctica se debería pedir confirmación al usuario
  }
}