
import 'package:flutter/foundation.dart';

import 'package:calculadora_propinas/core/utils/logging_service.dart';

/// Tipo de manejador para excepciones no capturadas
typedef ErrorHandler = void Function(Object error, StackTrace stackTrace);

/// Servicio global para manejo de errores
class GlobalErrorHandler {
  static GlobalErrorHandler? _instance;
  static GlobalErrorHandler get instance {
    _instance ??= GlobalErrorHandler._internal();
    return _instance!;
  }

  GlobalErrorHandler._internal();

  /// Manejador de errores global para Flutter
  static void initGlobalErrorHandlers() {
    FlutterError.onError = (FlutterErrorDetails details) {
      _logError('Flutter Error', details.exception, details.stack);
    };

    // Manejar excepciones no capturadas
    PlatformDispatcher.instance.onError = (error, stack) {
      _logError('Uncaught Error', error, stack);
      return true; // Indica que el error fue manejado
    };
  }

  /// Registra un error en el sistema de logging
  static void _logError(String type, Object error, StackTrace? stackTrace) {
    LoggingService.instance.error(
      '$type: $error',
      error: error,
      stackTrace: stackTrace,
    );
  }

  /// Maneja una excepcion especifica
  void handleError(Object error, [StackTrace? stackTrace]) {
    _logError('Handled Error', error, stackTrace);

    // Aqui podrias implementar logica adicional como:
    // - Enviar el error a un servicio de reporte remoto
    // - Mostrar un mensaje amigable al usuario
    // - Registrar metricas de errores
  }

  /// Envuelve una operacion con manejo de errores
  Future<T> safeExecute<T>(Future<T> Function() operation) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
      rethrow; // Re-lanzar para que el llamador pueda manejarlo tambien
    }
  }

  /// Ejecuta una operacion con manejo de errores (version sincronica)
  T safeExecuteSync<T>(T Function() operation) {
    try {
      return operation();
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
      rethrow; // Re-lanzar para que el llamador pueda manejarlo tambien
    }
  }
}

/// Extension para facilitar el manejo de errores
extension SafeExecutionExtension on Object {
  /// Ejecuta una operacion con manejo de errores
  Future<T> safeExecute<T>(Future<T> Function() operation) {
    return GlobalErrorHandler.instance.safeExecute(operation);
  }

  /// Ejecuta una operacion con manejo de errores (version sincronica)
  T safeExecuteSync<T>(T Function() operation) {
    return GlobalErrorHandler.instance.safeExecuteSync(operation);
  }
}
