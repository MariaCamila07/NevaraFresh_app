import 'package:flutter/material.dart';
import 'package:nevarapp/core/tema.dart';

/// Barra inferior con las pestañas Inicio, Pedidos y Perfil.
class BarraNavegacion extends StatelessWidget {
  final int indice;
  final Function(int) onTap;

  const BarraNavegacion({super.key, required this.indice, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: indice,
      onTap: (i) => onTap(i),
      type: BottomNavigationBarType.fixed,
      selectedItemColor: verde,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Inicio'),
        BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Pedidos'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Perfil'),
      ],
    );
  }
}
