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

  /// Construye un [Pedido] a partir de una fila de `public.pedidos`.
  factory Pedido.fromMap(Map<String, dynamic> map) {
    return Pedido(
      id: (map['id'] as num).toInt(),
      clienteId: map['cliente_id'] as String,
      direccionId: map['direccion_id'] as String,
      fecha: _parseFecha(map['fecha']),
      estado: map['estado'] as String,
      total: _parseTotal(map['total']),
    );
  }

  static DateTime _parseFecha(dynamic valor) {
    if (valor is DateTime) {
      return valor.toLocal();
    }
    return DateTime.parse(valor.toString()).toLocal();
  }

  static double _parseTotal(dynamic valor) {
    if (valor is num) {
      return valor.toDouble();
    }
    return double.parse(valor.toString());
  }

  /// Convierte el [Pedido] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'direccion_id': direccionId,
      'fecha': fecha.toIso8601String(),
      'estado': estado,
      'total': total,
    };
  }

  /// Devuelve una copia del [Pedido] reemplazando los campos indicados.
  Pedido copyWith({
    int? id,
    String? clienteId,
    String? direccionId,
    DateTime? fecha,
    String? estado,
    double? total,
  }) {
    return Pedido(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      direccionId: direccionId ?? this.direccionId,
      fecha: fecha ?? this.fecha,
      estado: estado ?? this.estado,
      total: total ?? this.total,
    );
  }
}
