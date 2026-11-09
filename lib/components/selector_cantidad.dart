import 'package:flutter/material.dart';

/// Botones - / + con la cantidad en medio.
class SelectorCantidad extends StatelessWidget {
  final int cantidad;
  final bool puedeMenos;
  final bool puedeMas;
  final Function() onMenos;
  final Function() onMas;

  const SelectorCantidad({
    super.key,
    required this.cantidad,
    required this.puedeMenos,
    required this.puedeMas,
    required this.onMenos,
    required this.onMas,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          onPressed: puedeMenos ? () => onMenos() : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text(
          '$cantidad',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        IconButton(
          onPressed: puedeMas ? () => onMas() : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    );
  }
}
