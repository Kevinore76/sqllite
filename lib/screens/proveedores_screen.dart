import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/proveedor.dart';
import '../routes/app_routes.dart';
import '../services/database_service.dart';
import '../widgets/app_snack.dart';
import '../widgets/empty_state.dart';
import '../widgets/proveedor_card.dart';

/// Listado de proveedores con registrar, editar y eliminar.
class ProveedoresScreen extends StatefulWidget {
  const ProveedoresScreen({super.key});

  @override
  State<ProveedoresScreen> createState() => _ProveedoresScreenState();
}

class _ProveedoresScreenState extends State<ProveedoresScreen> {
  final _db = DatabaseService.instance;

  late Future<List<Proveedor>> _futuro;

  @override
  void initState() {
    super.initState();
    _futuro = _db.obtenerProveedores();
  }

  void _recargar() {
    setState(() {
      _futuro = _db.obtenerProveedores();
    });
  }

  Future<void> _abrirFormulario([Proveedor? proveedor]) async {
    final guardado = await Navigator.pushNamed(
      context,
      AppRoutes.proveedorForm,
      arguments: proveedor,
    );
    if (!mounted) return;
    if (guardado == true) _recargar();
  }

  Future<void> _eliminar(Proveedor proveedor) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar proveedor'),
        content: Text(
          '¿Seguro que deseas eliminar a "${proveedor.nombre}"? '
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
      await _db.eliminarProveedor(proveedor.id!);
      if (!mounted) return;
      AppSnack.exito(context, 'Proveedor eliminado correctamente');
      _recargar();
    } on ProveedorConProductosException catch (e) {
      // Integridad referencial: no se puede dejar productos huerfanos.
      if (!mounted) return;
      AppSnack.error(
        context,
        'No se puede eliminar "${proveedor.nombre}" porque tiene '
        '${e.cantidad} producto(s) asociado(s). '
        'Elimina o reasigna esos productos primero.',
      );
    } catch (_) {
      if (!mounted) return;
      AppSnack.error(context, 'No se pudo eliminar el proveedor. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTheme.appBar('Proveedores'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo proveedor'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: FutureBuilder<List<Proveedor>>(
            future: _futuro,
            builder: (context, snap) {
              if (snap.hasData) {
                final proveedores = snap.data!;

                if (proveedores.isEmpty) {
                  return EmptyState(
                    icono: Icons.local_shipping_outlined,
                    titulo: 'Aún no hay proveedores',
                    mensaje:
                        'Registra tu primer proveedor para poder asociarle productos.',
                    textoBoton: 'Registrar proveedor',
                    onPressed: () => _abrirFormulario(),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
                  itemCount: proveedores.length,
                  itemBuilder: (context, i) {
                    final p = proveedores[i];
                    return ProveedorCard(
                      proveedor: p,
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
                  mensaje: 'No se pudieron cargar los proveedores.',
                  textoBoton: 'Reintentar',
                  onPressed: _recargar,
                );
              }

              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}
