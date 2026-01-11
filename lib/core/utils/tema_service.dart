import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Servicio para gestionar temas (modo claro/oscuro)
class TemaService extends ChangeNotifier {
  static TemaService? _instance;
  static TemaService get instance {
    _instance ??= TemaService._internal();
    return _instance!;
  }

  TemaService._internal();

  static const String _temaKey = 'tema_seleccionado';
  static const String _modoOscuroKey = 'modo_oscuro';

  ThemeMode _themeMode = ThemeMode.system;
  bool _modoOscuro = false;

  ThemeMode get themeMode => _themeMode;
  bool get modoOscuro => _modoOscuro;

  /// Inicializa el servicio con los valores guardados
  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    
    final temaGuardado = prefs.getString(_temaKey) ?? 'system';
    final modoOscuroGuardado = prefs.getBool(_modoOscuroKey) ?? false;
    
    switch (temaGuardado) {
      case 'light':
        _themeMode = ThemeMode.light;
        break;
      case 'dark':
        _themeMode = ThemeMode.dark;
        break;
      default:
        _themeMode = ThemeMode.system;
    }
    
    _modoOscuro = modoOscuroGuardado;
  }

  /// Establece el modo del tema
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    
    final prefs = await SharedPreferences.getInstance();
    String temaString;
    
    switch (mode) {
      case ThemeMode.light:
        temaString = 'light';
        break;
      case ThemeMode.dark:
        temaString = 'dark';
        break;
      default:
        temaString = 'system';
    }
    
    await prefs.setString(_temaKey, temaString);
    notifyListeners();
  }

  /// Activa o desactiva el modo oscuro
  Future<void> toggleModoOscuro() async {
    _modoOscuro = !_modoOscuro;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_modoOscuroKey, _modoOscuro);
    notifyListeners();
  }

  /// Establece el modo oscuro directamente
  Future<void> setModoOscuro(bool activado) async {
    _modoOscuro = activado;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_modoOscuroKey, activado);
    notifyListeners();
  }

  /// Obtiene el tema actual basado en las preferencias
  ThemeData getTemaActual() {
    if (_modoOscuro) {
      return ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        primaryColor: Colors.blue[700],
        colorScheme: const ColorScheme.dark(
          primary: Colors.blue,
          secondary: Colors.orange,
        ),
        useMaterial3: true,
      );
    } else {
      return ThemeData(
        brightness: Brightness.light,
        primarySwatch: Colors.blue,
        primaryColor: Colors.blue[700],
        colorScheme: const ColorScheme.light(
          primary: Colors.blue,
          secondary: Colors.orange,
        ),
        useMaterial3: true,
      );
    }
  }
}