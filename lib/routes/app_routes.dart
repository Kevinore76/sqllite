import 'package:flutter/material.dart';

import '../models/producto.dart';
import '../models/proveedor.dart';
import '../screens/dashboard_screen.dart';
import '../screens/producto_form_screen.dart';
import '../screens/productos_screen.dart';
import '../screens/proveedor_form_screen.dart';
import '../screens/proveedores_screen.dart';

/// Nombres de las rutas y la funcion que decide que pantalla abrir.
class AppRoutes {
  AppRoutes._();

  static const String dashboard = '/';
  static const String productos = '/productos';
  static const String productoForm = '/productos/form';
  static const String proveedores = '/proveedores';
  static const String proveedorForm = '/proveedores/form';

  /// Se usa en MaterialApp(onGenerateRoute: AppRoutes.generar).
  /// Los formularios reciben por `arguments` el objeto a editar
  /// (o null si es un registro nuevo).
  static Route<dynamic> generar(RouteSettings settings) {
    switch (settings.name) {
      case productos:
        return _ruta(const ProductosScreen(), settings);
      case productoForm:
        final producto = settings.arguments as Producto?;
        return _ruta(ProductoFormScreen(producto: producto), settings);
      case proveedores:
        return _ruta(const ProveedoresScreen(), settings);
      case proveedorForm:
        final proveedor = settings.arguments as Proveedor?;
        return _ruta(ProveedorFormScreen(proveedor: proveedor), settings);
      case dashboard:
      default:
        return _ruta(const DashboardScreen(), settings);
    }
  }

  static MaterialPageRoute<dynamic> _ruta(
    Widget pantalla,
    RouteSettings settings,
  ) {
    return MaterialPageRoute(builder: (_) => pantalla, settings: settings);
  }
}
