import 'package:flutter/material.dart';

const Color verde = Color(0xFF2E7D32);
const Color verdeClaro = Color(0xFFE8F5E9);
const Color naranja = Color(0xFFE65100);
const Color naranjaClaro = Color(0xFFFFF3E0);
const Color rojo = Color(0xFFC62828);
const Color rojoClaro = Color(0xFFFFEBEE);

/// Tema de toda la app.
ThemeData crearTema() {
  return ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: verde),
    scaffoldBackgroundColor: const Color(0xFFF7F8F5),
  );
}

/// Fondo blanco con sombra suave que comparten las tarjetas.
BoxDecoration decoracionTarjeta() {
  return BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(16),
    boxShadow: const [
      BoxShadow(
        color: Color(0x292E7D32),
        blurRadius: 12,
        offset: Offset(0, 4),
      ),
    ],
  );
}
