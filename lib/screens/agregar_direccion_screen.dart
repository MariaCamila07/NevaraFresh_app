import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/campo_texto.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/services/pedido_service.dart';

/// Formulario de nueva dirección. Recibe el id del cliente, la guarda en Supabase
/// y devuelve la Direccion creada.
class AgregarDireccionScreen extends StatefulWidget {
  final PedidoService pedidoService;

  const AgregarDireccionScreen({
    super.key,
    this.pedidoService = const PedidoService(),
  });

  @override
  State<AgregarDireccionScreen> createState() => _AgregarDireccionScreenState();
}

class _AgregarDireccionScreenState extends State<AgregarDireccionScreen> {
  final _direccionController = TextEditingController();
  final _ciudadController = TextEditingController(text: 'Cali');
  bool _guardando = false;
  String? _error;

  Future<void> _guardar(String clienteId) async {
    final direccion = _direccionController.text.trim();
    final ciudad = _ciudadController.text.trim();
    if (direccion.isEmpty || ciudad.isEmpty) {
      setState(() {
        _error = 'Escribe la dirección y la ciudad';
      });
      return;
    }
    setState(() {
      _guardando = true;
      _error = null;
    });
    try {
      final Direccion creada = await widget.pedidoService.crearDireccion(
        clienteId: clienteId,
        direccion: direccion,
        ciudad: ciudad,
      );
      if (!mounted) {
        return;
      }
      Navigator.pop(context, creada);
    } catch (error) {
      if (!mounted) {
        return;
      }
      // Los datos escritos se conservan en los controladores.
      setState(() {
        _guardando = false;
        _error = PedidoService.mensajeError(error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final clienteId = ModalRoute.of(context)!.settings.arguments as String;
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva dirección')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CampoTexto(controller: _direccionController, etiqueta: 'Dirección'),
              CampoTexto(
                controller: _ciudadController,
                etiqueta: 'Ciudad',
                error: _error,
              ),
              BotonPrimario(
                texto: _guardando ? 'Guardando...' : 'Guardar dirección',
                onPressed: _guardando ? null : () => _guardar(clienteId),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _direccionController.dispose();
    _ciudadController.dispose();
    super.dispose();
  }
}
