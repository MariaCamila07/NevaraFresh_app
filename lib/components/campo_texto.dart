import 'package:flutter/material.dart';

/// Campo de texto con etiqueta y mensaje de error opcional.
class CampoTexto extends StatelessWidget {
  final TextEditingController controller;
  final String etiqueta;
  final bool oculto;
  final String? error;

  const CampoTexto({
    super.key,
    required this.controller,
    required this.etiqueta,
    this.oculto = false,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        obscureText: oculto,
        decoration: InputDecoration(
          labelText: etiqueta,
          errorText: error,
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }
}
