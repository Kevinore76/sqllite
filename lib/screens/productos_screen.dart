import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/producto.dart';
import '../routes/app_routes.dart';
import '../services/database_service.dart';
import '../widgets/app_snack.dart';
import '../widgets/empty_state.dart';
import '../widgets/producto_card.dart';

/// Listado de productos con busqueda por nombre, editar y eliminar.
class ProductosScreen extends StatefulWidget {
  const ProductosScreen({super.key});

  @override
  State<ProductosScreen> createState() => _ProductosScreenState();
}

class _ProductosScreenState extends State<ProductosScreen> {
  final _db = DatabaseService.instance;
  final _busquedaCtrl = TextEditingController();

  late Future<List<Producto>> _futuro;
  String _filtro = '';

  @override
  void initState() {
    super.initState();
    _futuro = _db.obtenerProductos();
  }

  @override
  void dispose() {
    _busquedaCtrl.dispose();
    super.dispose();
  }

  /// Vuelve a consultar la base de datos y reconstruye la lista.
  void _recargar() {
    setState(() {
      _futuro = _db.obtenerProductos(filtro: _filtro);
    });
  }

  Future<void> _abrirFormulario([Producto? producto]) async {
    final guardado = await Navigator.pushNamed(
      context,
      AppRoutes.productoForm,
      arguments: producto,
    );
    if (!mounted) return;
    if (guardado == true) _recargar();
  }

  Future<void> _eliminar(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text(
          '¿Seguro que deseas eliminar "${producto.nombre}"? '
          'Esta acción no se puede deshacer.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppTheme.peligro),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    try {
      await _db.eliminarProducto(producto.id!);
      if (!mounted) return;
      AppSnack.exito(context, 'Producto eliminado correctamente');
      _recargar();
    } catch (_) {
      if (!mounted) return;
      AppSnack.error(context, 'No se pudo eliminar el producto. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTheme.appBar('Productos'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo producto'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: TextField(
                  controller: _busquedaCtrl,
                  decoration: AppTheme.campo('Buscar por nombre', Icons.search)
                      .copyWith(
                    suffixIcon: _busquedaCtrl.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: 'Limpiar',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _busquedaCtrl.clear();
                              _filtro = '';
                              _recargar();
                            },
                          ),
                  ),
                  onChanged: (valor) {
                    _filtro = valor.trim();
                    _recargar();
                  },
                ),
              ),
              Expanded(
                child: FutureBuilder<List<Producto>>(
                  future: _futuro,
                  builder: (context, snap) {
                    // Si ya hay datos (aunque se este recargando) los mostramos:
                    // asi la lista no parpadea mientras se escribe en el buscador.
                    if (snap.hasData) {
                      final productos = snap.data!;

                      if (productos.isEmpty) {
                        return _filtro.isEmpty
                            ? EmptyState(
                                icono: Icons.inventory_2_outlined,
                                titulo: 'Aún no hay productos',
                                mensaje:
                                    'Registra tu primer producto para empezar a '
                                    'controlar tu inventario.',
                                textoBoton: 'Registrar producto',
                                onPressed: () => _abrirFormulario(),
                              )
                            : const EmptyState(
                                icono: Icons.search_off,
                                titulo: 'Sin resultados',
                                mensaje:
                                    'No se encontraron productos con ese nombre.',
                              );
                      }

                      return ListView.builder(
                        // Espacio abajo para que el boton flotante no tape la ultima tarjeta.
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: productos.length,
                        itemBuilder: (context, i) {
                          final p = productos[i];
                          return ProductoCard(
                            producto: p,
                            onEditar: () => _abrirFormulario(p),
                            onEliminar: () => _eliminar(p),
                          );
                        },
                      );
                    }

                    if (snap.hasError) {
                      return EmptyState(
                        icono: Icons.error_outline,
                        titulo: 'Ocurrió un error',
                        mensaje: 'No se pudieron cargar los productos.',
                        textoBoton: 'Reintentar',
                        onPressed: _recargar,
                      );
                    }

                    return const Center(child: CircularProgressIndicator());
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
