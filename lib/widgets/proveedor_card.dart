import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/proveedor.dart';
import 'etiqueta_info.dart';

/// Tarjeta que muestra un proveedor con sus datos de contacto
/// y botones para editar y eliminar.
class ProveedorCard extends StatelessWidget {
  final Proveedor proveedor;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const ProveedorCard({
    super.key,
    required this.proveedor,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    final tieneTelefono = (proveedor.telefono ?? '').isNotEmpty;
    final tieneCorreo = (proveedor.correo ?? '').isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppTheme.secundario.withValues(alpha: 0.12),
              child: const Icon(Icons.local_shipping_outlined,
                  color: AppTheme.secundario),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    proveedor.nombre,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  if (!tieneTelefono && !tieneCorreo)
                    Text(
                      'Sin datos de contacto',
                      style: TextStyle(color: Colors.grey.shade600),
                    )
                  else
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        if (tieneTelefono)
                          EtiquetaInfo(
                            icono: Icons.phone_outlined,
                            texto: proveedor.telefono!,
                            color: AppTheme.secundario,
                          ),
                        if (tieneCorreo)
                          EtiquetaInfo(
                            icono: Icons.email_outlined,
                            texto: proveedor.correo!,
                            color: AppTheme.primario,
                          ),
                      ],
                    ),
                ],
              ),
            ),
            Column(
              children: [
                IconButton(
                  tooltip: 'Editar',
                  onPressed: onEditar,
                  icon: const Icon(Icons.edit_outlined),
                  color: AppTheme.primario,
                ),
                IconButton(
                  tooltip: 'Eliminar',
                  onPressed: onEliminar,
                  icon: const Icon(Icons.delete_outline),
                  color: AppTheme.peligro,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
