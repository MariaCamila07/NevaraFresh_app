import 'package:flutter/material.dart';
import 'package:nevarapp/core/tema.dart';

/// Botón redondeado de una categoría.
class CategoriaChip extends StatelessWidget {
  final String emoji;
  final String nombre;
  final bool seleccionada;
  final Function() onTap;

  const CategoriaChip({
    super.key,
    required this.emoji,
    required this.nombre,
    required this.seleccionada,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: seleccionada ? verde : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: verde),
        ),
        child: Text(
          '$emoji $nombre',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: seleccionada ? Colors.white : verde,
          ),
        ),
      ),
    );
  }
}
