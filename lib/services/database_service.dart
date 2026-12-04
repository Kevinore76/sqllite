import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';
import '../models/proveedor.dart';

class ProveedorConProductosException implements Exception {
  final int cantidad;
  const ProveedorConProductosException(this.cantidad);

  @override
  String toString() => 'El proveedor tiene $cantidad producto(s) asociado(s)';
}

class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Future<Database>? _dbFuture;

  Future<Database> get database => _dbFuture ??= _abrir();

  Future<Database> _abrir() async {
    final ruta = join(await getDatabasesPath(), 'inventario.db');

    return openDatabase(
      ruta,
      version: 1,

      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE proveedores (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            telefono TEXT,
            correo TEXT
          )
        ''');

        await db.execute('''
          CREATE TABLE productos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL,
            precio REAL NOT NULL,
            stock INTEGER NOT NULL,
            proveedor_id INTEGER NOT NULL,
            FOREIGN KEY (proveedor_id) REFERENCES proveedores(id)
              ON DELETE RESTRICT
          )
        ''');

        // Datos de ejemplo: se cargan SOLO la primera vez que se crea la BD.
        await _cargarDatosDeEjemplo(db);
      },
    );
  }

  /// Inserta proveedores y productos de ejemplo para que la app no
  /// arranque vacia. Como la tabla esta recien creada, los ids de los
  /// proveedores son 1, 2, 3, 4 y 5 en el orden en que se insertan.
  Future<void> _cargarDatosDeEjemplo(Database db) async {
    final batch = db.batch();

    // --- Proveedores (id 1 a 5) ---
    batch.insert('proveedores', {
      'nombre': 'Distribuidora Andina S.A.S.',
      'telefono': '3101234567',
      'correo': 'ventas@andina.com',
    }); // id 1
    batch.insert('proveedores', {
      'nombre': 'TecnoSur Ltda.',
      'telefono': '3209876543',
      'correo': 'contacto@tecnosur.com',
    }); // id 2
    batch.insert('proveedores', {
      'nombre': 'Papelería El Estudiante',
      'telefono': '3004567890',
      'correo': null, // el correo es opcional
    }); // id 3
    batch.insert('proveedores', {
      'nombre': 'Alimentos La Cosecha',
      'telefono': null, // el telefono es opcional
      'correo': 'pedidos@lacosecha.co',
    }); // id 4
    batch.insert('proveedores', {
      'nombre': 'Ferretería Central',
      'telefono': '3157654321',
      'correo': 'info@ferrecentral.com',
    }); // id 5

    // --- Productos (proveedor_id apunta a los ids de arriba) ---
    void producto(String nombre, double precio, int stock, int proveedorId) {
      batch.insert('productos', {
        'nombre': nombre,
        'precio': precio,
        'stock': stock,
        'proveedor_id': proveedorId,
      });
    }

    producto('Arroz 500 g', 2800, 120, 4);
    producto('Aceite vegetal 1 L', 11500, 45, 4);
    producto('Lentejas 500 g', 3200, 4, 4); // stock bajo (naranja)
    producto('Mouse inalámbrico', 35000, 18, 2);
    producto('Teclado USB', 48000, 12, 2);
    producto('Memoria USB 32 GB', 28000, 0, 2); // agotado (rojo)
    producto('Cuaderno cuadriculado', 6500, 80, 3);
    producto('Lapicero azul', 1200, 3, 3); // stock bajo (naranja)
    producto('Martillo 16 oz', 24000, 15, 5);
    producto('Gaseosa 1.5 L', 4500, 60, 1);

    await batch.commit(noResult: true);
  }

  // ------------------------------------------------------------------
  // Proveedores (CRUD)
  // ------------------------------------------------------------------
  Future<List<Proveedor>> obtenerProveedores({String filtro = ''}) async {
    final db = await database;
    final filas = await db.query(
      'proveedores',
      where: 'nombre LIKE ?',
      whereArgs: ['%$filtro%'],
      orderBy: 'nombre COLLATE NOCASE',
    );
    return filas.map(Proveedor.fromMap).toList();
  }

  Future<int> insertarProveedor(Proveedor proveedor) async {
    final db = await database;
    final datos = proveedor.toMap()..remove('id'); // el id lo genera SQLite
    return db.insert('proveedores', datos);
  }

  Future<int> actualizarProveedor(Proveedor proveedor) async {
    final db = await database;
    return db.update(
      'proveedores',
      proveedor.toMap(),
      where: 'id = ?',
      whereArgs: [proveedor.id],
    );
  }

  /// Elimina un proveedor SOLO si no tiene productos asociados.
  /// Si los tiene, lanza [ProveedorConProductosException].
  Future<void> eliminarProveedor(int id) async {
    final db = await database;
    final cantidad = await contarProductosDeProveedor(id);
    if (cantidad > 0) {
      throw ProveedorConProductosException(cantidad);
    }
    await db.delete('proveedores', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> contarProductosDeProveedor(int proveedorId) async {
    final db = await database;
    final resultado = await db.rawQuery(
      'SELECT COUNT(*) FROM productos WHERE proveedor_id = ?',
      [proveedorId],
    );
    return Sqflite.firstIntValue(resultado) ?? 0;
  }

  // ------------------------------------------------------------------
  // Productos (CRUD)
  // ------------------------------------------------------------------

  /// Lista los productos junto con el nombre de su proveedor.
  /// Usa INNER JOIN: une cada producto con la fila de `proveedores` cuyo
  /// id coincide con `productos.proveedor_id`.
  Future<List<Producto>> obtenerProductos({String filtro = ''}) async {
    final db = await database;
    final filas = await db.rawQuery('''
      SELECT p.id,
             p.nombre,
             p.precio,
             p.stock,
             p.proveedor_id,
             pr.nombre AS proveedor_nombre
      FROM productos p
      INNER JOIN proveedores pr ON pr.id = p.proveedor_id
      WHERE p.nombre LIKE ?
      ORDER BY p.nombre COLLATE NOCASE
    ''', ['%$filtro%']);
    return filas.map(Producto.fromMap).toList();
  }

  Future<int> insertarProducto(Producto producto) async {
    final db = await database;
    final datos = producto.toMap()..remove('id');
    return db.insert('productos', datos);
  }

  Future<int> actualizarProducto(Producto producto) async {
    final db = await database;
    return db.update(
      'productos',
      producto.toMap(),
      where: 'id = ?',
      whereArgs: [producto.id],
    );
  }

  Future<int> eliminarProducto(int id) async {
    final db = await database;
    return db.delete('productos', where: 'id = ?', whereArgs: [id]);
  }

  // ------------------------------------------------------------------
  // Totales para el dashboard
  // ------------------------------------------------------------------
  Future<int> contarProductos() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) FROM productos');
    return Sqflite.firstIntValue(r) ?? 0;
  }

  Future<int> contarProveedores() async {
    final db = await database;
    final r = await db.rawQuery('SELECT COUNT(*) FROM proveedores');
    return Sqflite.firstIntValue(r) ?? 0;
  }
}
