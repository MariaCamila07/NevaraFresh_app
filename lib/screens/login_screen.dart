import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/campo_texto.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/data/datos_simulados.dart';

/// Entrar. La autenticación es simulada con el cliente de ejemplo.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _correoController = TextEditingController(text: clienteDemo.correo);
  final _contrasenaController = TextEditingController(text: contrasenaDemo);
  String? _error;

  void _entrar() {
    final correo = _correoController.text.trim();
    final contrasena = _contrasenaController.text;
    if (correo.isEmpty || contrasena.isEmpty) {
      setState(() {
        _error = 'Escribe tu correo y tu contraseña';
      });
      return;
    }
    if (correo != clienteDemo.correo || contrasena != contrasenaDemo) {
      setState(() {
        _error = 'Correo o contraseña incorrectos';
      });
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      '/home',
      (route) => false,
      arguments: clienteDemo,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.eco, size: 72, color: verde),
                const SizedBox(height: 8),
                const Text(
                  'NevaraFresh',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Frescos a tu puerta',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 24),
                CampoTexto(controller: _correoController, etiqueta: 'Correo'),
                CampoTexto(
                  controller: _contrasenaController,
                  etiqueta: 'Contraseña',
                  oculto: true,
                  error: _error,
                ),
                BotonPrimario(texto: 'Entrar', onPressed: () => _entrar()),
                const SizedBox(height: 8),
                BotonSecundario(
                  texto: 'Crear cuenta',
                  onPressed: () => Navigator.pushNamed(context, '/registro'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _correoController.dispose();
    _contrasenaController.dispose();
    super.dispose();
  }
}
