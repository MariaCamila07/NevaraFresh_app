/// Tabla PRODUCTOS. `imagen` guarda la ruta en Storage (o un emoji en datos simulados).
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
    this.descripcion = '',
    required this.precio,
    this.imagen = '',
    required this.stock,
    required this.fechaLlegada,
    this.descuentoRescate,
  });

  /// Construye un [Producto] a partir de una fila de `public.productos`.
  factory Producto.fromMap(Map<String, dynamic> map) {
    return Producto(
      id: map['id'] as String,
      categoriaId: map['categoria_id'] as String,
      nombre: map['nombre'] as String,
      presentacion: map['presentacion'] as String,
      descripcion: (map['descripcion'] as String?) ?? '',
      precio: _parsePrecio(map['precio']),
      imagen: (map['imagen'] as String?) ?? '',
      stock: (map['stock'] as num?)?.toInt() ?? 0,
      fechaLlegada: _parseFecha(map['fecha_llegada']),
      descuentoRescate: (map['descuento_rescate'] as num?)?.toInt(),
    );
  }

  static double _parsePrecio(dynamic valor) {
    if (valor is num) {
      return valor.toDouble();
    }
    return double.parse(valor.toString());
  }

  static DateTime _parseFecha(dynamic valor) {
    if (valor == null) {
      // Fecha centinela cuando `fecha_llegada` es nula para no activar `llegoHoy`.
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
    if (valor is DateTime) {
      return valor.toLocal();
    }
    return DateTime.parse(valor.toString()).toLocal();
  }

  /// Convierte el [Producto] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoria_id': categoriaId,
      'nombre': nombre,
      'presentacion': presentacion,
      'descripcion': descripcion,
      'precio': precio,
      'imagen': imagen,
      'stock': stock,
      'fecha_llegada': fechaLlegada.toIso8601String(),
      'descuento_rescate': descuentoRescate,
    };
  }

  /// Devuelve una copia del [Producto] reemplazando los campos indicados.
  Producto copyWith({
    String? id,
    String? categoriaId,
    String? nombre,
    String? presentacion,
    String? descripcion,
    double? precio,
    String? imagen,
    int? stock,
    DateTime? fechaLlegada,
    int? descuentoRescate,
  }) {
    return Producto(
      id: id ?? this.id,
      categoriaId: categoriaId ?? this.categoriaId,
      nombre: nombre ?? this.nombre,
      presentacion: presentacion ?? this.presentacion,
      descripcion: descripcion ?? this.descripcion,
      precio: precio ?? this.precio,
      imagen: imagen ?? this.imagen,
      stock: stock ?? this.stock,
      fechaLlegada: fechaLlegada ?? this.fechaLlegada,
      descuentoRescate: descuentoRescate ?? this.descuentoRescate,
    );
  }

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
