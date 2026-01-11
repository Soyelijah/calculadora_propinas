import 'package:flutter/material.dart';
import '../../core/utils/backup_service.dart';

class BackupScreen extends StatefulWidget {
  const BackupScreen({super.key});

  @override
  State<BackupScreen> createState() => _BackupScreenState();
}

class _BackupScreenState extends State<BackupScreen> {
  final BackupService _backupService = BackupService();
  bool _isLoading = false;
  Map<String, dynamic>? _infoBackup;

  @override
  void initState() {
    super.initState();
    _cargarInfoBackup();
  }

  Future<void> _cargarInfoBackup() async {
    setState(() {
      _isLoading = true;
    });

    _infoBackup = await _backupService.getInfoUltimoBackup();

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _crearBackup() async {
    setState(() {
      _isLoading = true;
    });

    final exito = await _backupService.crearBackup();

    setState(() {
      _isLoading = false;
    });

    if (context.mounted) {
      if (exito) {
        _infoBackup = await _backupService.getInfoUltimoBackup();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Backup creado exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al crear el backup'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _restaurarBackup() async {
    setState(() {
      _isLoading = true;
    });

    final exito = await _backupService.restaurarDesdeSeleccion();

    setState(() {
      _isLoading = false;
    });

    if (context.mounted) {
      if (exito) {
        _infoBackup = await _backupService.getInfoUltimoBackup();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Datos restaurados exitosamente'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error al restaurar los datos'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Backup y Restauración'),
        backgroundColor: Colors.blue[700],
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gestión de Datos',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  
                  // Información del último backup
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Información del Último Backup',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 16),
                          if (_infoBackup != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildInfoRow('Fecha:', _infoBackup!['fecha_backup']),
                                _buildInfoRow('Versión:', _infoBackup!['version']),
                                _buildInfoRow('Registros:', _infoBackup!['cantidad_registros'].toString()),
                                _buildInfoRow('Tamaño:', _formatBytes(_infoBackup!['tamanio_bytes'])),
                              ],
                            )
                          else
                            const Text('No hay backup disponible'),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Botones de acción
                  ElevatedButton.icon(
                    onPressed: _crearBackup,
                    icon: const Icon(Icons.backup),
                    label: const Text('Crear Backup'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  ElevatedButton.icon(
                    onPressed: _restaurarBackup,
                    icon: const Icon(Icons.restore),
                    label: const Text('Restaurar desde Archivo'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Información adicional
                  const Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Acerca de Backups',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '• Los backups incluyen todo el historial de propinas\n'
                            '• Se guardan en la carpeta de documentos de la app\n'
                            '• Puedes restaurar datos desde un archivo de backup previo',
                            style: TextStyle(height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Expanded(flex: 1, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(flex: 2, child: Text(value)),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    const suffixes = ['B', 'KB', 'MB', 'GB'];
    var i = 0;
    var size = bytes.toDouble();
    
    while (size >= 1024 && i < suffixes.length - 1) {
      size /= 1024;
      i++;
    }
    
    return '${size.toStringAsFixed(2)} ${suffixes[i]}';
  }
}