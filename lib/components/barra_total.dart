import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/core/formato.dart';

/// Barra inferior con el total y el botón de confirmar.
class BarraTotal extends StatelessWidget {
  final double total;
  final String textoBoton;
  final String? mensaje;
  final Function()? onPressed;

  const BarraTotal({
    super.key,
    required this.total,
    required this.textoBoton,
    required this.onPressed,
    this.mensaje,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [BoxShadow(color: Color(0x1A000000), blurRadius: 8)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mensaje != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(mensaje!, style: const TextStyle(color: Colors.black54)),
              ),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total', style: TextStyle(color: Colors.black54)),
                      Text(
                        formatoPrecio(total),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                BotonPrimario(texto: textoBoton, onPressed: onPressed),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
