import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/models/detalle_pedido.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/pedido.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Excepción controlada al validar o registrar un pedido.
class PedidoException implements Exception {
  final String message;
  final List<Producto> productosSinStock;

  const PedidoException(
    this.message, {
    this.productosSinStock = const [],
  });

  @override
  String toString() => message;
}

/// Servicio para carrito, direcciones, pedidos y detalle en Supabase.
class PedidoService {
  final SupabaseClient? _injectedClient;

  const PedidoService([this._injectedClient]);

  SupabaseClient get _client => _injectedClient ?? Supabase.instance.client;

  /// Consulta los ítems del carrito de un cliente en `public.items_carrito`.
  Future<List<ItemCarrito>> obtenerCarrito(String clienteId) async {
    final rows = await _client
        .from('items_carrito')
        .select()
        .eq('cliente_id', clienteId);
    return rows.map(ItemCarrito.fromMap).toList();
  }

  /// Agrega o actualiza un ítem en `public.items_carrito` resolviendo conflicto por `(cliente_id, producto_id)`.
  Future<ItemCarrito> agregarAlCarrito({
    required String clienteId,
    required String productoId,
    required int cantidad,
  }) async {
    if (cantidad < 1) {
      throw ArgumentError.value(cantidad, 'cantidad', 'La cantidad mínima es 1');
    }
    final data = await _client
        .from('items_carrito')
        .upsert(
          {
            'cliente_id': clienteId,
            'producto_id': productoId,
            'cantidad': cantidad,
          },
          onConflict: 'cliente_id,producto_id',
        )
        .select()
        .single();
    return ItemCarrito.fromMap(data);
  }

  /// Actualiza la cantidad de un ítem existente en `public.items_carrito`.
  Future<ItemCarrito> actualizarCantidadCarrito({
    required String itemId,
    required int cantidad,
  }) async {
    if (cantidad < 1) {
      throw ArgumentError.value(cantidad, 'cantidad', 'La cantidad mínima es 1');
    }
    final data = await _client
        .from('items_carrito')
        .update({'cantidad': cantidad})
        .eq('id', itemId)
        .select()
        .single();
    return ItemCarrito.fromMap(data);
  }

  /// Elimina un ítem de `public.items_carrito` por su `id`.
  Future<void> eliminarItemCarrito(String itemId) async {
    await _client.from('items_carrito').delete().eq('id', itemId);
  }

  /// Elimina todos los ítems de `public.items_carrito` de un cliente.
  Future<void> vaciarCarrito(String clienteId) async {
    await _client.from('items_carrito').delete().eq('cliente_id', clienteId);
  }

  /// Consulta las direcciones de entrega de un cliente en `public.direcciones`.
  Future<List<Direccion>> obtenerDirecciones(String clienteId) async {
    final rows = await _client
        .from('direcciones')
        .select()
        .eq('cliente_id', clienteId);
    return rows.map(Direccion.fromMap).toList();
  }

  /// Registra una nueva dirección de entrega en `public.direcciones`.
  Future<Direccion> crearDireccion({
    required String clienteId,
    required String direccion,
    required String ciudad,
  }) async {
    final data = await _client
        .from('direcciones')
        .insert({
          'cliente_id': clienteId,
          'direccion': direccion,
          'ciudad': ciudad,
        })
        .select()
        .single();
    return Direccion.fromMap(data);
  }

  /// Elimina una dirección en `public.direcciones` por su `id`.
  ///
  /// Si la dirección está referenciada por un pedido (código PostgreSQL `23503`),
  /// no se borra y lanza un [PostgrestException] con el mensaje controlado.
  Future<void> eliminarDireccion(String direccionId) async {
    try {
      await _client.from('direcciones').delete().eq('id', direccionId);
    } on PostgrestException catch (e) {
      if (e.code == '23503') {
        throw PostgrestException(
          message: 'No puedes eliminar una dirección usada en un pedido',
          code: e.code,
          details: e.details,
          hint: e.hint,
        );
      }
      rethrow;
    }
  }

