/// Tabla DETALLE_PEDIDO. precio_unitario es el precio al momento de la compra.
/// estado_sustitucion: Pendiente / Aceptada / Rechazada (null si no hay).
class DetallePedido {
  final String id;
  final int pedidoId;
  final String productoId;
  final int cantidad;
  final double precioUnitario;
  final String? sustitutoId;
  final String? estadoSustitucion;

  const DetallePedido({
    required this.id,
    required this.pedidoId,
    required this.productoId,
    required this.cantidad,
    required this.precioUnitario,
    this.sustitutoId,
    this.estadoSustitucion,
  });

  /// Se calcula a partir del modelo. Una sustitución rechazada no se cobra.
  double get subtotal =>
      estadoSustitucion == 'Rechazada' ? 0 : cantidad * precioUnitario;

  DetallePedido copyWith({double? precioUnitario, String? estadoSustitucion}) {
    return DetallePedido(
      id: id,
      pedidoId: pedidoId,
      productoId: productoId,
      cantidad: cantidad,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      sustitutoId: sustitutoId,
      estadoSustitucion: estadoSustitucion ?? this.estadoSustitucion,
    );
  }
}
