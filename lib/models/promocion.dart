/// Tabla PROMOCIONES. `ciudad` se compara con DIRECCIONES.ciudad.
class Promocion {
  final String id;
  final String categoriaId;
  final String titulo;
  final String subtitulo;
  final String? ciudad;
  final String imagen;
  final DateTime fechaInicio;
  final DateTime fechaFin;

  const Promocion({
    required this.id,
    required this.categoriaId,
    required this.titulo,
    this.subtitulo = '',
    this.ciudad,
    this.imagen = '',
    required this.fechaInicio,
    required this.fechaFin,
  });

  /// Construye una [Promocion] a partir de una fila de `public.promociones`.
  factory Promocion.fromMap(Map<String, dynamic> map) {
    return Promocion(
      id: map['id'] as String,
      categoriaId: map['categoria_id'] as String,
      titulo: map['titulo'] as String,
      subtitulo: (map['subtitulo'] as String?) ?? '',
      ciudad: map['ciudad'] as String?,
      imagen: (map['imagen'] as String?) ?? '',
      fechaInicio: _parseFecha(map['fecha_inicio']),
      fechaFin: _parseFecha(map['fecha_fin']),
    );
  }

  static DateTime _parseFecha(dynamic valor) {
    if (valor == null) {
      return DateTime.fromMillisecondsSinceEpoch(0);
    }
    if (valor is DateTime) {
      return valor.toLocal();
    }
    return DateTime.parse(valor.toString()).toLocal();
  }

  /// Convierte la [Promocion] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'categoria_id': categoriaId,
      'titulo': titulo,
      'subtitulo': subtitulo,
      'ciudad': ciudad,
      'imagen': imagen,
      'fecha_inicio': fechaInicio.toIso8601String(),
      'fecha_fin': fechaFin.toIso8601String(),
    };
  }

  /// Devuelve una copia de la [Promocion] reemplazando los campos indicados.
  Promocion copyWith({
    String? id,
    String? categoriaId,
    String? titulo,
    String? subtitulo,
    String? ciudad,
    String? imagen,
    DateTime? fechaInicio,
    DateTime? fechaFin,
  }) {
    return Promocion(
      id: id ?? this.id,
      categoriaId: categoriaId ?? this.categoriaId,
      titulo: titulo ?? this.titulo,
      subtitulo: subtitulo ?? this.subtitulo,
      ciudad: ciudad ?? this.ciudad,
      imagen: imagen ?? this.imagen,
      fechaInicio: fechaInicio ?? this.fechaInicio,
      fechaFin: fechaFin ?? this.fechaFin,
    );
  }
}
