/// Tabla AVISOS_DISPONIBILIDAD.
class AvisoDisponibilidad {
  final String id;
  final String clienteId;
  final String productoId;
  final DateTime fechaSolicitud;

  const AvisoDisponibilidad({
    required this.id,
    required this.clienteId,
    required this.productoId,
    required this.fechaSolicitud,
  });

  /// Construye un [AvisoDisponibilidad] a partir de una fila de `public.avisos_disponibilidad`.
  factory AvisoDisponibilidad.fromMap(Map<String, dynamic> map) {
    final fecha = map['fecha_solicitud'];
    return AvisoDisponibilidad(
      id: map['id'] as String,
      clienteId: map['cliente_id'] as String,
      productoId: map['producto_id'] as String,
      fechaSolicitud: fecha is DateTime
          ? fecha.toLocal()
          : DateTime.parse(fecha.toString()).toLocal(),
    );
  }

  /// Convierte el aviso a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'producto_id': productoId,
      'fecha_solicitud': fechaSolicitud.toIso8601String(),
    };
  }

  /// Devuelve una copia reemplazando los campos indicados.
  AvisoDisponibilidad copyWith({
    String? id,
    String? clienteId,
    String? productoId,
    DateTime? fechaSolicitud,
  }) {
    return AvisoDisponibilidad(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      productoId: productoId ?? this.productoId,
      fechaSolicitud: fechaSolicitud ?? this.fechaSolicitud,
    );
  }
}
