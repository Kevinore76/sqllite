import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/producto.dart';
import 'etiqueta_info.dart';

/// Tarjeta que muestra un producto: nombre, proveedor, precio y stock,
/// con botones para editar y eliminar.
class ProductoCard extends StatelessWidget {
  final Producto producto;
  final VoidCallback onEditar;
  final VoidCallback onEliminar;

  const ProductoCard({
    super.key,
    required this.producto,
    required this.onEditar,
    required this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    // El color del stock avisa visualmente si se esta agotando.
    final Color colorStock;
    if (producto.stock == 0) {
      colorStock = AppTheme.peligro;
    } else if (producto.stock <= 5) {
      colorStock = AppTheme.advertencia;
    } else {
      colorStock = AppTheme.exito;
    }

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
              backgroundColor: AppTheme.primario.withValues(alpha: 0.12),
              child: const Icon(Icons.inventory_2_outlined,
                  color: AppTheme.primario),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.local_shipping_outlined,
                          size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          producto.proveedorNombre ?? 'Sin proveedor',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.grey.shade700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      EtiquetaInfo(
                        icono: Icons.attach_money,
                        texto: producto.precioFormateado,
                        color: AppTheme.primario,
                      ),
                      EtiquetaInfo(
                        icono: Icons.layers_outlined,
                        texto: 'Stock: ${producto.stock}',
                        color: colorStock,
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
