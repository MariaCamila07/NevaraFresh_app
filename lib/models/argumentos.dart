import 'package:nevarapp/models/detalle_pedido.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/pedido.dart';
import 'package:nevarapp/models/producto.dart';

/// Lo que recibe el detalle de producto.
class ProductoDetalleArgs {
  final Producto producto;
  final bool avisado;

  const ProductoDetalleArgs({required this.producto, required this.avisado});
}

/// Lo que el detalle de producto devuelve al cerrarse.
/// accion: 'agregar' o 'avisar'.
class ResultadoDetalle {
  final String accion;
  final int cantidad;

  const ResultadoDetalle({required this.accion, this.cantidad = 1});
}

/// Direcciones del cliente y cuál está elegida.
class EstadoDirecciones {
  final List<Direccion> direcciones;
  final String? seleccionadaId;

  const EstadoDirecciones({required this.direcciones, required this.seleccionadaId});
}

/// Datos y funciones que la Screen anfitriona le da al carrito.
class CarritoArgs {
  final String clienteId;
  final List<ItemCarrito> items;
  final List<Producto> productos;
  final EstadoDirecciones direcciones;
  final Future<List<ItemCarrito>> Function(String itemId, int delta) onCambiarCantidad;
  final Future<List<ItemCarrito>> Function(String itemId) onQuitar;
  final EstadoDirecciones Function(String id) onSeleccionarDireccion;
  final EstadoDirecciones Function(Direccion direccion) onAgregarDireccion;
  final Future<EstadoDirecciones> Function(String id) onEliminarDireccion;
  final Future<Pedido> Function() onConfirmar;

  const CarritoArgs({
    required this.clienteId,
    required this.items,
    required this.productos,
    required this.direcciones,
    required this.onCambiarCantidad,
    required this.onQuitar,
    required this.onSeleccionarDireccion,
    required this.onAgregarDireccion,
    required this.onEliminarDireccion,
    required this.onConfirmar,
  });
}

/// Datos y funciones para la pantalla de elegir dirección.
class DireccionesArgs {
  final String clienteId;
  final EstadoDirecciones estado;
  final EstadoDirecciones Function(String id) onSeleccionar;
  final EstadoDirecciones Function(Direccion direccion) onAgregar;
  final Future<EstadoDirecciones> Function(String id) onEliminar;

  const DireccionesArgs({
    required this.clienteId,
    required this.estado,
    required this.onSeleccionar,
    required this.onAgregar,
    required this.onEliminar,
  });
}

/// Lo que recibe el detalle de pedido.
class PedidoDetalleArgs {
  final Pedido pedido;
  final List<DetallePedido> detalles;
  final List<Producto> productos;
  final Direccion? direccion;

  const PedidoDetalleArgs({
    required this.pedido,
    required this.detalles,
    required this.productos,
    required this.direccion,
  });
}
