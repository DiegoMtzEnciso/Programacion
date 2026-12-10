import 'package:flutter/foundation.dart' show ValueNotifier;

class Usuario {
  final int id;
  final String nombre;
  final String correo;

  const Usuario({required this.id, required this.nombre, required this.correo});

  /// La contraseña nunca sale de la base de datos: no forma parte del modelo.
  factory Usuario.fromMap(Map<String, Object?> map) => Usuario(
        id: map['id'] as int,
        nombre: map['nombre'] as String,
        correo: map['correo'] as String,
      );

  static final _formatoCorreo = RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$');
  static bool esCorreoValido(String correo) =>
      _formatoCorreo.hasMatch(correo.trim());

  static const minimoPassword = 6;
}

/// Usuario con la sesión abierta (null = nadie ha iniciado sesión).
final sesionActual = ValueNotifier<Usuario?>(null);
