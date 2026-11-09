import 'package:flutter/material.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/producto.dart';

/// Precio de un producto; si es rescate muestra el precio normal tachado.
class PrecioProducto extends StatelessWidget {
  final Producto producto;
  final double tamano;

  const PrecioProducto({super.key, required this.producto, this.tamano = 16});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          formatoPrecio(producto.precioFinal),
          style: TextStyle(
            fontSize: tamano,
            fontWeight: FontWeight.bold,
            color: verde,
          ),
        ),
        if (producto.esRescate) ...[
          const SizedBox(width: 8),
          Text(
            formatoPrecio(producto.precio),
            style: TextStyle(
              fontSize: tamano - 3,
              color: Colors.black45,
              decoration: TextDecoration.lineThrough,
            ),
          ),
        ],
      ],
    );
  }
}
