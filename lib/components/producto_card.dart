import 'package:flutter/material.dart';
import 'package:nevarapp/components/etiquetas_producto.dart';
import 'package:nevarapp/components/precio_producto.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/producto.dart';

/// Tarjeta de un producto del catálogo.
class ProductoCard extends StatelessWidget {
  final Producto producto;
  final Function() onTap;
  final Function() onAgregar;

  const ProductoCard({
    super.key,
    required this.producto,
    required this.onTap,
    required this.onAgregar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: decoracionTarjeta(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: verdeClaro,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(producto.imagen, style: const TextStyle(fontSize: 36)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    producto.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    producto.presentacion,
                    style: const TextStyle(color: Colors.black54),
                  ),
                  const SizedBox(height: 6),
                  EtiquetasProducto(producto: producto),
                  PrecioProducto(producto: producto),
                ],
              ),
            ),
            IconButton(
              onPressed: producto.agotado ? null : () => onAgregar(),
              icon: const Icon(Icons.add_shopping_cart, color: verde),
            ),
          ],
        ),
      ),
    );
  }
}
