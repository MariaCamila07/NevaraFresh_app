/// Tabla PROMOCIONES. `ciudad` se compara con DIRECCIONES.ciudad.
class Promocion {
  final String id;
  final String categoriaId;
  final String titulo;
  final String subtitulo;
  final String ciudad;
  final String imagen;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  const Promocion({
    required this.id,
    required this.categoriaId,
    required this.titulo,
    required this.subtitulo,
    required this.ciudad,
    required this.imagen,
    required this.fechaInicio,
    required this.fechaFin,
  });
}