  /// Valida stock vigente sin descontar `productos.stock`, crea el pedido y su
  /// detalle, compensa borrando el pedido si falla `detalle_pedido` y vacía el
  /// carrito únicamente al final. Si el pedido y el detalle ya se guardaron pero
  /// falla el borrado de `items_carrito`, devuelve el pedido exitoso con
  /// `carritoVaciado: false` para que la UI limpie el carrito sin duplicar.
  Future<({
    Pedido pedido,
    List<DetallePedido> detalles,
    List<Producto> productosActualizados,
    bool carritoVaciado,
  })> crearPedido({
    required String clienteId,
    required String direccionId,
    required List<ItemCarrito> items,
  }) async {
    if (items.isEmpty) {
      throw const PedidoException('Tu carrito está vacío.');
    }

    final productRows = await _client.from('productos').select().order('nombre');
    final productos = productRows.map(Producto.fromMap).toList();
    final porId = _validarDisponibilidad(items, productos);

    final total = totalCarrito(items, productos);
    final pedidoRow = await _client
        .from('pedidos')
        .insert({
          'cliente_id': clienteId,
          'direccion_id': direccionId,
          'estado': 'Recibido',
          'total': total,
        })
        .select()
        .single();
    final pedido = Pedido.fromMap(pedidoRow);

    final filasDetalle = [
      for (final item in items)
        {
          'pedido_id': pedido.id,
          'producto_id': item.productoId,
          'cantidad': item.cantidad,
          'precio_unitario': porId[item.productoId]!.precioFinal,
          'subtotal': item.cantidad * porId[item.productoId]!.precioFinal,
        },
    ];

    final List<DetallePedido> detalles;
    try {
      final detalleRows = await _client
          .from('detalle_pedido')
          .insert(filasDetalle)
          .select();
      detalles = detalleRows.map(DetallePedido.fromMap).toList();
    } catch (_) {
      // Si falla detalle_pedido, borramos el pedido recién creado para no dejarlo incompleto.
      try {
        await _client.from('pedidos').delete().eq('id', pedido.id);
      } catch (_) {}
      rethrow;
    }

    var carritoVaciado = true;
    try {
      await _client.from('items_carrito').delete().eq('cliente_id', clienteId);
    } catch (_) {
      carritoVaciado = false;
    }

    return (
      pedido: pedido,
      detalles: detalles,
      productosActualizados: productos,
      carritoVaciado: carritoVaciado,
    );
  }

  Map<String, Producto> _validarDisponibilidad(
    List<ItemCarrito> items,
    List<Producto> productos,
  ) {
    final porId = {for (final p in productos) p.id: p};
    final agotados = <Producto>[];
    final insuficientes = <String>[];

    for (final item in items) {
      final producto = porId[item.productoId];
      if (producto == null) {
        throw const PedidoException(
          'Uno de los productos del carrito ya no está disponible.',
        );
      }
      if (producto.agotado) {
        agotados.add(producto);
      } else if (item.cantidad > producto.stock) {
        insuficientes.add('${producto.nombre} (disponibles: ${producto.stock})');
      }
    }

    if (agotados.isNotEmpty) {
      final nombres = agotados.map((p) => p.nombre).join(', ');
      throw PedidoException(
        'Hay productos agotados en tu carrito: $nombres. Regresa al carrito para retirarlos.',
        productosSinStock: agotados,
      );
    }

    if (insuficientes.isNotEmpty) {
      throw PedidoException(
        'Stock insuficiente para: ${insuficientes.join(', ')}.',
      );
    }

    return porId;
  }

  /// Consulta los pedidos de un cliente en `public.pedidos` ordenados del más
  /// reciente al más antiguo (`fecha` descendente).
  Future<List<Pedido>> obtenerPedidos(String clienteId) async {
    final rows = await _client
        .from('pedidos')
        .select()
        .eq('cliente_id', clienteId)
        .order('fecha', ascending: false);
    return rows.map(Pedido.fromMap).toList();
  }

  /// Consulta las líneas de `public.detalle_pedido` asociadas a [pedidoIds].
  ///
  /// Si [pedidoIds] está vacía, devuelve una lista vacía sin consultar Supabase.
  Future<List<DetallePedido>> obtenerDetallesPedidos(List<int> pedidoIds) async {
    if (pedidoIds.isEmpty) {
      return [];
    }
    final rows = await _client
        .from('detalle_pedido')
        .select()
        .inFilter('pedido_id', pedidoIds);
    return rows.map(DetallePedido.fromMap).toList();
  }

  /// Actualiza la respuesta del cliente ante una sustitución en `detalle_pedido`
  /// y sincroniza el `total` en `pedidos`.
  ///
  /// Si se acepta, [detalle] debe traer ya en `precioUnitario` el precio del
  /// sustituto, y [nuevoTotalPedido] el total recalculado. Son dos escrituras:
  /// si falla la segunda, repetir la llamada deja ambas consistentes.
  Future<void> responderSustitucion({
    required DetallePedido detalle,
    required bool aceptada,
    required double nuevoTotalPedido,
  }) async {
    final estado = aceptada ? 'Aceptada' : 'Rechazada';
    final subtotal = aceptada ? detalle.cantidad * detalle.precioUnitario : 0.0;

    await _client
        .from('detalle_pedido')
        .update({
          'estado_sustitucion': estado,
          'precio_unitario': detalle.precioUnitario,
          'subtotal': subtotal,
        })
        .eq('id', detalle.id);

    await _client
        .from('pedidos')
        .update({'total': nuevoTotalPedido})
        .eq('id', detalle.pedidoId);
  }

  /// Devuelve un mensaje legible para errores al sincronizar el carrito, direcciones o pedidos.
  static String mensajeError(Object error) {
    if (error is PedidoException) {
      return error.message;
    }
    if (error is PostgrestException) {
      if (error.code == '23503') {
        return 'No puedes eliminar una dirección usada en un pedido';
      }
      return 'No se pudo actualizar tu pedido. Intenta de nuevo.';
    }
    return 'Error de conexión. Verifica tu internet e intenta de nuevo.';
  }
}
