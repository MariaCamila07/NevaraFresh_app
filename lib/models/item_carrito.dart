/// Tabla ITEMS_CARRITO.
class ItemCarrito {
  final String id;
  final String clienteId;
  final String productoId;
  final int cantidad;

  const ItemCarrito({
    required this.id,
    required this.clienteId,
    required this.productoId,
    required this.cantidad,
  });

  /// Construye un [ItemCarrito] a partir de una fila de `public.items_carrito`.
  factory ItemCarrito.fromMap(Map<String, dynamic> map) {
    return ItemCarrito(
      id: map['id'] as String,
      clienteId: map['cliente_id'] as String,
      productoId: map['producto_id'] as String,
      cantidad: (map['cantidad'] as num).toInt(),
    );
  }

  /// Convierte el [ItemCarrito] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'producto_id': productoId,
      'cantidad': cantidad,
    };
  }

  /// Devuelve una copia del [ItemCarrito] reemplazando los campos indicados.
  ItemCarrito copyWith({
    String? id,
    String? clienteId,
    String? productoId,
    int? cantidad,
  }) {
    return ItemCarrito(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      productoId: productoId ?? this.productoId,
      cantidad: cantidad ?? this.cantidad,
    );
  }
}
