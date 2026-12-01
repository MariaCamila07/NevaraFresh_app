import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/campo_texto.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/services/auth_service.dart';

/// Pantalla de ingreso con correo y contraseña mediante [AuthService].
class LoginScreen extends StatefulWidget {
  final AuthService authService;

  const LoginScreen({super.key, this.authService = const AuthService()});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _cargando = false;
  String? _error;

  Future<void> _entrar() async {
    final correo = _correoController.text.trim();
    final contrasena = _contrasenaController.text;
    if (correo.isEmpty || contrasena.isEmpty) {
      setState(() {
        _error = 'Escribe tu correo y tu contraseña';
      });
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final cliente = await widget.authService.signIn(correo, contrasena);
      if (!mounted) {
        return;
      }
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
        arguments: cliente,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _cargando = false;
        _error = AuthService.mensajeError(error);
      });
    }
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
                if (_cargando)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 12),
                    child: LinearProgressIndicator(),
                  ),
                BotonPrimario(
                  texto: _cargando ? 'Entrando...' : 'Entrar',
                  onPressed: _cargando ? null : _entrar,
                ),
                const SizedBox(height: 8),
                BotonSecundario(
                  texto: 'Crear cuenta',
                  onPressed: _cargando
                      ? null
                      : () => Navigator.pushNamed(context, '/registro'),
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
