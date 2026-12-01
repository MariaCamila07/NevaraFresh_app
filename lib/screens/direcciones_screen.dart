import 'dart:async';

import 'package:flutter/material.dart';
import 'package:nevarapp/components/direccion_tile.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/models/argumentos.dart';
import 'package:nevarapp/models/direccion.dart';

/// Elegir, agregar o eliminar la dirección de entrega.
class DireccionesScreen extends StatefulWidget {
  const DireccionesScreen({super.key});

  @override
  State<DireccionesScreen> createState() => _DireccionesScreenState();
}

class _DireccionesScreenState extends State<DireccionesScreen> {
  EstadoDirecciones? _estado;
  String? _eliminandoId;

  Future<void> _agregar(DireccionesArgs args) async {
    final result = await Navigator.pushNamed(
      context,
      '/agregar-direccion',
      arguments: args.clienteId,
    );
    if (result is Direccion) {
      setState(() {
        _estado = args.onAgregar(result);
      });
    }
  }

  /// Elimina en Supabase; si falla, la dirección se queda en la lista.
  Future<void> _eliminar(DireccionesArgs args, String id) async {
    setState(() {
      _eliminandoId = id;
    });
    try {
      final estado = await args.onEliminar(id);
      if (!mounted) {
        return;
      }
      setState(() {
        _estado = estado;
      });
    } finally {
      if (mounted) {
        setState(() {
          _eliminandoId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as DireccionesArgs;
    _estado ??= args.estado;
    final estado = _estado!;
    final ocupado = _eliminandoId != null;
    return Scaffold(
      appBar: AppBar(title: const Text('Dirección de entrega')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (ocupado) const LinearProgressIndicator(),
              if (estado.direcciones.isEmpty)
                const EstadoVista(
                  tipo: 'vacio',
                  mensaje: 'Aún no tienes direcciones. Agrega una con el botón +',
                ),
              for (final direccion in estado.direcciones)
                DireccionTile(
                  direccion: direccion,
                  seleccionada: direccion.id == estado.seleccionadaId,
                  onTap: ocupado
                      ? null
                      : () => setState(() {
                            _estado = args.onSeleccionar(direccion.id);
                          }),
                  onEliminar: ocupado
                      ? null
                      : () => unawaited(_eliminar(args, direccion.id)),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _agregar(args),
        child: const Icon(Icons.add),
      ),
    );
  }
}
