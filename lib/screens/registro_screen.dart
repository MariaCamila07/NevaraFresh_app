import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/campo_texto.dart';
import 'package:nevarapp/models/cliente.dart';

/// Crear cuenta: arma un Cliente nuevo y entra a la app con él.
class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  String? _error;

  void _crear() {
    if (_nombreController.text.trim().isEmpty ||
        _correoController.text.trim().isEmpty ||
        _contrasenaController.text.isEmpty) {
      setState(() {
        _error = 'Completa nombre, correo y contraseña';
      });
      return;
    }
    final cliente = Cliente(
      id: 'c-${DateTime.now().microsecondsSinceEpoch}',
      nombre: _nombreController.text.trim(),
      correo: _correoController.text.trim(),
    );
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false,
      arguments: cliente,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crear cuenta')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoTexto(controller: _nombreController, etiqueta: 'Nombre'),
              CampoTexto(controller: _correoController, etiqueta: 'Correo'),
              CampoTexto(
                controller: _contrasenaController,
                etiqueta: 'Contraseña',
                oculto: true,
                error: _error,
              ),
              BotonPrimario(texto: 'Crear cuenta', onPressed: () => _crear()),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }
}
