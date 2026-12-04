/// Modelo de la tabla `productos`.
///
/// `proveedorNombre` NO es una columna de la tabla: viene del INNER JOIN con
/// `proveedores` y solo sirve para mostrar el nombre en pantalla.
class Producto {
  final int? id;
  final String nombre;
  final double precio;
  final int stock;
  final int proveedorId; // clave foranea hacia proveedores(id)
  final String? proveedorNombre; // solo lectura (resultado del JOIN)

  const Producto({
    this.id,
    required this.nombre,
    required this.precio,
    required this.stock,
    required this.proveedorId,
    this.proveedorNombre,
  });

  /// Precio listo para mostrar, por ejemplo: $1500.00
  String get precioFormateado => '\$${precio.toStringAsFixed(2)}';

  /// Map con las columnas reales de la tabla (sin proveedorNombre).
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
      'stock': stock,
      'proveedor_id': proveedorId,
    };
  }

  /// Crea un Producto desde una fila de SQLite.
  /// Si la consulta trae `proveedor_nombre` (JOIN), tambien lo guarda.
  factory Producto.fromMap(Map<String, Object?> map) {
    return Producto(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      precio: (map['precio'] as num).toDouble(),
      stock: map['stock'] as int,
      proveedorId: map['proveedor_id'] as int,
      proveedorNombre: map['proveedor_nombre'] as String?,
    );
  }
}
