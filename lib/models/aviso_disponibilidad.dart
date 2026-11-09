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
}
