import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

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

  /// Devuelve un mensaje legible para errores al sincronizar el carrito, direcciones o pedidos.
  static String mensajeError(Object error) {
    if (error is PostgrestException) {
      if (error.code == '23503') {
        return 'No puedes eliminar una dirección usada en un pedido';
      }
      return 'No se pudo actualizar tu pedido. Intenta de nuevo.';
    }
    return 'Error de conexión. Verifica tu internet e intenta de nuevo.';
  }
}
