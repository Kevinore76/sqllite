/// Modelo de la tabla `proveedores`.
///
/// Cada objeto Proveedor representa UNA fila de la tabla.
class Proveedor {
  final int? id; // null mientras no se haya guardado (AUTOINCREMENT lo asigna SQLite)
  final String nombre;
  final String? telefono; // opcional
  final String? correo; // opcional

  const Proveedor({
    this.id,
    required this.nombre,
    this.telefono,
    this.correo,
  });

  /// Convierte el objeto a un Map para guardarlo en SQLite.
  Map<String, Object?> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'correo': correo,
    };
  }

  /// Crea un Proveedor a partir de una fila leida de SQLite.
  factory Proveedor.fromMap(Map<String, Object?> map) {
    return Proveedor(
      id: map['id'] as int?,
      nombre: map['nombre'] as String,
      telefono: map['telefono'] as String?,
      correo: map['correo'] as String?,
    );
  }
}
