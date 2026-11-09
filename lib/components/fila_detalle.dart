import 'package:flutter/material.dart';
import 'package:nevarapp/core/formato.dart';

/// Renglón del detalle de un pedido: cantidad, precio unitario y subtotal.
class FilaDetalle extends StatelessWidget {
  final String nombre;
  final int cantidad;
  final double precioUnitario;
  final double subtotal;
  final String? nota;

  const FilaDetalle({
    super.key,
    required this.nombre,
    required this.cantidad,
    required this.precioUnitario,
    required this.subtotal,
    this.nota,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(nombre, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  '$cantidad × ${formatoPrecio(precioUnitario)}',
                  style: const TextStyle(color: Colors.black54),
                ),
                if (nota != null)
                  Text(
                    nota!,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
              ],
            ),
          ),
          Text(
            formatoPrecio(subtotal),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
