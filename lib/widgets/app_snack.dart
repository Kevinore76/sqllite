import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Mensajes (SnackBar) de confirmacion y de error con estilo uniforme.
class AppSnack {
  AppSnack._();

  static void exito(BuildContext context, String mensaje) {
    _mostrar(context, mensaje, AppTheme.exito, Icons.check_circle_outline);
  }

  static void error(BuildContext context, String mensaje) {
    _mostrar(context, mensaje, AppTheme.peligro, Icons.error_outline);
  }

  static void _mostrar(
    BuildContext context,
    String mensaje,
    Color color,
    IconData icono,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: color,
          duration: const Duration(seconds: 4),
          content: Row(
            children: [
              Icon(icono, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(mensaje)),
            ],
          ),
        ),
      );
  }
}
