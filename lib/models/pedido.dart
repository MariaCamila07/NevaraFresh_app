/// Tabla PEDIDOS. estado: Recibido / Preparando / En camino / Entregado.
class Pedido {
  final int id;
  final String clienteId;
  final String direccionId;
  final DateTime fecha;
  final String estado;
  final double total;

  const Pedido({
    required this.id,
    required this.clienteId,
    required this.direccionId,
    required this.fecha,
    required this.estado,
    required this.total,
  });

  Pedido copyWith({String? estado, double? total}) {
    return Pedido(
      id: id,
      clienteId: clienteId,
      direccionId: direccionId,
      fecha: fecha,
      estado: estado ?? this.estado,
      total: total ?? this.total,
    );
  }
}
