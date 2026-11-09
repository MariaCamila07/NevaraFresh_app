import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/core/tema.dart';

/// Mensaje para los estados de una pantalla.
/// tipo: 'cargando', 'vacio' o 'error'.
class EstadoVista extends StatelessWidget {
  final String tipo;
  final String mensaje;
  final Function()? onReintentar;

  const EstadoVista({
    super.key,
    required this.tipo,
    required this.mensaje,
    this.onReintentar,
  });

  @override
  Widget build(BuildContext context) {
    IconData icono = Icons.inbox_outlined;
    if (tipo == 'cargando') {
      icono = Icons.hourglass_empty;
    }
    if (tipo == 'error') {
      icono = Icons.error_outline;
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Icon(icono, size: 48, color: tipo == 'error' ? rojo : Colors.black38),
          const SizedBox(height: 12),
          Text(
            mensaje,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.black54),
          ),
          if (tipo == 'error' && onReintentar != null) ...[
            const SizedBox(height: 12),
            BotonSecundario(texto: 'Reintentar', onPressed: () => onReintentar!()),
          ],
        ],
      ),
    );
  }
}
