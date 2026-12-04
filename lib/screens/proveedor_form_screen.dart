import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/proveedor.dart';
import '../services/database_service.dart';
import '../widgets/app_snack.dart';

/// Formulario para registrar o editar un proveedor.
/// Si recibe un [proveedor], entra en modo edicion.
class ProveedorFormScreen extends StatefulWidget {
  final Proveedor? proveedor;

  const ProveedorFormScreen({super.key, this.proveedor});

  @override
  State<ProveedorFormScreen> createState() => _ProveedorFormScreenState();
}

class _ProveedorFormScreenState extends State<ProveedorFormScreen> {
  final _db = DatabaseService.instance;
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();

  bool _guardando = false;

  bool get _esEdicion => widget.proveedor != null;

  // Formato basico de correo: algo@dominio.ext
  static final RegExp _regexCorreo = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void initState() {
    super.initState();
    final p = widget.proveedor;
    if (p != null) {
      _nombreCtrl.text = p.nombre;
      _telefonoCtrl.text = p.telefono ?? '';
      _correoCtrl.text = p.correo ?? '';
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _telefonoCtrl.dispose();
    _correoCtrl.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _guardando = true);

    final telefono = _telefonoCtrl.text.trim();
    final correo = _correoCtrl.text.trim();

    final proveedor = Proveedor(
      id: widget.proveedor?.id,
      nombre: _nombreCtrl.text.trim(),
      // Si el campo queda vacio guardamos NULL en la base de datos.
      telefono: telefono.isEmpty ? null : telefono,
      correo: correo.isEmpty ? null : correo,
    );

    try {
      if (_esEdicion) {
        await _db.actualizarProveedor(proveedor);
      } else {
        await _db.insertarProveedor(proveedor);
      }
      if (!mounted) return;
      AppSnack.exito(
        context,
        _esEdicion
            ? 'Proveedor actualizado correctamente'
            : 'Proveedor registrado correctamente',
      );
      Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _guardando = false);
      AppSnack.error(context, 'No se pudo guardar el proveedor. Intenta de nuevo.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppTheme.appBar(_esEdicion ? 'Editar proveedor' : 'Nuevo proveedor'),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _nombreCtrl,
                        textCapitalization: TextCapitalization.words,
                        decoration: AppTheme.campo(
                            'Nombre o razón social', Icons.business_outlined),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Ingresa el nombre del proveedor'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _telefonoCtrl,
                        keyboardType: TextInputType.phone,
                        decoration: AppTheme.campo(
                          'Teléfono',
                          Icons.phone_outlined,
                          ayuda: 'Opcional',
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _correoCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: AppTheme.campo(
                          'Correo electrónico',
                          Icons.email_outlined,
                          ayuda: 'Opcional',
                        ),
                        validator: (v) {
                          final texto = (v ?? '').trim();
                          if (texto.isEmpty) return null; // es opcional
                          return _regexCorreo.hasMatch(texto)
                              ? null
                              : 'Ingresa un correo válido (ej: nombre@correo.com)';
                        },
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
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.save_outlined),
                          label: Text(
                              _esEdicion ? 'Guardar cambios' : 'Registrar'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
