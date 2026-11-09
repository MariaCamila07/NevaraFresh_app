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

  ItemCarrito copyWith({int? cantidad}) {
    return ItemCarrito(
      id: id,
      clienteId: clienteId,
      productoId: productoId,
      cantidad: cantidad ?? this.cantidad,
    );
  }
}
