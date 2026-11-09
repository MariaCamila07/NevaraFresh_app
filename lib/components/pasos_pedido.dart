import 'package:flutter/material.dart';
import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/core/tema.dart';

/// Los cuatro pasos del pedido, con el actual resaltado.
class PasosPedido extends StatelessWidget {
  final String estado;

  const PasosPedido({super.key, required this.estado});

  @override
  Widget build(BuildContext context) {
    final actual = estadosPedido.indexOf(estado);
    return Row(
      children: [
        for (var i = 0; i < estadosPedido.length; i++)
          Expanded(
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i <= actual ? verde : const Color(0xFFE0E0E0),
                  ),
                  child: Icon(
                    i <= actual ? Icons.check : Icons.circle_outlined,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  estadosPedido[i],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: i == actual ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
