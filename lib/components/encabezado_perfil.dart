import 'package:flutter/material.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/cliente.dart';

/// Foto (o avatar con la inicial), nombre y correo del cliente.
class EncabezadoPerfil extends StatelessWidget {
  final Cliente cliente;

  /// URL pública de la foto; si es `null` se muestra la inicial.
  final String? fotoUrl;
  final bool cargandoFoto;

  /// Si es `null` no se muestra la opción de cambiar la foto.
  final Function()? onCambiarFoto;

  const EncabezadoPerfil({
    super.key,
    required this.cliente,
    this.fotoUrl,
    this.cargandoFoto = false,
    this.onCambiarFoto,
  });

  @override
  Widget build(BuildContext context) {
    final inicial = cliente.nombre.isEmpty ? '?' : cliente.nombre[0].toUpperCase();
    final avatarInicial = Center(
      child: Text(
        inicial,
        style: const TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
    final url = fotoUrl;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: decoracionTarjeta(),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            clipBehavior: Clip.antiAlias,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: verde),
            child: cargandoFoto
                ? const Padding(
                    padding: EdgeInsets.all(14),
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                : url == null
                    ? avatarInicial
                    : Image.network(
                        url,
                        width: 56,
                        height: 56,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => avatarInicial,
                      ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cliente.nombre,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(cliente.correo, style: const TextStyle(color: Colors.black54)),
                if (onCambiarFoto != null)
                  TextButton(
                    onPressed: cargandoFoto ? null : () => onCambiarFoto!(),
                    child: Text(cargandoFoto ? 'Subiendo...' : 'Cambiar foto'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
