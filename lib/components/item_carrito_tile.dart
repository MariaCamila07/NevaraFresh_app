import 'package:flutter/material.dart';
import 'package:nevarapp/components/precio_producto.dart';
import 'package:nevarapp/components/selector_cantidad.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/producto.dart';

/// Renglón del carrito: producto, cantidad y subtotal.
class ItemCarritoTile extends StatelessWidget {
  final ItemCarrito item;
  final Producto producto;
  final Function() onMas;
  final Function() onMenos;
  final Function() onQuitar;

  const ItemCarritoTile({
    super.key,
    required this.item,
    required this.producto,
    required this.onMas,
    required this.onMenos,
    required this.onQuitar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: decoracionTarjeta(),
      child: Row(
        children: [
          Text(producto.imagen, style: const TextStyle(fontSize: 36)),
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
                PrecioProducto(producto: producto, tamano: 14),
                SelectorCantidad(
                  cantidad: item.cantidad,
                  puedeMenos: item.cantidad > 1,
                  puedeMas: item.cantidad < producto.stock,
                  onMenos: () => onMenos(),
                  onMas: () => onMas(),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                onPressed: () => onQuitar(),
                icon: const Icon(Icons.delete_outline),
              ),
              Text(
                formatoPrecio(item.cantidad * producto.precioFinal),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
