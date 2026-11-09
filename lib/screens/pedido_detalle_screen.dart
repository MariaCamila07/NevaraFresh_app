import 'package:flutter/material.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/fila_detalle.dart';
import 'package:nevarapp/components/pasos_pedido.dart';
import 'package:nevarapp/components/seccion_titulo.dart';
import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/argumentos.dart';
import 'package:nevarapp/models/detalle_pedido.dart';

/// Detalle de pedido: productos, cantidades, precios unitarios y subtotales.
class PedidoDetalleScreen extends StatelessWidget {
  const PedidoDetalleScreen({super.key});

  String? _nota(DetallePedido detalle, PedidoDetalleArgs args) {
    final estado = detalle.estadoSustitucion;
    if (estado == null || detalle.sustitutoId == null) {
      return null;
    }
    final sustituto = buscarProducto(args.productos, detalle.sustitutoId!).nombre;
    if (estado == 'Aceptada') {
      return 'Sustituido por $sustituto';
    }
    if (estado == 'Rechazada') {
      return 'Sin entregar: rechazaste el sustituto';
    }
    return 'Sustitución pendiente: $sustituto';
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as PedidoDetalleArgs;
    final pedido = args.pedido;
    final direccion = args.direccion;
    return Scaffold(
      appBar: AppBar(title: Text('Pedido #${pedido.id}')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                formatoFecha(pedido.fecha),
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 12),
              PasosPedido(estado: pedido.estado),
              if (direccion != null) ...[
                const SeccionTitulo(titulo: 'Entrega en'),
                Text('${direccion.direccion}, ${direccion.ciudad}'),
              ],
              const SeccionTitulo(titulo: 'Productos'),
              if (args.detalles.isEmpty)
                const EstadoVista(tipo: 'vacio', mensaje: 'Este pedido no tiene productos'),
              for (final detalle in args.detalles)
                FilaDetalle(
                  nombre: buscarProducto(args.productos, detalle.productoId).nombre,
                  cantidad: detalle.cantidad,
                  precioUnitario: detalle.precioUnitario,
                  subtotal: detalle.subtotal,
                  nota: _nota(detalle, args),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Text(
                    formatoPrecio(pedido.total),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: verde,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
