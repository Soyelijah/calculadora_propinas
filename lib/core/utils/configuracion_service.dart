import 'package:shared_preferences/shared_preferences.dart';

/// Clase para manejar la configuración de la aplicación
class ConfiguracionService {
  static const String _porcentajeTransbankKey = 'porcentaje_transbank';
  static const String _porcentajeCocinaKey = 'porcentaje_cocina';
  static const String _ultimaSesionKey = 'ultima_sesion_usuario';
  static const String _modoOscuroKey = 'modo_oscuro';

  late SharedPreferences _prefs;

  // Valores por defecto
  static const double _defaultPorcentajeTransbank = 3.5;
  static const double _defaultPorcentajeCocina = 10.0;

  ConfiguracionService._internal();

  static late final ConfiguracionService _instance = ConfiguracionService._internal();
  static ConfiguracionService get instance => _instance;

  /// Inicializa el servicio con SharedPreferences
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Obtiene el porcentaje predeterminado de Transbank
  double getPorcentajeTransbank() {
    return _prefs.getDouble(_porcentajeTransbankKey) ?? _defaultPorcentajeTransbank;
  }

  /// Guarda el porcentaje de Transbank
  Future<bool> setPorcentajeTransbank(double porcentaje) {
    return _prefs.setDouble(_porcentajeTransbankKey, porcentaje);
  }

  /// Obtiene el porcentaje predeterminado de Cocina
  double getPorcentajeCocina() {
    return _prefs.getDouble(_porcentajeCocinaKey) ?? _defaultPorcentajeCocina;
  }

  /// Guarda el porcentaje de Cocina
  Future<bool> setPorcentajeCocina(double porcentaje) {
    return _prefs.setDouble(_porcentajeCocinaKey, porcentaje);
  }

  /// Obtiene el nombre del último usuario que inició sesión
  String getUltimoUsuario() {
    return _prefs.getString(_ultimaSesionKey) ?? '';
  }

  /// Guarda el nombre del usuario que inició sesión
  Future<bool> setUltimoUsuario(String nombre) {
    return _prefs.setString(_ultimaSesionKey, nombre);
  }

  /// Obtiene si la aplicación está en modo oscuro
  bool getModoOscuro() {
    return _prefs.getBool(_modoOscuroKey) ?? false;
  }

  /// Establece el modo oscuro
  Future<bool> setModoOscuro(bool activado) {
    return _prefs.setBool(_modoOscuroKey, activado);
  }

  /// Restaura la configuración a los valores predeterminados
  Future<void> restaurarValoresPredeterminados() async {
    await _prefs.remove(_porcentajeTransbankKey);
    await _prefs.remove(_porcentajeCocinaKey);
    await _prefs.remove(_ultimaSesionKey);
  }
}