import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/campo_texto.dart';
import 'package:nevarapp/services/auth_service.dart';

/// Pantalla para crear una cuenta nueva y registrar el perfil en Supabase.
class RegistroScreen extends StatefulWidget {
  final AuthService authService;

  const RegistroScreen({super.key, this.authService = const AuthService()});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _nombreController = TextEditingController();
  final _correoController = TextEditingController();
  final _contrasenaController = TextEditingController();
  bool _cargando = false;
  String? _error;

  Future<void> _crear() async {
    final nombre = _nombreController.text.trim();
    final correo = _correoController.text.trim();
    final contrasena = _contrasenaController.text;
    if (nombre.isEmpty || correo.isEmpty || contrasena.isEmpty) {
      setState(() {
        _error = 'Completa nombre, correo y contraseña';
      });
      return;
    }
    if (contrasena.length < 6) {
      setState(() {
        _error = 'La contraseña debe tener al menos 6 caracteres';
      });
      return;
    }

    setState(() {
      _cargando = true;
      _error = null;
    });

    try {
      final cliente = await widget.authService.signUp(
        nombre: nombre,
        correo: correo,
        contrasena: contrasena,
      );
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
              if (_cargando)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(),
                ),
              BotonPrimario(
                texto: _cargando ? 'Creando cuenta...' : 'Crear cuenta',
                onPressed: _cargando ? null : _crear,
              ),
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
