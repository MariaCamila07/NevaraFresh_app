import 'package:flutter/material.dart';
import 'package:nevarapp/components/aviso_disponibilidad_tile.dart';
import 'package:nevarapp/components/aviso_sustitucion.dart';
import 'package:nevarapp/components/banner_promocion.dart';
import 'package:nevarapp/components/barra_categorias.dart';
import 'package:nevarapp/components/barra_navegacion.dart';
import 'package:nevarapp/components/barra_total.dart';
import 'package:nevarapp/components/boton_carrito.dart';
import 'package:nevarapp/components/boton_primario.dart';
import 'package:nevarapp/components/boton_secundario.dart';
import 'package:nevarapp/components/campo_texto.dart';
import 'package:nevarapp/components/categoria_chip.dart';
import 'package:nevarapp/components/direccion_tile.dart';
import 'package:nevarapp/components/encabezado_perfil.dart';
import 'package:nevarapp/components/estado_vista.dart';
import 'package:nevarapp/components/etiqueta_estado.dart';
import 'package:nevarapp/components/etiquetas_producto.dart';
import 'package:nevarapp/components/fila_detalle.dart';
import 'package:nevarapp/components/item_carrito_tile.dart';
import 'package:nevarapp/components/pasos_pedido.dart';
import 'package:nevarapp/components/pedido_card.dart';
import 'package:nevarapp/components/precio_producto.dart';
import 'package:nevarapp/components/producto_card.dart';
import 'package:nevarapp/components/seccion_titulo.dart';
import 'package:nevarapp/components/selector_cantidad.dart';
import 'package:nevarapp/core/tema.dart';
import 'package:nevarapp/data/datos_simulados.dart';
import 'package:nevarapp/models/aviso_disponibilidad.dart';
import 'package:nevarapp/models/item_carrito.dart';

/// Galería de componentes (/galeria): cada componente aparece una sola vez.
class GaleriaScreen extends StatefulWidget {
  const GaleriaScreen({super.key});

  @override
  State<GaleriaScreen> createState() => _GaleriaScreenState();
}

class _GaleriaScreenState extends State<GaleriaScreen> {
  final _campoController = TextEditingController();
  int _cantidad = 2;
  int _tab = 0;
  String? _categoriaId;

  @override
  Widget build(BuildContext context) {
    final productos = datosProductos();
    final fresa = productos[0];
    final banano = productos[2];
    final aguacate = productos[3];
    final pedidos = datosPedidos();
    final direccion = datosDirecciones().first;
    final promocion = datosPromociones().first;
    final item = ItemCarrito(
      id: 'g-1',
      clienteId: clienteDemo.id,
      productoId: fresa.id,
      cantidad: _cantidad,
    );
    final aviso = AvisoDisponibilidad(
      id: 'g-2',
      clienteId: clienteDemo.id,
      productoId: aguacate.id,
      fechaSolicitud: DateTime.now(),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Galería de componentes')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SeccionTitulo(titulo: 'Botones'),
              BotonPrimario(texto: 'BotonPrimario', icono: Icons.check, onPressed: () {}),
              const SizedBox(height: 8),
              BotonSecundario(texto: 'BotonSecundario', onPressed: () {}),
              const SeccionTitulo(titulo: 'Campo de texto'),
              CampoTexto(controller: _campoController, etiqueta: 'CampoTexto'),
              const SeccionTitulo(titulo: 'Etiquetas'),
              const EtiquetaEstado(
                texto: 'EtiquetaEstado',
                fondo: verdeClaro,
                color: verde,
              ),
              const SizedBox(height: 8),
              EtiquetasProducto(producto: banano),
              const SeccionTitulo(titulo: 'Precio y cantidad'),
              PrecioProducto(producto: fresa, tamano: 20),
              SelectorCantidad(
                cantidad: _cantidad,
                puedeMenos: _cantidad > 1,
                puedeMas: _cantidad < fresa.stock,
                onMenos: () => setState(() {
                  _cantidad--;
                }),
                onMas: () => setState(() {
                  _cantidad++;
                }),
              ),
              const SeccionTitulo(titulo: 'Categorías'),
              CategoriaChip(
                emoji: '🥭',
                nombre: 'CategoriaChip',
                seleccionada: true,
                onTap: () {},
              ),
              BarraCategorias(
                categorias: datosCategorias(),
                seleccionadaId: _categoriaId,
                onSeleccionar: (id) => setState(() {
                  _categoriaId = id;
                }),
              ),
              const SeccionTitulo(titulo: 'Tarjetas de producto'),
              ProductoCard(producto: fresa, onTap: () {}, onAgregar: () {}),
              ProductoCard(producto: aguacate, onTap: () {}, onAgregar: () {}),
              const SeccionTitulo(titulo: 'Promoción'),
              BannerPromocion(promocion: promocion),
              const SeccionTitulo(titulo: 'Carrito'),
              ItemCarritoTile(
                item: item,
                producto: fresa,
                onMas: () => setState(() {
                  _cantidad++;
                }),
                onMenos: () => setState(() {
                  _cantidad--;
                }),
                onQuitar: () {},
              ),
              const SeccionTitulo(titulo: 'Dirección'),
              DireccionTile(
                direccion: direccion,
                seleccionada: true,
                onTap: () {},
                onEliminar: () {},
              ),
              const SeccionTitulo(titulo: 'Pedidos'),
              PedidoCard(pedido: pedidos[0], mostrarPasos: true, onTap: () {}),
              PasosPedido(estado: 'En camino'),
              AvisoSustitucion(
                nombreOriginal: 'Aguacate Hass',
                nombreSustituto: 'Mango Tommy',
                precioSustituto: 6500,
                onAceptar: () {},
                onRechazar: () {},
              ),
              const FilaDetalle(
                nombre: 'FilaDetalle',
                cantidad: 2,
                precioUnitario: 9200,
                subtotal: 18400,
              ),
              const SeccionTitulo(titulo: 'Perfil y avisos'),
              EncabezadoPerfil(cliente: clienteDemo),
              const SizedBox(height: 12),
              AvisoDisponibilidadTile(
                aviso: aviso,
                producto: aguacate,
                onQuitar: () {},
              ),
              const SeccionTitulo(titulo: 'Estados de pantalla'),
              const EstadoVista(tipo: 'cargando', mensaje: 'Cargando productos…'),
              const EstadoVista(tipo: 'vacio', mensaje: 'No hay nada por aquí'),
              EstadoVista(
                tipo: 'error',
                mensaje: 'No pudimos cargar los datos',
                onReintentar: () {},
              ),
              const SeccionTitulo(titulo: 'Barras'),
              Row(
                children: [
                  const Text('BotonCarrito'),
                  BotonCarrito(unidades: 3, onPressed: () {}),
                ],
              ),
              BarraTotal(
                total: 32500,
                textoBoton: 'BarraTotal',
                onPressed: () {},
              ),
              BarraNavegacion(
                indice: _tab,
                onTap: (i) => setState(() {
                  _tab = i;
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _campoController.dispose();
    super.dispose();
  }
}
