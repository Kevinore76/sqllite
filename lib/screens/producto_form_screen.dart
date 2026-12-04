import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import '../models/producto.dart';
import '../models/proveedor.dart';
import '../routes/app_routes.dart';
import '../services/database_service.dart';
import '../widgets/app_snack.dart';
import '../widgets/empty_state.dart';

/// Formulario para registrar o editar un producto.
/// Si recibe un [producto], entra en modo edicion.
class ProductoFormScreen extends StatefulWidget {
  final Producto? producto;

  const ProductoFormScreen({super.key, this.producto});

  @override
  State<ProductoFormScreen> createState() => _ProductoFormScreenState();
}

class _ProductoFormScreenState extends State<ProductoFormScreen> {
  final _db = DatabaseService.instance;
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _precioCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();

  List<Proveedor> _proveedores = [];
  int? _proveedorId;
  bool _cargando = true;
  bool _guardando = false;

  bool get _esEdicion => widget.producto != null;

  @override
  void initState() {
    super.initState();
    final p = widget.producto;
    if (p != null) {
      _nombreCtrl.text = p.nombre;
      _precioCtrl.text =
          p.precio % 1 == 0 ? p.precio.toStringAsFixed(0) : p.precio.toString();
      _stockCtrl.text = '${p.stock}';
      _proveedorId = p.proveedorId;
    }
    _cargarProveedores();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _precioCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarProveedores() async {
    try {
      final lista = await _db.obtenerProveedores();
      if (!mounted) return;
      setState(() {
        _proveedores = lista;
        _cargando = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _cargando = false);
      AppSnack.error(context, 'No se pudieron cargar los proveedores.');
    }
  }

  Future<void> _registrarProveedor() async {
    await Navigator.pushNamed(context, AppRoutes.proveedorForm);
    if (!mounted) return;
    setState(() => _cargando = true);
    await _cargarProveedores();
  }

  Future<void> _guardar() async {
    // validate() ejecuta todos los validator; si alguno falla, no se guarda.
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final producto = Producto(
      id: widget.producto?.id,
      nombre: _nombreCtrl.text.trim(),
      precio: double.parse(_precioCtrl.text.trim().replaceAll(',', '.')),
      stock: int.parse(_stockCtrl.text.trim()),
      proveedorId: _proveedorId!,
    );

    try {
      if (_esEdicion) {
        await _db.actualizarProducto(producto);
      } else {
        await _db.insertarProducto(producto);
      }
      if (!mounted) return;
      AppSnack.exito(
        context,
        _esEdicion
            ? 'Producto actualizado correctamente'
            : 'Producto registrado correctamente',
      );
      Navigator.pop(context, true); // true = "hubo cambios, recarga la lista"
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      AppSnack.error(context, 'No se pudo guardar el producto. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTheme.appBar(_esEdicion ? 'Editar producto' : 'Nuevo producto'),
      body: _contenido(),
    );
  }

  Widget _contenido() {
    if (_cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    // Un producto necesita un proveedor existente.
    if (_proveedores.isEmpty) {
      return EmptyState(
        icono: Icons.local_shipping_outlined,
        titulo: 'Primero registra un proveedor',
        mensaje: 'Cada producto debe estar asociado a un proveedor existente.',
        textoBoton: 'Registrar proveedor',
        onPressed: _registrarProveedor,
      );
    }

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 600),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            elevation: 2,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _nombreCtrl,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: AppTheme.campo(
                          'Nombre del producto', Icons.inventory_2_outlined),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Ingresa el nombre del producto'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _precioCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                      ],
                      decoration:
                          AppTheme.campo('Precio unitario', Icons.attach_money),
                      validator: (v) {
                        final texto = (v ?? '').trim().replaceAll(',', '.');
                        if (texto.isEmpty) return 'Ingresa el precio';
                        final numero = double.tryParse(texto);
                        if (numero == null) return 'Ingresa un número válido';
                        if (numero <= 0) return 'El precio debe ser mayor a 0';
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _stockCtrl,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: AppTheme.campo(
                          'Stock disponible', Icons.layers_outlined),
                      validator: (v) {
                        final texto = (v ?? '').trim();
                        if (texto.isEmpty) return 'Ingresa el stock';
                        if (int.tryParse(texto) == null) {
                          return 'Ingresa un número entero';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: _proveedorId,
                      isExpanded: true,
                      decoration: AppTheme.campo(
                          'Proveedor', Icons.local_shipping_outlined),
                      items: _proveedores
                          .map(
                            (p) => DropdownMenuItem<int>(
                              value: p.id,
                              child: Text(p.nombre,
                                  overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (valor) => setState(() => _proveedorId = valor),
                      validator: (v) =>
                          v == null ? 'Selecciona un proveedor' : null,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: _guardando ? null : _guardar,
                        icon: _guardando
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(_esEdicion ? 'Guardar cambios' : 'Registrar'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
