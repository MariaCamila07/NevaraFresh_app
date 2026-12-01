import 'package:flutter/material.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/etiquetas_producto.dart';
import 'package:nevarapp/components/precio_producto.dart';
import 'package:nevarapp/components/selector_cantidad.dart';
import 'package:nevarapp/core/formato.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/models/argumentos.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/services/catalogo_service.dart';

/// Detalle del producto que recibe. Consulta Supabase para mostrar el stock
/// vigente. Devuelve un ResultadoDetalle al cerrarse.
class ProductoDetalleScreen extends StatefulWidget {
  final CatalogoService catalogoService;

  const ProductoDetalleScreen({
    super.key,
    this.catalogoService = const CatalogoService(),
  });

  @override
  State<ProductoDetalleScreen> createState() => _ProductoDetalleScreenState();
}

class _ProductoDetalleScreenState extends State<ProductoDetalleScreen> {
  bool _cargando = true;
  String? _error;
  Producto? _producto;
  int _cantidad = 1;
  bool _iniciado = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_iniciado) {
      _iniciado = true;
      _cargar();
    }
  }

  ProductoDetalleArgs get _args =>
      ModalRoute.of(context)!.settings.arguments as ProductoDetalleArgs;

  Future<void> _cargar() async {
    final id = _args.producto.id;
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final producto = await widget.catalogoService.obtenerProducto(id);
      if (!mounted) {
        return;
      }
      setState(() {
        _producto = producto;
        if (_cantidad > producto.stock && producto.stock > 0) {
          _cantidad = producto.stock;
        }
        _cargando = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = CatalogoService.mensajeError(error);
        _cargando = false;
      });
    }
  }

  Widget _imagen(Producto producto) {
    final url = CatalogoService.esArchivoImagen(producto.imagen)
        ? widget.catalogoService.urlImagenProducto(producto.imagen)
        : null;
    Widget contenido;
    if (url != null) {
      contenido = ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Image.network(
          url,
          width: 200,
          height: 200,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => const Icon(
            Icons.image_not_supported_outlined,
            size: 64,
            color: Colors.black38,
          ),
        ),
      );
    } else if (producto.imagen.isEmpty) {
      contenido = const Icon(Icons.eco_outlined, size: 64, color: verde);
    } else {
      contenido = Text(producto.imagen, style: const TextStyle(fontSize: 96));
    }
    return Center(
      child: Container(
        width: 200,
        height: 200,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: verdeClaro,
          borderRadius: BorderRadius.circular(24),
        ),
        child: contenido,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final args = _args;
    final producto = _producto;
    return Scaffold(
      appBar: AppBar(title: Text(producto?.nombre ?? args.producto.nombre)),
      body: SafeArea(
        child: _cargando
            ? const Center(
                child: EstadoVista(
                  tipo: 'cargando',
                  mensaje: 'Cargando producto...',
                ),
              )
            : _error != null || producto == null
                ? _vistaError(_error ?? 'No se pudo cargar el producto.')
                : _contenido(producto, args),
      ),
    );
  }

  Widget _vistaError(String mensaje) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            EstadoVista(
              tipo: 'error',
              mensaje: mensaje,
              onReintentar: () => _cargar(),
            ),
            const SizedBox(height: 8),
            BotonSecundario(
              texto: 'Volver al catálogo',
              icono: Icons.arrow_back,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contenido(Producto producto, ProductoDetalleArgs args) {
    // Si `fecha_llegada` viene vacía el modelo usa 1970: no se muestra esa línea.
    final tieneLlegada = producto.fechaLlegada.millisecondsSinceEpoch > 0;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _imagen(producto),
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
          if (tieneLlegada) ...[
            const SizedBox(height: 4),
            Text(
              'Llegó el ${formatoFecha(producto.fechaLlegada)} a las ${formatoHora(producto.fechaLlegada)}',
              style: const TextStyle(color: Colors.black54),
            ),
          ],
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
    );
  }
}
