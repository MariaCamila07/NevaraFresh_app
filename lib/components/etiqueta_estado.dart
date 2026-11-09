import 'package:flutter/material.dart';

/// Pastilla de color con un texto corto ("Agotado", "Llegó hoy", ...).
class EtiquetaEstado extends StatelessWidget {
  final String texto;
  final Color fondo;
  final Color color;

  const EtiquetaEstado({
    super.key,
    required this.texto,
    required this.fondo,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: fondo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
      ),
    );
  }
}
