import 'package:flutter/material.dart';

/// Título de sección con subtítulo opcional.
class SeccionTitulo extends StatelessWidget {
  final String titulo;
  final String? subtitulo;

  const SeccionTitulo({super.key, required this.titulo, this.subtitulo});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (subtitulo != null)
            Text(subtitulo!, style: const TextStyle(color: Colors.black54)),
        ],
      ),
    );
  }
}
