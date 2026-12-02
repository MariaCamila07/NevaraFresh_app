import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nevarapp/components/barra_total.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/direccion_tile.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/item_carrito_tile.dart';
import 'package:nevarapp/components/seccion_titulo.dart';
import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/models/argumentos.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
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
  EstadoDirecciones _direcciones = const EstadoDirecciones(
    direcciones: [],
    seleccionadaId: null,
  );
  bool _sincronizando = false;

  Future<void> _sincronizar(
    Future<List<ItemCarrito>> Function() accion,
  ) async {
    if (_sincronizando) {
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

  Future<void> _confirmar(CarritoArgs args) async {
    final pedido = args.onConfirmar();
    await Navigator.pushNamed(context, '/confirmado', arguments: pedido);
    if (!mounted) return;
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    if (_args == null) {
      final recibidos = ModalRoute.of(context)!.settings.arguments as CarritoArgs;
      _args = recibidos;
      _items = List.of(recibidos.items);
      _direcciones = recibidos.direcciones;
    }
    final args = _args!;
    final direccion = _direccionElegida();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrito'),
        bottom: _sincronizando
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
                    for (final item in _items)
                      ItemCarritoTile(
                        item: item,
                        producto: buscarProducto(args.productos, item.productoId),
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
                      onPressed: _sincronizando ? null : () => _elegirDireccion(args),
                    ),
                  ],
                ),
        ),
      ),
      bottomNavigationBar: _items.isEmpty
          ? null
          : BarraTotal(
              total: totalCarrito(_items, args.productos),
              textoBoton: 'Confirmar pedido',
              mensaje: direccion == null ? 'Falta la dirección de entrega' : null,
              onPressed: direccion == null || _sincronizando
                  ? null
                  : () => _confirmar(args),
            ),
    );
  }
}
