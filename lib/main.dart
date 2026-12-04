import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';

Future<void> main() async {
  // Necesario cuando hacemos algo asincrono antes de runApp.
  WidgetsFlutterBinding.ensureInitialized();

  // En Chrome (web) sqflite no existe de forma nativa: se usa una version
  // de SQLite compilada a WebAssembly (sqlite3.wasm) que guarda los datos
  // en el navegador. En Android / iOS se usa el sqflite normal.
  if (kIsWeb) {
    databaseFactory = databaseFactoryFfiWebNoWebWorker;
  }

  runApp(const InventarioApp());
}

class InventarioApp extends StatelessWidget {
  const InventarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.claro,
      initialRoute: AppRoutes.dashboard,
      onGenerateRoute: AppRoutes.generar,
    );
  }
}
