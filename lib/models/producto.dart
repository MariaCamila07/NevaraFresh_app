/// Tabla PRODUCTOS. `imagen` guarda un emoji en el prototipo.
class Producto {
  final String id;
  final String categoriaId;
  final String nombre;
  final String presentacion;
  final String descripcion;
  final double precio;
  final String imagen;
  final int stock;
  final DateTime fechaLlegada;
  final int? descuentoRescate;

  const Producto({
    required this.id,
    required this.categoriaId,
    required this.nombre,
    required this.presentacion,
    required this.descripcion,
    required this.precio,
    required this.imagen,
    required this.stock,
    required this.fechaLlegada,
    this.descuentoRescate,
  });

  /// Regla propuesta: stock = 0 es "Agotado".
  bool get agotado => stock == 0;

  /// Regla propuesta: stock <= 5 es "Quedan pocas unidades".
  bool get quedanPocas => stock > 0 && stock <= 5;

  /// Regla definida: "Llegó hoy" solo si fecha_llegada es del día actual.
  bool get llegoHoy {
    final hoy = DateTime.now();
    return fechaLlegada.year == hoy.year &&
        fechaLlegada.month == hoy.month &&
        fechaLlegada.day == hoy.day;
  }

  bool get esRescate => descuentoRescate != null && stock > 0;

  /// Regla propuesta: precio de rescate = precio x (1 - descuento / 100).
  double get precioFinal {
    final descuento = descuentoRescate;
    if (descuento == null || stock == 0) {
      return precio;
    }
    return precio * (1 - descuento / 100);
  }
}
