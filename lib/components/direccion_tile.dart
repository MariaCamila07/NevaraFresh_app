import 'package:flutter/material.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/direccion.dart';

/// Dirección de entrega; marcada cuando es la elegida.
class DireccionTile extends StatelessWidget {
  final Direccion direccion;
  final bool seleccionada;
  final Function()? onTap;
  final Function()? onEliminar;

  const DireccionTile({
    super.key,
    required this.direccion,
    required this.seleccionada,
    this.onTap,
    this.onEliminar,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap == null ? null : () => onTap!(),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: seleccionada ? verde : const Color(0xFFE0E0E0),
            width: seleccionada ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              seleccionada ? Icons.check_circle : Icons.location_on_outlined,
              color: seleccionada ? verde : Colors.black45,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    direccion.direccion,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    direccion.ciudad,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            if (onEliminar != null)
              IconButton(
                onPressed: () => onEliminar!(),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}
