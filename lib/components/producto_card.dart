import 'package:flutter/material.dart';
import 'package:nevarapp/components/etiquetas_producto.dart';
import 'package:nevarapp/components/precio_producto.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/producto.dart';

/// Tarjeta de un producto del catálogo.
class ProductoCard extends StatelessWidget {
  final Producto producto;

  /// URL pública si la imagen está en Storage; `null` si `imagen` es un emoji.
  final String? urlImagen;
  final Function() onTap;
  final Function() onAgregar;

  const ProductoCard({
    super.key,
    required this.producto,
    this.urlImagen,
    required this.onTap,
    required this.onAgregar,
  });

  Widget _imagen() {
    final url = urlImagen;
    if (url != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          url,
          width: 72,
          height: 72,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.image_not_supported_outlined,
            color: Colors.black38,
          ),
        ),
      );
    }
    if (producto.imagen.isEmpty) {
      return const Icon(Icons.eco_outlined, color: verde);
    }
    return Text(producto.imagen, style: const TextStyle(fontSize: 36));
  }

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
              child: _imagen(),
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
