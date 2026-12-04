import 'package:flutter/material.dart';

/// Tema visual de toda la aplicacion: paleta de colores, fondo y estilos
/// reutilizables. Asi los colores se cambian en UN solo lugar.
class AppTheme {
  AppTheme._(); // Constructor privado: esta clase solo agrupa valores estaticos.

  // ---- Paleta de colores ----
  static const Color primario = Color(0xFF3949AB); // azul indigo
  static const Color secundario = Color(0xFF00897B); // verde azulado
  static const Color fondo = Color(0xFFF4F6FB); // gris azulado muy claro
  static const Color exito = Color(0xFF2E7D32); // verde
  static const Color advertencia = Color(0xFFEF6C00); // naranja
  static const Color peligro = Color(0xFFC62828); // rojo

  /// Tema claro con Material 3.
  static ThemeData get claro {
    final esquema = ColorScheme.fromSeed(
      seedColor: primario,
      secondary: secundario,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      scaffoldBackgroundColor: fondo,
    );
  }

  /// AppBar con el mismo estilo en todas las pantallas.
  static AppBar appBar(String titulo) {
    return AppBar(
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
      backgroundColor: primario,
      foregroundColor: Colors.white,
      centerTitle: true,
      elevation: 0,
    );
  }

  /// Decoracion uniforme para los campos de los formularios.
  static InputDecoration campo(String etiqueta, IconData icono, {String? ayuda}) {
    return InputDecoration(
      labelText: etiqueta,
      helperText: ayuda,
      prefixIcon: Icon(icono),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primario, width: 2),
      ),
    );
  }
}
