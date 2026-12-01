/// Tabla CATEGORIAS.
class Categoria {
  final String id;
  final String nombre;
  final String emoji;

  const Categoria({
    required this.id,
    required this.nombre,
    this.emoji = '',
  });

  /// Construye una [Categoria] a partir de una fila de `public.categorias`.
  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map['id'] as String,
      nombre: map['nombre'] as String,
      emoji: (map['emoji'] as String?) ?? '',
    );
  }

  /// Convierte la [Categoria] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'emoji': emoji,
    };
  }

  /// Devuelve una copia de la [Categoria] reemplazando los campos indicados.
  Categoria copyWith({
    String? id,
    String? nombre,
    String? emoji,
  }) {
    return Categoria(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      emoji: emoji ?? this.emoji,
    );
  }
}
