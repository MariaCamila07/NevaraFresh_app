import 'package:flutter/material.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/promocion.dart';

/// Banner de festivo o promoción regional.
class BannerPromocion extends StatelessWidget {
  final Promocion promocion;

  const BannerPromocion({super.key, required this.promocion});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: naranjaClaro,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(promocion.imagen, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  promocion.titulo,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: naranja,
                  ),
                ),
                const SizedBox(height: 2),
                Text(promocion.subtitulo),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
