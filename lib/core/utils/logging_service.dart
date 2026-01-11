/// Nivel de log para categorizar los mensajes
enum LogLevel { verbose, debug, info, warning, error }

/// Servicio de logging para la aplicación
class LoggingService {
  static LoggingService? _instance;
  static LoggingService get instance {
    _instance ??= LoggingService._internal();
    return _instance!;
  }

  LoggingService._internal();

  /// Lista de logs para debugging (en producción se podría enviar a un servicio externo)
  final List<_LogEntry> _logs = [];

  /// Registra un mensaje de log
  void log(LogLevel level, String message, {Object? error, StackTrace? stackTrace}) {
    final logEntry = _LogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      error: error,
      stackTrace: stackTrace,
    );
    
    _logs.add(logEntry);
    
    // Imprimir en consola para debugging
    _printToConsole(logEntry);
  }

  /// Registra un mensaje informativo
  void info(String message) {
    log(LogLevel.info, message);
  }

  /// Registra un mensaje de advertencia
  void warning(String message) {
    log(LogLevel.warning, message);
  }

  /// Registra un mensaje de error
  void error(String message, {Object? error, StackTrace? stackTrace}) {
    log(LogLevel.error, message, error: error, stackTrace: stackTrace);
  }

  /// Registra un mensaje de debug
  void debug(String message) {
    log(LogLevel.debug, message);
  }

  /// Imprime el log en la consola
  void _printToConsole(_LogEntry entry) {
    String levelPrefix;
    switch (entry.level) {
      case LogLevel.verbose:
        levelPrefix = '[VERBOSE]';
        break;
      case LogLevel.debug:
        levelPrefix = '[DEBUG]';
        break;
      case LogLevel.info:
        levelPrefix = '[INFO]';
        break;
      case LogLevel.warning:
        levelPrefix = '[WARNING]';
        break;
      case LogLevel.error:
        levelPrefix = '[ERROR]';
        break;
    }
    
    print('$levelPrefix ${entry.timestamp}: ${entry.message}');
    if (entry.error != null) {
      print('Error: ${entry.error}');
    }
    if (entry.stackTrace != null) {
      print('Stack trace: ${entry.stackTrace}');
    }
  }

  /// Obtiene los logs registrados
  List<_LogEntry> getLogs() {
    return List.unmodifiable(_logs);
  }

  /// Limpia los logs
  void clearLogs() {
    _logs.clear();
  }

  /// Obtiene logs de un nivel específico
  List<_LogEntry> getLogsWithLevel(LogLevel level) {
    return _logs.where((entry) => entry.level == level).toList();
  }
}

/// Clase interna para representar una entrada de log
class _LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final Object? error;
  final StackTrace? stackTrace;

  _LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.error,
    this.stackTrace,
  });
}