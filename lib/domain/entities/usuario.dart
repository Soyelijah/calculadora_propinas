import 'package:equatable/equatable.dart';

/// Enum para los roles de usuario
enum RolUsuario { admin, garzon }

/// Entidad que representa un usuario del sistema
class Usuario extends Equatable {
  final String nombre;
  final RolUsuario rol;

  const Usuario({
    required this.nombre,
    required this.rol,
  });

  @override
  List<Object?> get props => [nombre, rol];

  /// Valida que el nombre no esté vacío
  bool get isValid => nombre.trim().isNotEmpty;

  /// Crea una copia con nuevos valores
  Usuario copyWith({
    String? nombre,
    RolUsuario? rol,
  }) {
    return Usuario(
      nombre: nombre ?? this.nombre,
      rol: rol ?? this.rol,
    );
  }

  /// Verifica si el usuario es administrador
  bool get isAdmin => rol == RolUsuario.admin;

  /// Verifica si el usuario es garzón
  bool get isGarzon => rol == RolUsuario.garzon;
}