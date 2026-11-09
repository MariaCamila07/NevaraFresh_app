import 'package:flutter/material.dart';
import 'package:nevarapp/components/categoria_chip.dart';
import 'package:nevarapp/models/categoria.dart';

/// Fila horizontal de categorías con la opción "Todas".
class BarraCategorias extends StatelessWidget {
  final List<Categoria> categorias;
  final String? seleccionadaId;
  final Function(String?) onSeleccionar;

  const BarraCategorias({
    super.key,
    required this.categorias,
    required this.seleccionadaId,
    required this.onSeleccionar,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          CategoriaChip(
            emoji: '🛒',
            nombre: 'Todas',
            seleccionada: seleccionadaId == null,
            onTap: () => onSeleccionar(null),
          ),
          for (final categoria in categorias)
            CategoriaChip(
              emoji: categoria.emoji,
              nombre: categoria.nombre,
              seleccionada: seleccionadaId == categoria.id,
              onTap: () => onSeleccionar(categoria.id),
            ),
        ],
      ),
    );
  }
}
