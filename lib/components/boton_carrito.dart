import 'package:flutter/material.dart';

/// Icono de carrito para la barra superior, con el número de unidades.
class BotonCarrito extends StatelessWidget {
  final int unidades;
  final Function() onPressed;

  const BotonCarrito({super.key, required this.unidades, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: () => onPressed(),
      icon: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.shopping_cart_outlined),
          if (unidades > 0)
            Text(
              ' $unidades',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
        ],
      ),
    );
  }
}
