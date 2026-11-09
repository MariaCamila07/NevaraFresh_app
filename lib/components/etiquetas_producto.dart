import 'package:flutter/material.dart';
import 'package:nevarapp/components/etiqueta_estado.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/producto.dart';

/// Etiquetas de frescura, stock y rescate de un producto.
class EtiquetasProducto extends StatelessWidget {
  final Producto producto;

  const EtiquetasProducto({super.key, required this.producto});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (producto.llegoHoy)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: EtiquetaEstado(
              texto: '🌿 Llegó hoy · ${formatoHora(producto.fechaLlegada)}',
              fondo: verdeClaro,
              color: verde,
            ),
          ),
        if (producto.agotado)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: EtiquetaEstado(texto: 'Agotado', fondo: rojoClaro, color: rojo),
          ),
        if (producto.quedanPocas)
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: EtiquetaEstado(
              texto: 'Quedan pocas unidades',
              fondo: naranjaClaro,
              color: naranja,
            ),
          ),
        if (producto.esRescate)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: EtiquetaEstado(
              texto: 'Mejor consumir hoy · −${producto.descuentoRescate} %',
              fondo: naranjaClaro,
              color: naranja,
            ),
          ),
      ],
    );
  }
}
