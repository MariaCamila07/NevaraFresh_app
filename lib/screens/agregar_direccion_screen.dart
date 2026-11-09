import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/campo_texto.dart';
import 'package:nevarapp/models/direccion.dart';

/// Formulario de nueva dirección. Recibe el id del cliente y devuelve la Direccion.
class AgregarDireccionScreen extends StatefulWidget {
  const AgregarDireccionScreen({super.key});

  @override
  State<AgregarDireccionScreen> createState() => _AgregarDireccionScreenState();
}

class _AgregarDireccionScreenState extends State<AgregarDireccionScreen> {
  final _direccionController = TextEditingController();
  final _ciudadController = TextEditingController(text: 'Cali');
  String? _error;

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
                texto: 'Guardar dirección',
                onPressed: () {
                  if (_direccionController.text.trim().isEmpty ||
                      _ciudadController.text.trim().isEmpty) {
                    setState(() {
                      _error = 'Escribe la dirección y la ciudad';
                    });
                    return;
                  }
                  Navigator.pop(
                    context,
                    Direccion(
                      id: 'd-${DateTime.now().microsecondsSinceEpoch}',
                      clienteId: clienteId,
                      direccion: _direccionController.text.trim(),
                      ciudad: _ciudadController.text.trim(),
                    ),
                  );
                },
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
