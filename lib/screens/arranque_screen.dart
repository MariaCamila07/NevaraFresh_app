import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/models/cliente.dart';
import 'package:nevarapp/screens/login_screen.dart';
import 'package:nevarapp/services/auth_service.dart';

/// Ruta `/`: sin sesión muestra el ingreso; con sesión carga el perfil y
/// pasa a `/home`.
class ArranqueScreen extends StatefulWidget {
  final AuthService authService;

  const ArranqueScreen({super.key, this.authService = const AuthService()});

  @override
  State<ArranqueScreen> createState() => _ArranqueScreenState();
}

class _ArranqueScreenState extends State<ArranqueScreen> {
  late bool _haySesion;
  String? _error;

  @override
  void initState() {
    super.initState();
    _haySesion = widget.authService.usuarioActual != null;
    if (_haySesion) {
      _cargarPerfil();
    }
  }

  Future<void> _cargarPerfil() async {
    Cliente? cliente;
    String? error;
    try {
      final usuario = widget.authService.usuarioActual;
      if (usuario != null) {
        cliente = await widget.authService.obtenerPerfil(usuario.id);
      }
      if (cliente == null) {
        error = 'No se encontró el perfil del cliente.';
      }
    } catch (e) {
      error = AuthService.mensajeError(e);
    }
    if (!mounted) {
      return;
    }
    if (cliente != null) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
        (route) => false,
        arguments: cliente,
      );
      return;
    }
    setState(() {
      _error = error;
    });
  }

  void _reintentar() {
    setState(() {
      _error = null;
    });
    _cargarPerfil();
  }

  Future<void> _salir() async {
    try {
      await widget.authService.signOut();
    } catch (_) {
      // Si falla la red, la sesión local puede haberse cerrado igual.
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _haySesion = widget.authService.usuarioActual != null;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_haySesion) {
      return LoginScreen(authService: widget.authService);
    }
    final error = _error;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: error == null
              ? const CircularProgressIndicator()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      EstadoVista(
                        tipo: 'error',
                        mensaje: error,
                        onReintentar: _reintentar,
                      ),
                      BotonSecundario(texto: 'Cerrar sesión', onPressed: _salir),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}
