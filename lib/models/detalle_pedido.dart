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

  /// Construye un [DetallePedido] a partir de una fila de `public.detalle_pedido`.
  factory DetallePedido.fromMap(Map<String, dynamic> map) {
    return DetallePedido(
      id: map['id'] as String,
      pedidoId: (map['pedido_id'] as num).toInt(),
      productoId: map['producto_id'] as String,
      cantidad: (map['cantidad'] as num).toInt(),
      precioUnitario: _parsePrecio(map['precio_unitario']),
      sustitutoId: map['sustituto_id'] as String?,
      estadoSustitucion: map['estado_sustitucion'] as String?,
    );
  }

  static double _parsePrecio(dynamic valor) {
    if (valor is num) {
      return valor.toDouble();
    }
    return double.parse(valor.toString());
  }

  /// Se calcula a partir del modelo. Una sustitución rechazada no se cobra.
  double get subtotal =>
      estadoSustitucion == 'Rechazada' ? 0 : cantidad * precioUnitario;

  /// Convierte el [DetallePedido] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pedido_id': pedidoId,
      'producto_id': productoId,
      'cantidad': cantidad,
      'precio_unitario': precioUnitario,
      'subtotal': subtotal,
      'sustituto_id': sustitutoId,
      'estado_sustitucion': estadoSustitucion,
    };
  }

  /// Devuelve una copia del [DetallePedido] reemplazando los campos indicados.
  DetallePedido copyWith({
    String? id,
    int? pedidoId,
    String? productoId,
    int? cantidad,
    double? precioUnitario,
    String? sustitutoId,
    String? estadoSustitucion,
  }) {
    return DetallePedido(
      id: id ?? this.id,
      pedidoId: pedidoId ?? this.pedidoId,
      productoId: productoId ?? this.productoId,
      cantidad: cantidad ?? this.cantidad,
      precioUnitario: precioUnitario ?? this.precioUnitario,
      sustitutoId: sustitutoId ?? this.sustitutoId,
      estadoSustitucion: estadoSustitucion ?? this.estadoSustitucion,
    );
  }
}
