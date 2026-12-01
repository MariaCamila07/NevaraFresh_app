/// Tabla DIRECCIONES.
class Direccion {
  final String id;
  final String clienteId;
  final String direccion;
  final String ciudad;

  const Direccion({
    required this.id,
    required this.clienteId,
    required this.direccion,
    required this.ciudad,
  });

  /// Construye una [Direccion] a partir de una fila de `public.direcciones`.
  factory Direccion.fromMap(Map<String, dynamic> map) {
    return Direccion(
      id: map['id'] as String,
      clienteId: map['cliente_id'] as String,
      direccion: map['direccion'] as String,
      ciudad: map['ciudad'] as String,
    );
  }

  /// Convierte la [Direccion] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'cliente_id': clienteId,
      'direccion': direccion,
      'ciudad': ciudad,
    };
  }

  /// Devuelve una copia de la [Direccion] reemplazando los campos indicados.
  Direccion copyWith({
    String? id,
    String? clienteId,
    String? direccion,
    String? ciudad,
  }) {
    return Direccion(
      id: id ?? this.id,
      clienteId: clienteId ?? this.clienteId,
      direccion: direccion ?? this.direccion,
      ciudad: ciudad ?? this.ciudad,
    );
  }
}
