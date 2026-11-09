import 'package:flutter/material.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/cliente.dart';

/// Avatar con la inicial, nombre y correo del cliente.
class EncabezadoPerfil extends StatelessWidget {
  final Cliente cliente;

  const EncabezadoPerfil({super.key, required this.cliente});

  @override
  Widget build(BuildContext context) {
    final inicial = cliente.nombre.isEmpty ? '?' : cliente.nombre[0].toUpperCase();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: decoracionTarjeta(),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: const BoxDecoration(shape: BoxShape.circle, color: verde),
            child: Text(
              inicial,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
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
              ],
            ),
          ),
        ],
      ),
    );
  }
}
