import 'package:flutter/material.dart';

/// Botón de acción secundaria (tonal).
class BotonSecundario extends StatelessWidget {
  final String texto;
  final Function()? onPressed;
  final IconData? icono;

  const BotonSecundario({
    super.key,
    required this.texto,
    required this.onPressed,
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonal(
      onPressed: onPressed == null ? null : () => onPressed!(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icono != null) ...[
            Icon(icono, size: 20),
            const SizedBox(width: 8),
          ],
          Text(texto),
        ],
      ),
    );
  }
}
