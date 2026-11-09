import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';

/// Aviso de que un producto del pedido se agotó y hay un sustituto sugerido.
class AvisoSustitucion extends StatelessWidget {
  final String nombreOriginal;
  final String nombreSustituto;
  final double precioSustituto;
  final Function() onAceptar;
  final Function() onRechazar;

  const AvisoSustitucion({
    super.key,
    required this.nombreOriginal,
    required this.nombreSustituto,
    required this.precioSustituto,
    required this.onAceptar,
    required this.onRechazar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: naranjaClaro,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$nombreOriginal se agotó',
            style: const TextStyle(fontWeight: FontWeight.bold, color: naranja),
          ),
          const SizedBox(height: 4),
          Text(
            'Te sugerimos $nombreSustituto a ${formatoPrecio(precioSustituto)}. '
            '¿Lo cambiamos en tu pedido?',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              BotonPrimario(texto: 'Aceptar', onPressed: () => onAceptar()),
              const SizedBox(width: 8),
              BotonSecundario(texto: 'Rechazar', onPressed: () => onRechazar()),
            ],
          ),
        ],
      ),
    );
  }
}
