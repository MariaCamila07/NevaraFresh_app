/// Tabla CLIENTES. (contrasena_hash no se guarda en la app.)
class Cliente {
  final String id;
  final String nombre;
  final String correo;
  final String? fotoUrl;

  const Cliente({
    required this.id,
    required this.nombre,
    required this.correo,
    this.fotoUrl,
  });

  /// Construye un [Cliente] a partir de una fila de `public.clientes`.
  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      id: map['id'] as String,
      nombre: map['nombre'] as String,
      correo: map['correo'] as String,
      fotoUrl: map['foto_url'] as String?,
    );
  }

  /// Convierte el [Cliente] a mapa con los nombres de columna en Postgres.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'correo': correo,
      'foto_url': fotoUrl,
    };
  }

  /// Devuelve una copia del [Cliente] reemplazando los campos indicados.
  Cliente copyWith({
    String? id,
    String? nombre,
    String? correo,
    String? fotoUrl,
  }) {
    return Cliente(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      correo: correo ?? this.correo,
      fotoUrl: fotoUrl ?? this.fotoUrl,
    );
  }
}
