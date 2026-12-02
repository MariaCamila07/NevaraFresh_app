import 'package:flutter/material.dart';
import 'package:nevarapp/components/aviso_sustitucion.dart';
import 'package:nevarapp/components/boton_secundario.dart';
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
  final bool cargando;
  final String? error;
  final Function() onReintentar;
  final Future<void> Function() onRefrescar;
  final Function() onVerCatalogo;
  final Function(Pedido) onAbrir;
  final Function(DetallePedido, bool) onResponderSustitucion;

  const PedidosPage({
    super.key,
    required this.pedidos,
    required this.detalles,
    required this.productos,
    required this.cargando,
    required this.error,
    required this.onReintentar,
    required this.onRefrescar,
    required this.onVerCatalogo,
    required this.onAbrir,
    required this.onResponderSustitucion,
  });

  bool _hayProducto(String id) {
    for (final producto in productos) {
      if (producto.id == id) {
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    if (cargando && pedidos.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Cargando tus pedidos...'),
          ],
        ),
      );
    }
    final mensajeError = error;
    if (mensajeError != null && pedidos.isEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: EstadoVista(
          tipo: 'error',
          mensaje: mensajeError,
          onReintentar: () => onReintentar(),
        ),
      );
    }
    if (pedidos.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => onRefrescar(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const EstadoVista(
                tipo: 'vacio',
                mensaje: 'Aún no has realizado ningún pedido',
              ),
              const SizedBox(height: 12),
              BotonSecundario(
                texto: 'Ver catálogo',
                icono: Icons.storefront_outlined,
                onPressed: () => onVerCatalogo(),
              ),
            ],
          ),
        ),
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
    return RefreshIndicator(
      onRefresh: () => onRefrescar(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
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
                    detalle.sustitutoId != null &&
                    _hayProducto(detalle.productoId) &&
                    _hayProducto(detalle.sustitutoId!))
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
      ),
    );
  }
}
