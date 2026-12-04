import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../routes/app_routes.dart';
import '../services/database_service.dart';
import '../widgets/stat_card.dart';

/// Pantalla principal: identidad de la app, totales y accesos rapidos.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _db = DatabaseService.instance;

  // Resultado: [totalProductos, totalProveedores]
  late Future<List<int>> _totales;

  @override
  void initState() {
    super.initState();
    _totales = _consultarTotales();
  }

  Future<List<int>> _consultarTotales() {
    // Future.wait ejecuta las dos consultas a la vez y espera a ambas.
    return Future.wait([_db.contarProductos(), _db.contarProveedores()]);
  }

  /// Abre una pantalla y, al volver, refresca los totales.
  Future<void> _irA(String ruta) async {
    await Navigator.pushNamed(context, ruta);
    if (!mounted) return;
    setState(() => _totales = _consultarTotales());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // En pantallas grandes el contenido no se estira de lado a lado.
            constraints: const BoxConstraints(maxWidth: 900),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _encabezado(context),
                  const SizedBox(height: 20),
                  Text(
                    'Resumen',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  FutureBuilder<List<int>>(
                    future: _totales,
                    builder: (context, snap) {
                      final cargando = !snap.hasData && !snap.hasError;
                      final productos =
                          snap.hasData ? '${snap.data![0]}' : (cargando ? '...' : '-');
                      final proveedores =
                          snap.hasData ? '${snap.data![1]}' : (cargando ? '...' : '-');

                      return Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icono: Icons.inventory_2_outlined,
                              titulo: 'Productos',
                              valor: productos,
                              color: AppTheme.primario,
                              onTap: () => _irA(AppRoutes.productos),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: StatCard(
                              icono: Icons.local_shipping_outlined,
                              titulo: 'Proveedores',
                              valor: proveedores,
                              color: AppTheme.secundario,
                              onTap: () => _irA(AppRoutes.proveedores),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Accesos rápidos',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _acceso(
                    icono: Icons.inventory_2_outlined,
                    color: AppTheme.primario,
                    titulo: 'Productos',
                    subtitulo: 'Consulta, registra, edita y elimina productos',
                    onTap: () => _irA(AppRoutes.productos),
                  ),
                  _acceso(
                    icono: Icons.local_shipping_outlined,
                    color: AppTheme.secundario,
                    titulo: 'Proveedores',
                    subtitulo: 'Administra los proveedores y sus datos de contacto',
                    onTap: () => _irA(AppRoutes.proveedores),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Cabecera con el nombre / identidad visual de la app.
  Widget _encabezado(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primario, Color(0xFF5C6BC0)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.warehouse_outlined,
                color: Colors.white, size: 36),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Inventario',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Controla tus productos y proveedores en un solo lugar',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _acceso({
    required IconData icono,
    required Color color,
    required String titulo,
    required String subtitulo,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 1.5,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: color.withValues(alpha: 0.12),
          child: Icon(icono, color: color),
        ),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitulo),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }
}
