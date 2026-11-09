import 'package:flutter/material.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/aviso_disponibilidad.dart';
import 'package:nevarapp/models/producto.dart';

/// Producto agotado del que el cliente pidió ser avisado.
class AvisoDisponibilidadTile extends StatelessWidget {
  final AvisoDisponibilidad aviso;
  final Producto producto;
  final Function() onQuitar;

  const AvisoDisponibilidadTile({
    super.key,
    required this.aviso,
    required this.producto,
    required this.onQuitar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: decoracionTarjeta(),
      child: Row(
        children: [
          Text(producto.imagen, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  producto.nombre,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  'Pedido el ${formatoFecha(aviso.fechaSolicitud)}',
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => onQuitar(),
            icon: const Icon(Icons.notifications_off_outlined, color: verde),
          ),
        ],
      ),
    );
  }
}
