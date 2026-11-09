import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/etiquetas_producto.dart';
import 'package:nevarapp/components/precio_producto.dart';
import 'package:nevarapp/components/selector_cantidad.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/argumentos.dart';

/// Detalle del producto que recibe. Devuelve un ResultadoDetalle al cerrarse.
class ProductoDetalleScreen extends StatefulWidget {
  const ProductoDetalleScreen({super.key});

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  int _cantidad = 1;

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as ProductoDetalleArgs;
    final producto = args.producto;
    return Scaffold(
      appBar: AppBar(title: Text(producto.nombre)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 200,
                  height: 200,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: verdeClaro,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(producto.imagen, style: const TextStyle(fontSize: 96)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                producto.nombre,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              Text(
                producto.presentacion,
                style: const TextStyle(fontSize: 16, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              PrecioProducto(producto: producto, tamano: 22),
              const SizedBox(height: 8),
              EtiquetasProducto(producto: producto),
              const SizedBox(height: 8),
              Text(producto.descripcion),
              const SizedBox(height: 4),
              Text(
                'Llegó el ${formatoFecha(producto.fechaLlegada)} a las ${formatoHora(producto.fechaLlegada)}',
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 24),
              if (producto.agotado) ...[
                const Text(
                  'Este producto está agotado por ahora.',
                  style: TextStyle(color: rojo, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                BotonPrimario(
                  texto: args.avisado ? 'Quitar aviso' : 'Avísame',
                  icono: args.avisado
                      ? Icons.notifications_off_outlined
                      : Icons.notifications_active_outlined,
                  onPressed: () => Navigator.pop(
                    context,
                    const ResultadoDetalle(accion: 'avisar'),
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Cantidad', style: TextStyle(fontSize: 16)),
                    SelectorCantidad(
                      cantidad: _cantidad,
                      puedeMenos: _cantidad > 1,
                      puedeMas: _cantidad < producto.stock,
                      onMenos: () => setState(() {
                        _cantidad--;
                      }),
                      onMas: () => setState(() {
                        _cantidad++;
                      }),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                BotonPrimario(
                  texto: 'Agregar · ${formatoPrecio(_cantidad * producto.precioFinal)}',
                  icono: Icons.add_shopping_cart,
                  onPressed: () => Navigator.pop(
                    context,
                    ResultadoDetalle(accion: 'agregar', cantidad: _cantidad),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
