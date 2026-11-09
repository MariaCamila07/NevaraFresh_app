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
}
