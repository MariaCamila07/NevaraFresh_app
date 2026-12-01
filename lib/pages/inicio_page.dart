import 'package:flutter/material.dart';
import 'package:nevarapp/components/banner_promocion.dart';
import 'package:nevarapp/components/barra_categorias.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/producto_card.dart';
import 'package:nevarapp/components/seccion_titulo.dart';
import 'package:nevarapp/models/categoria.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/models/promocion.dart';

/// Inicio / catálogo. Muestra lo que la Screen le entrega y reporta con callbacks.
class InicioPage extends StatelessWidget {
  final String? ciudad;
  final List<Promocion> promociones;
  final List<Categoria> categorias;
  final String? categoriaId;
  final List<Producto> rescate;
  final List<Producto> productos;
  final bool cargando;
  final String? error;
  final Function() onReintentar;
  final String? Function(Producto) urlImagen;
  final Function(String?) onCategoria;
  final Function(Producto) onAbrir;
  final Function(Producto) onAgregar;

  const InicioPage({
    super.key,
    required this.ciudad,
    required this.promociones,
    required this.categorias,
    required this.categoriaId,
    required this.rescate,
    required this.productos,
    required this.cargando,
    required this.error,
    required this.onReintentar,
    required this.urlImagen,
    required this.onCategoria,
    required this.onAbrir,
    required this.onAgregar,
  });

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 12),
            Text('Cargando catálogo...'),
          ],
        ),
      );
    }
    final mensajeError = error;
    if (mensajeError != null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: EstadoVista(
          tipo: 'error',
          mensaje: mensajeError,
          onReintentar: () => onReintentar(),
        ),
      );
    }
    final ciudadActual = ciudad;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ciudadActual == null
                ? 'Agrega una dirección para ver las promociones de tu ciudad'
                : 'Entregamos en $ciudadActual',
            style: const TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 12),
          for (final promocion in promociones) BannerPromocion(promocion: promocion),
          if (categorias.isNotEmpty) ...[
            const SeccionTitulo(titulo: 'Categorías'),
            BarraCategorias(
              categorias: categorias,
              seleccionadaId: categoriaId,
              onSeleccionar: (id) => onCategoria(id),
            ),
          ],
          if (rescate.isNotEmpty && categoriaId == null) ...[
            const SeccionTitulo(
              titulo: 'Rescate de frescos',
              subtitulo: 'A punto de vencer, con descuento',
            ),
            for (final producto in rescate)
              ProductoCard(
                producto: producto,
                urlImagen: urlImagen(producto),
                onTap: () => onAbrir(producto),
                onAgregar: () => onAgregar(producto),
              ),
          ],
          SeccionTitulo(titulo: categoriaId == null ? 'Productos' : 'Productos de la categoría'),
          if (productos.isEmpty)
            EstadoVista(
              tipo: 'vacio',
              mensaje: categoriaId == null
                  ? 'No hay productos disponibles por ahora'
                  : 'No hay productos en esta categoría',
            )
          else
            for (final producto in productos)
              ProductoCard(
                producto: producto,
                urlImagen: urlImagen(producto),
                onTap: () => onAbrir(producto),
                onAgregar: () => onAgregar(producto),
              ),
        ],
      ),
    );
  }
}
