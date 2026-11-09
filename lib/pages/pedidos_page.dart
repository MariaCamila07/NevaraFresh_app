import 'package:flutter/material.dart';
import 'package:nevarapp/components/aviso_sustitucion.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/pedido_card.dart';
import 'package:nevarapp/components/seccion_titulo.dart';
import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/models/detalle_pedido.dart';
import 'package:nevarapp/models/pedido.dart';
import 'package:nevarapp/models/producto.dart';

/// Mis pedidos: en curso (con avisos de sustitución) e historial.
class PedidosPage extends StatelessWidget {
  final List<Pedido> pedidos;
  final List<DetallePedido> detalles;
  final List<Producto> productos;
  final Function(Pedido) onAbrir;
  final Function(DetallePedido, bool) onResponderSustitucion;

  const PedidosPage({
    super.key,
    required this.pedidos,
    required this.detalles,
    required this.productos,
    required this.onAbrir,
    required this.onResponderSustitucion,
  });

  @override
  Widget build(BuildContext context) {
    if (pedidos.isEmpty) {
      return const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: EstadoVista(tipo: 'vacio', mensaje: 'Todavía no tienes pedidos'),
      );
    }
    final enCurso = <Pedido>[];
    final historial = <Pedido>[];
    for (final pedido in pedidos) {
      if (pedido.estado == 'Entregado') {
        historial.add(pedido);
      } else {
        enCurso.add(pedido);
      }
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (enCurso.isNotEmpty) const SeccionTitulo(titulo: 'En curso'),
          for (final pedido in enCurso) ...[
            PedidoCard(
              pedido: pedido,
              mostrarPasos: true,
              onTap: () => onAbrir(pedido),
            ),
            for (final detalle in detalles)
              if (detalle.pedidoId == pedido.id &&
                  detalle.estadoSustitucion == 'Pendiente' &&
                  detalle.sustitutoId != null)
                AvisoSustitucion(
                  nombreOriginal: buscarProducto(productos, detalle.productoId).nombre,
                  nombreSustituto: buscarProducto(productos, detalle.sustitutoId!).nombre,
                  precioSustituto: buscarProducto(productos, detalle.sustitutoId!).precioFinal,
                  onAceptar: () => onResponderSustitucion(detalle, true),
                  onRechazar: () => onResponderSustitucion(detalle, false),
                ),
          ],
          if (historial.isNotEmpty) const SeccionTitulo(titulo: 'Historial'),
          for (final pedido in historial)
            PedidoCard(
              pedido: pedido,
              mostrarPasos: false,
              onTap: () => onAbrir(pedido),
            ),
        ],
      ),
    );
  }
}
