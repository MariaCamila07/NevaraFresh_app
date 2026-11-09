import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/pedido.dart';

/// Pantalla final del carrito: el pedido quedó recibido.
class PedidoConfirmadoScreen extends StatelessWidget {
  const PedidoConfirmadoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pedido = ModalRoute.of(context)!.settings.arguments as Pedido;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.check_circle, size: 96, color: verde),
                const SizedBox(height: 16),
                const Text(
                  '¡Pedido confirmado!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  'Pedido #${pedido.id} · ${formatoPrecio(pedido.total)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, color: Colors.black54),
                ),
                const SizedBox(height: 24),
                BotonPrimario(
                  texto: 'Ver mis pedidos',
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
