import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'configuracion_service.dart';
import '../../domain/entities/usuario.dart';

/// Servicio de autenticación seguro para la aplicación
class AutenticacionService {
  static AutenticacionService? _instance;
  static AutenticacionService get instance {
    _instance ??= AutenticacionService._internal();
    return _instance!;
  }

  AutenticacionService._internal();

  // Usuarios predefinidos con contraseñas encriptadas
  final Map<String, _UsuarioCredenciales> _usuarios = {
    'admin': _UsuarioCredenciales(
      nombre: 'Admin',
      rol: RolUsuario.admin,
      contrasenaHash: _hashContrasena('admin123'), // Contraseña por defecto para admin
    ),
    'ana': _UsuarioCredenciales(
      nombre: 'Ana',
      rol: RolUsuario.garzon,
      contrasenaHash: _hashContrasena('ana123'), // Contraseña por defecto para Ana
    ),
    'luis': _UsuarioCredenciales(
      nombre: 'Luis',
      rol: RolUsuario.garzon,
      contrasenaHash: _hashContrasena('luis123'), // Contraseña por defecto para Luis
    ),
  };

  /// Autentica a un usuario con nombre de usuario y contraseña
  Future<Usuario?> autenticar(String usuario, String contrasena) async {
    final credenciales = _usuarios[usuario.toLowerCase()];
    
    if (credenciales != null && credenciales.contrasenaHash == _hashContrasena(contrasena)) {
      // Guardar el último usuario que inició sesión
      await ConfiguracionService.instance.setUltimoUsuario(credenciales.nombre);
      
      return Usuario(nombre: credenciales.nombre, rol: credenciales.rol);
    }
    
    return null; // Autenticación fallida
  }

  /// Registra un nuevo usuario (solo para administradores)
  Future<bool> registrarUsuario(String nombre, String contrasena, RolUsuario rol) async {
    final nombreLower = nombre.toLowerCase();
    
    // Validar que el nombre no esté vacío y no exista
    if (nombre.isEmpty || _usuarios.containsKey(nombreLower)) {
      return false;
    }
    
    // Validar la contraseña (mínimo 6 caracteres)
    if (contrasena.length < 6) {
      return false;
    }
    
    _usuarios[nombreLower] = _UsuarioCredenciales(
      nombre: nombre,
      rol: rol,
      contrasenaHash: _hashContrasena(contrasena),
    );
    
    return true;
  }

  /// Cambia la contraseña de un usuario
  Future<bool> cambiarContrasena(String usuario, String contrasenaActual, String nuevaContrasena) async {
    final credenciales = _usuarios[usuario.toLowerCase()];
    
    if (credenciales != null && credenciales.contrasenaHash == _hashContrasena(contrasenaActual)) {
      // Validar nueva contraseña
      if (nuevaContrasena.length < 6) {
        return false;
      }
      
      credenciales.contrasenaHash = _hashContrasena(nuevaContrasena);
      return true;
    }
    
    return false;
  }

  /// Verifica si un usuario existe
  bool existeUsuario(String usuario) {
    return _usuarios.containsKey(usuario.toLowerCase());
  }

  /// Obtiene la lista de usuarios (solo para administradores)
  List<Usuario> obtenerUsuarios() {
    return _usuarios.values.map((cred) => Usuario(nombre: cred.nombre, rol: cred.rol)).toList();
  }

  /// Elimina un usuario (solo para administradores)
  bool eliminarUsuario(String usuario) {
    if (usuario.toLowerCase() == 'admin') {
      // No se puede eliminar el admin principal
      return false;
    }
    
    return _usuarios.remove(usuario.toLowerCase()) != null;
  }

  /// Hash de contraseña usando SHA256
  static String _hashContrasena(String contrasena) {
    final bytes = utf8.encode(contrasena);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }
}

/// Clase interna para almacenar credenciales de usuario
class _UsuarioCredenciales {
  String nombre;
  RolUsuario rol;
  String contrasenaHash;

  _UsuarioCredenciales({
    required this.nombre,
    required this.rol,
    required this.contrasenaHash,
  });
}