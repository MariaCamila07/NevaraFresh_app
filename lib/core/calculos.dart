import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/producto.dart';

/// Valores fijos de PEDIDOS.estado, en orden.
const List<String> estadosPedido = [
  'Recibido',
  'Preparando',
  'En camino',
  'Entregado',
];

Producto buscarProducto(List<Producto> productos, String id) {
  for (final producto in productos) {
    if (producto.id == id) {
      return producto;
    }
  }
  throw StateError('Producto $id no existe');
}

/// Regla definida: total = suma de cantidad x precio de cada ítem.
double totalCarrito(List<ItemCarrito> items, List<Producto> productos) {
  double total = 0;
  for (final item in items) {
    total += item.cantidad * buscarProducto(productos, item.productoId).precioFinal;
  }
  return total;
}

int unidadesCarrito(List<ItemCarrito> items) {
  int unidades = 0;
  for (final item in items) {
    unidades += item.cantidad;
  }
  return unidades;
}
