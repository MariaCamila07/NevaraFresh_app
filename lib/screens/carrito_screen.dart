import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nevarapp/components/barra_total.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/direccion_tile.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/item_carrito_tile.dart';
import 'package:nevarapp/components/seccion_titulo.dart';
import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/argumentos.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/services/pedido_service.dart';

/// Carrito: cantidades, dirección de entrega y total.
/// Los datos viven en HomeScreen; aquí se muestra una copia que se refresca
/// con lo que devuelven las funciones de CarritoArgs.
class CarritoScreen extends StatefulWidget {
  const CarritoScreen({super.key});

  @override
  State<CarritoScreen> createState() => _CarritoScreenState();
}

class _CarritoScreenState extends State<CarritoScreen> {
  CarritoArgs? _args;
  List<ItemCarrito> _items = [];
  List<Producto> _productos = [];
  EstadoDirecciones _direcciones = const EstadoDirecciones(
    direcciones: [],
    seleccionadaId: null,
  );
  bool _sincronizando = false;
  bool _confirmando = false;

  Future<void> _sincronizar(
    Future<List<ItemCarrito>> Function() accion,
  ) async {
    if (_sincronizando || _confirmando) {
      return;
    }
    setState(() {
      _sincronizando = true;
    });
    try {
      final actualizados = await accion();
      if (!mounted) {
        return;
      }
      setState(() {
        _items = actualizados;
        _sincronizando = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _sincronizando = false;
      });
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(PedidoService.mensajeError(error)),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () => unawaited(_sincronizar(accion)),
          ),
        ),
      );
    }
  }

  Direccion? _direccionElegida() {
    for (final direccion in _direcciones.direcciones) {
      if (direccion.id == _direcciones.seleccionadaId) {
        return direccion;
      }
    }
    return null;
  }

  void _actualizarDirecciones(EstadoDirecciones estado) {
    setState(() {
      _direcciones = estado;
    });
  }

  void _elegirDireccion(CarritoArgs args) {
    Navigator.pushNamed(
      context,
      '/direcciones',
      arguments: DireccionesArgs(
        clienteId: args.clienteId,
        estado: _direcciones,
        onSeleccionar: (id) {
          final estado = args.onSeleccionarDireccion(id);
          _actualizarDirecciones(estado);
          return estado;
        },
        onAgregar: (direccion) {
          final estado = args.onAgregarDireccion(direccion);
          _actualizarDirecciones(estado);
          return estado;
        },
        onEliminar: (id) async {
          final estado = await args.onEliminarDireccion(id);
          if (mounted) {
            _actualizarDirecciones(estado);
          }
          return estado;
        },
      ),
    );
  }

  List<Producto> _agotadosEnCarrito() {
    final agotados = <Producto>[];
    for (final item in _items) {
      final producto = buscarProducto(_productos, item.productoId);
      if (producto.agotado) {
        agotados.add(producto);
      }
    }
    return agotados;
  }

  Future<void> _confirmar(CarritoArgs args) async {
    if (_confirmando || _sincronizando) {
      return;
    }
    if (_direccionElegida() == null || _agotadosEnCarrito().isNotEmpty) {
      return;
    }
    setState(() {
      _confirmando = true;
    });
    try {
      final pedido = await args.onConfirmar();
      if (!mounted) {
        return;
      }
      setState(() {
        _items = [];
        _confirmando = false;
      });
      await Navigator.pushNamed(context, '/confirmado', arguments: pedido);
      if (!mounted) {
        return;
      }
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) {
        return;
      }
      if (error is PedidoException && error.productosSinStock.isNotEmpty) {
        final porId = {for (final p in error.productosSinStock) p.id: p};
        setState(() {
          _productos = [
            for (final p in _productos) porId[p.id] ?? p,
          ];
          _confirmando = false;
        });
      } else {
        setState(() {
          _confirmando = false;
        });
      }
      final messenger = ScaffoldMessenger.of(context);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(content: Text(PedidoService.mensajeError(error))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_args == null) {
      final recibidos = ModalRoute.of(context)!.settings.arguments as CarritoArgs;
      _args = recibidos;
      _items = List.of(recibidos.items);
      _productos = List.of(recibidos.productos);
      _direcciones = recibidos.direcciones;
    }
    final args = _args!;
    final direccion = _direccionElegida();
    final ocupado = _sincronizando || _confirmando;
    final agotados = _agotadosEnCarrito();
    final nombresAgotados = agotados.map((p) => p.nombre).join(', ');
    String? mensajeBarra;
    if (agotados.isNotEmpty) {
      mensajeBarra = 'Quita del carrito: $nombresAgotados';
    } else if (direccion == null) {
      mensajeBarra = 'Falta la dirección de entrega';
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        bottom: ocupado
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: _items.isEmpty
              ? Column(
                  children: [
                    const EstadoVista(tipo: 'vacio', mensaje: 'Tu carrito está vacío'),
                    BotonSecundario(
                      texto: 'Volver al catálogo',
                      icono: Icons.arrow_back,
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (agotados.isNotEmpty)
                      Container(
                        width: double.infinity,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: rojoClaro,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.error_outline, color: rojo),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'No puedes confirmar con productos agotados: $nombresAgotados. Quítalos del carrito para continuar.',
                                style: const TextStyle(
                                  color: rojo,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    for (final item in _items)
                      ItemCarritoTile(
                        item: item,
                        producto: buscarProducto(_productos, item.productoId),
                        onMas: () => unawaited(
                          _sincronizar(() => args.onCambiarCantidad(item.id, 1)),
                        ),
                        onMenos: () => unawaited(
                          _sincronizar(() => args.onCambiarCantidad(item.id, -1)),
                        ),
                        onQuitar: () => unawaited(
                          _sincronizar(() => args.onQuitar(item.id)),
                        ),
                      ),
                    const SeccionTitulo(titulo: 'Dirección de entrega'),
                    if (direccion == null)
                      const EstadoVista(
                        tipo: 'vacio',
                        mensaje: 'Elige o agrega una dirección para continuar',
                      )
                    else
                      DireccionTile(direccion: direccion, seleccionada: true),
                    BotonSecundario(
                      texto: 'Elegir o agregar dirección',
                      icono: Icons.edit_location_alt_outlined,
                      onPressed: ocupado ? null : () => _elegirDireccion(args),
                    ),
                  ],
                ),
        ),
      ),
      bottomNavigationBar: _items.isEmpty
          ? null
          : BarraTotal(
              total: totalCarrito(_items, _productos),
              textoBoton: 'Confirmar pedido',
              mensaje: mensajeBarra,
              onPressed: direccion == null || agotados.isNotEmpty || ocupado
                  ? null
                  : () => unawaited(_confirmar(args)),
            ),
    );
  }
}
