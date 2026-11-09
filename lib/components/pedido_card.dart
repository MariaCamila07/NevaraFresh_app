import 'package:flutter/material.dart';
import 'package:nevarapp/components/etiqueta_estado.dart';
import 'package:nevarapp/components/pasos_pedido.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/pedido.dart';

/// Tarjeta de un pedido; con los pasos si está en curso.
class PedidoCard extends StatelessWidget {
  final Pedido pedido;
  final bool mostrarPasos;
  final Function() onTap;

  const PedidoCard({
    super.key,
    required this.pedido,
    required this.mostrarPasos,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final entregado = pedido.estado == 'Entregado';
    return GestureDetector(
      onTap: () => onTap(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: decoracionTarjeta(),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pedido #${pedido.id}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        formatoFecha(pedido.fecha),
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    EtiquetaEstado(
                      texto: pedido.estado,
                      fondo: entregado ? const Color(0xFFEEEEEE) : verdeClaro,
                      color: entregado ? Colors.black54 : verde,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatoPrecio(pedido.total),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ],
            ),
            if (mostrarPasos) ...[
              const SizedBox(height: 12),
              PasosPedido(estado: pedido.estado),
            ],
          ],
        ),
      ),
    );
  }
}
