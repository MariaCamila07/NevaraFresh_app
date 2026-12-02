import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nevarapp/components/barra_navegacion.dart';
import 'package:nevarapp/components/boton_carrito.dart';
import 'package:nevarapp/core/calculos.dart';
import 'package:nevarapp/data/datos_simulados.dart';
import 'package:nevarapp/models/argumentos.dart';
import 'package:nevarapp/models/aviso_disponibilidad.dart';
import 'package:nevarapp/models/categoria.dart';
import 'package:nevarapp/models/cliente.dart';
import 'package:nevarapp/models/detalle_pedido.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/pedido.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/models/promocion.dart';
import 'package:nevarapp/pages/inicio_page.dart';
import 'package:nevarapp/pages/pedidos_page.dart';
import 'package:nevarapp/pages/perfil_page.dart';
import 'package:nevarapp/screens/arranque_screen.dart';
import 'package:nevarapp/services/auth_service.dart';
import 'package:nevarapp/services/catalogo_service.dart';
import 'package:nevarapp/services/pedido_service.dart';

/// Screen anfitriona: guarda todos los datos de la app (en memoria) y
/// aloja las tres Pages. Las Pages reportan hacia arriba con callbacks.
class HomeScreen extends StatefulWidget {
  final AuthService authService;
  final CatalogoService catalogoService;
  final PedidoService pedidoService;

  const HomeScreen({
    super.key,
    this.authService = const AuthService(),
    this.catalogoService = const CatalogoService(),
    this.pedidoService = const PedidoService(),
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _titulos = ['NevaraFresh', 'Mis pedidos', 'Perfil'];

  int _tab = 0;
  bool _cerrandoSesion = false;
  bool _cargandoFoto = false;
  bool _cargandoCatalogo = true;
  bool _cargandoCarrito = false;
  bool _confirmandoPedido = false;
  String? _errorCatalogo;
  Cliente? _cliente;
  List<Categoria> _categorias = [];
  List<Producto> _productos = [];
  List<Promocion> _promociones = [];
  List<ItemCarrito> _carrito = [];
  List<Direccion> _direcciones = [];
  List<Pedido> _pedidos = [];
  List<DetallePedido> _detalles = [];
  List<AvisoDisponibilidad> _avisos = [];
  String? _direccionId;
  String? _categoriaId;

  void _iniciar(Cliente cliente) {
    final esDemo = cliente.id == clienteDemo.id;
    _cliente = cliente;
    // El catálogo ya no sale de datos simulados: se consulta en Supabase.
    _categorias = [];
    _productos = [];
    _promociones = [];
    _cargandoCatalogo = true;
    _cargandoCarrito = !esDemo;
    _confirmandoPedido = false;
    _errorCatalogo = null;
    _carrito = [];
    _avisos = [];
    _direcciones = esDemo ? datosDirecciones() : [];
    _pedidos = esDemo ? datosPedidos() : [];
    _detalles = esDemo ? datosDetalles() : [];
    _direccionId = _direcciones.isEmpty ? null : _direcciones.first.id;
    unawaited(_cargarCatalogo());
    if (!esDemo) {
      unawaited(_cargarAvisos(cliente.id));
      unawaited(_cargarDirecciones(cliente.id));
      unawaited(_cargarCarrito(cliente.id));
    }
  }

  /// Consulta el carrito del cliente en Supabase (T-12).
  Future<void> _cargarCarrito(String clienteId) async {
    try {
      final items = await widget.pedidoService.obtenerCarrito(clienteId);
      if (!mounted) {
        return;
      }
      setState(() {
        _carrito = List.of(items);
        _cargandoCarrito = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _cargandoCarrito = false;
      });
      _mostrarError(PedidoService.mensajeError(error));
    }
  }

  /// Consulta los avisos del cliente en Supabase (T-10).
  Future<void> _cargarAvisos(String clienteId) async {
    try {
      final avisos = await widget.catalogoService.obtenerAvisos(clienteId);
      if (!mounted) {
        return;
      }
      setState(() {
        _avisos = avisos;
      });
    } catch (error) {
      _mostrarError(CatalogoService.mensajeError(error));
    }
  }

  /// Consulta las direcciones del cliente en Supabase y elige la primera (T-14).
  Future<void> _cargarDirecciones(String clienteId) async {
    try {
      final direcciones = await widget.pedidoService.obtenerDirecciones(clienteId);
      if (!mounted) {
        return;
      }
      setState(() {
        _direcciones = direcciones;
        _direccionId = direcciones.isEmpty ? null : direcciones.first.id;
      });
    } catch (_) {
      _mostrarError('No se pudieron cargar tus direcciones.');
    }
  }

  void _mostrarError(String mensaje) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensaje)));
  }

  /// Consulta categorías, productos y promociones en Supabase (T-08).
  Future<void> _cargarCatalogo() async {
    try {
      final categorias = await widget.catalogoService.obtenerCategorias();
      final productos = await widget.catalogoService.obtenerProductos();
      final promociones = await widget.catalogoService.obtenerPromociones();
      if (!mounted) {
        return;
      }
      setState(() {
        _categorias = categorias;
        _productos = productos;
        _promociones = promociones;
        _cargandoCatalogo = false;
        _errorCatalogo = null;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorCatalogo = CatalogoService.mensajeError(error);
        _cargandoCatalogo = false;
      });
    }
  }

  void _reintentarCatalogo() {
    setState(() {
      _cargandoCatalogo = true;
      _errorCatalogo = null;
    });
    unawaited(_cargarCatalogo());
  }

  /// URL pública si `imagen` es una ruta de archivo en Storage; `null` si es un emoji.
  String? _urlImagen(Producto producto) {
    if (!CatalogoService.esArchivoImagen(producto.imagen)) {
      return null;
    }
    return widget.catalogoService.urlImagenProducto(producto.imagen);
  }

  String _nuevoId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ---------- datos derivados ----------

  Direccion? _direccionActual() {
    for (final direccion in _direcciones) {
      if (direccion.id == _direccionId) {
        return direccion;
      }
    }
    return null;
  }

  /// Regla definida: ciudad de la dirección elegida y fecha dentro del rango.
  List<Promocion> _promocionesVisibles() {
    final direccion = _direccionActual();
    final visibles = <Promocion>[];
    if (direccion == null) {
      return visibles;
    }
    final ahora = DateTime.now();
    for (final promocion in _promociones) {
      if (promocion.ciudad == direccion.ciudad &&
          !ahora.isBefore(promocion.fechaInicio) &&
          !ahora.isAfter(promocion.fechaFin)) {
        visibles.add(promocion);
      }
    }
    return visibles;
  }

  List<Producto> _productosRescate() {
    final rescate = <Producto>[];
    for (final producto in _productos) {
      if (producto.esRescate) {
        rescate.add(producto);
      }
    }
    return rescate;
  }

  /// Sin filtro, el catálogo no repite los productos de la sección de rescate.
  List<Producto> _productosCatalogo() {
    final lista = <Producto>[];
    for (final producto in _productos) {
      if (_categoriaId == null) {
        if (!producto.esRescate) {
          lista.add(producto);
        }
      } else if (producto.categoriaId == _categoriaId) {
        lista.add(producto);
      }
    }
    return lista;
  }

  bool _tieneAviso(String productoId) {
    for (final aviso in _avisos) {
      if (aviso.productoId == productoId) {
        return true;
      }
    }
    return false;
  }

  EstadoDirecciones _estadoDirecciones() {
    return EstadoDirecciones(
      direcciones: List.of(_direcciones),
      seleccionadaId: _direccionId,
    );
  }

  // ---------- catálogo y producto ----------

  void _filtrarCategoria(String? id) {
    setState(() {
      _categoriaId = id;
    });
  }

  Future<void> _agregarAlCarrito(Producto producto, int cantidad) async {
    if (producto.agotado) {
      _mostrarError('Este producto está agotado.');
      return;
    }
    if (cantidad < 1 || _cargandoCarrito) {
      return;
    }
    var indice = -1;
    for (var i = 0; i < _carrito.length; i++) {
      if (_carrito[i].productoId == producto.id) {
        indice = i;
        break;
      }
    }
    final existente = indice == -1 ? 0 : _carrito[indice].cantidad;
    final deseada = existente + cantidad;
    final nuevaCantidad = deseada > producto.stock ? producto.stock : deseada;

    final cliente = _cliente!;
    if (cliente.id == clienteDemo.id) {
      setState(() {
        if (indice == -1) {
          _carrito.add(ItemCarrito(
            id: _nuevoId(),
            clienteId: cliente.id,
            productoId: producto.id,
            cantidad: nuevaCantidad,
          ));
        } else {
          _carrito[indice] = _carrito[indice].copyWith(cantidad: nuevaCantidad);
        }
      });
      return;
    }

    try {
      final guardado = await widget.pedidoService.agregarAlCarrito(
        clienteId: cliente.id,
        productoId: producto.id,
        cantidad: nuevaCantidad,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        final actual = _carrito.indexWhere((i) => i.productoId == producto.id);
        if (actual == -1) {
          _carrito.add(guardado);
        } else {
          _carrito[actual] = guardado;
        }
      });
    } catch (error) {
      _mostrarError(PedidoService.mensajeError(error));
    }
  }

  /// Si ya hay aviso del producto lo borra en Supabase; si no, lo crea.
  /// Solo después de que Supabase responde se actualiza la lista de la pantalla.
  Future<void> _alternarAviso(Producto producto) async {
    final existente = _buscarAviso(producto.id);
    if (existente != null) {
      await _quitarAviso(existente);
      return;
    }
    final cliente = _cliente!;
    if (cliente.id == clienteDemo.id) {
      setState(() {
        _avisos.add(AvisoDisponibilidad(
          id: _nuevoId(),
          clienteId: cliente.id,
          productoId: producto.id,
          fechaSolicitud: DateTime.now(),
        ));
      });
      return;
    }
    try {
      final aviso = await widget.catalogoService.crearAviso(
        clienteId: cliente.id,
        productoId: producto.id,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _avisos.add(aviso);
      });
    } catch (error) {
      _mostrarError('No se pudo guardar el aviso. Intenta de nuevo.');
    }
  }

  Future<void> _quitarAviso(AvisoDisponibilidad aviso) async {
    if (_cliente!.id != clienteDemo.id) {
      try {
        await widget.catalogoService.eliminarAviso(aviso.id);
      } catch (error) {
        _mostrarError('No se pudo quitar el aviso. Intenta de nuevo.');
        return;
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _avisos.removeWhere((a) => a.id == aviso.id);
    });
  }

  AvisoDisponibilidad? _buscarAviso(String productoId) {
    for (final aviso in _avisos) {
      if (aviso.productoId == productoId) {
        return aviso;
      }
    }
    return null;
  }

  /// Avisos cuyo producto ya cargó (evita errores si llegan antes que los productos).
  List<AvisoDisponibilidad> _avisosVisibles() {
    return _avisos
        .where((a) => _productos.any((p) => p.id == a.productoId))
        .toList();
  }

  Future<void> _abrirProducto(Producto producto) async {
    final result = await Navigator.pushNamed(
      context,
      '/producto',
      arguments: ProductoDetalleArgs(
        producto: producto,
        avisado: _tieneAviso(producto.id),
      ),
    );
    if (result is ResultadoDetalle) {
      if (result.accion == 'agregar') {
        await _agregarAlCarrito(producto, result.cantidad);
      } else {
        await _alternarAviso(producto);
      }
    }
  }

  // ---------- carrito ----------

  Future<List<ItemCarrito>> _cambiarCantidad(String itemId, int delta) async {
    final indice = _carrito.indexWhere((i) => i.id == itemId);
    if (indice == -1) {
      return List.of(_carrito);
    }
    final actual = _carrito[indice];
    final producto = buscarProducto(_productos, actual.productoId);
    final nueva = actual.cantidad + delta;
    if (nueva < 1 || nueva > producto.stock) {
      return List.of(_carrito);
    }
    if (_cliente!.id == clienteDemo.id) {
      setState(() {
        _carrito[indice] = actual.copyWith(cantidad: nueva);
      });
      return List.of(_carrito);
    }
    final actualizado = await widget.pedidoService.actualizarCantidadCarrito(
      itemId: itemId,
      cantidad: nueva,
    );
    if (!mounted) {
      return List.of(_carrito);
    }
    setState(() {
      final pos = _carrito.indexWhere((i) => i.id == itemId);
      if (pos != -1) {
        _carrito[pos] = actualizado;
      }
    });
    return List.of(_carrito);
  }

  Future<List<ItemCarrito>> _quitarItem(String itemId) async {
    final indice = _carrito.indexWhere((i) => i.id == itemId);
    if (indice == -1) {
      return List.of(_carrito);
    }
    if (_cliente!.id == clienteDemo.id) {
      setState(() {
        _carrito.removeAt(indice);
      });
      return List.of(_carrito);
    }
    await widget.pedidoService.eliminarItemCarrito(itemId);
    if (!mounted) {
      return List.of(_carrito);
    }
    setState(() {
      _carrito.removeWhere((i) => i.id == itemId);
    });
    return List.of(_carrito);
  }

  void _abrirCarrito() {
    if (_cargandoCatalogo || _cargandoCarrito) {
      return;
    }
    if (_errorCatalogo != null && _carrito.isNotEmpty) {
      _mostrarError(_errorCatalogo!);
      return;
    }
    Navigator.pushNamed(
      context,
      '/carrito',
      arguments: CarritoArgs(
        clienteId: _cliente!.id,
        items: List.of(_carrito),
        productos: _productos,
        direcciones: _estadoDirecciones(),
        onCambiarCantidad: (itemId, delta) => _cambiarCantidad(itemId, delta),
        onQuitar: (itemId) => _quitarItem(itemId),
        onSeleccionarDireccion: (id) => _seleccionarDireccion(id),
        onAgregarDireccion: (direccion) => _agregarDireccion(direccion),
        onEliminarDireccion: (id) => _eliminarDireccion(id),
        onConfirmar: () => _confirmarPedido(),
      ),
    );
  }

  /// Confirma el pedido en Supabase (o en memoria para `clienteDemo`).
  Future<Pedido> _confirmarPedido() async {
    if (_confirmandoPedido) {
      throw const PedidoException('Ya estamos procesando tu pedido.');
    }
    final cliente = _cliente!;
    if (cliente.id == clienteDemo.id) {
      return _confirmarPedidoDemo();
    }
    final direccionId = _direccionId;
    if (direccionId == null) {
      throw const PedidoException('Elige o agrega una dirección de entrega.');
    }
    _confirmandoPedido = true;
    try {
      final resultado = await widget.pedidoService.crearPedido(
        clienteId: cliente.id,
        direccionId: direccionId,
        items: List.of(_carrito),
      );
      if (!resultado.carritoVaciado) {
        try {
          await widget.pedidoService.vaciarCarrito(cliente.id);
        } catch (_) {
          _mostrarError(
            'Tu pedido #${resultado.pedido.id} sí se creó, pero no se pudo limpiar el carrito.',
          );
        }
      }
      if (mounted) {
        setState(() {
          _pedidos.insert(0, resultado.pedido);
          _detalles.addAll(resultado.detalles);
          _productos = resultado.productosActualizados;
          _carrito = [];
          _tab = 1;
        });
      }
      return resultado.pedido;
    } on PedidoException catch (error) {
      if (error.productosSinStock.isNotEmpty && mounted) {
        final porId = {for (final p in error.productosSinStock) p.id: p};
        setState(() {
          _productos = [
            for (final p in _productos) porId[p.id] ?? p,
          ];
        });
      }
      rethrow;
    } finally {
      _confirmandoPedido = false;
    }
  }

  /// Convierte el carrito en un pedido "Recibido" en memoria para `clienteDemo`.
  Pedido _confirmarPedidoDemo() {
    var siguiente = 1000;
    for (final pedido in _pedidos) {
      if (pedido.id >= siguiente) {
        siguiente = pedido.id + 1;
      }
    }
    final nuevosDetalles = <DetallePedido>[];
    for (final item in _carrito) {
      final producto = buscarProducto(_productos, item.productoId);
      nuevosDetalles.add(DetallePedido(
        id: _nuevoId() + item.id,
        pedidoId: siguiente,
        productoId: producto.id,
        cantidad: item.cantidad,
        precioUnitario: producto.precioFinal,
      ));
    }
    final pedido = Pedido(
      id: siguiente,
      clienteId: _cliente!.id,
      direccionId: _direccionId!,
      fecha: DateTime.now(),
      estado: 'Recibido',
      total: totalCarrito(_carrito, _productos),
    );
    setState(() {
      _pedidos.insert(0, pedido);
      _detalles.addAll(nuevosDetalles);
      _carrito = [];
      _tab = 1;
    });
    return pedido;
  }

  // ---------- direcciones ----------

  EstadoDirecciones _seleccionarDireccion(String id) {
    setState(() {
      _direccionId = id;
    });
    return _estadoDirecciones();
  }

  EstadoDirecciones _agregarDireccion(Direccion direccion) {
    setState(() {
      _direcciones.add(direccion);
      _direccionId = direccion.id;
    });
    return _estadoDirecciones();
  }

  /// Elimina la dirección en Supabase. Si falla, la deja en la lista y avisa.
  Future<EstadoDirecciones> _eliminarDireccion(String id) async {
    try {
      await widget.pedidoService.eliminarDireccion(id);
    } catch (error) {
      _mostrarError(PedidoService.mensajeError(error));
      return _estadoDirecciones();
    }
    if (!mounted) {
      return _estadoDirecciones();
    }
    setState(() {
      for (var i = 0; i < _direcciones.length; i++) {
        if (_direcciones[i].id == id) {
          _direcciones.removeAt(i);
          break;
        }
      }
      if (_direccionId == id) {
        _direccionId = _direcciones.isEmpty ? null : _direcciones.first.id;
      }
    });
    return _estadoDirecciones();
  }

  Future<void> _abrirAgregarDireccion() async {
    final result = await Navigator.pushNamed(
      context,
      '/agregar-direccion',
      arguments: _cliente!.id,
    );
    if (result is Direccion) {
      _agregarDireccion(result);
    }
  }

  // ---------- pedidos ----------

  /// Regla propuesta: al aceptar, el renglón toma el precio del sustituto y se
  /// recalcula PEDIDOS.total. Una sustitución rechazada no se cobra.
  void _responderSustitucion(DetallePedido detalle, bool aceptada) {
    setState(() {
      for (var i = 0; i < _detalles.length; i++) {
        if (_detalles[i].id == detalle.id) {
          if (aceptada) {
            final sustituto = buscarProducto(_productos, detalle.sustitutoId!);
            _detalles[i] = detalle.copyWith(
              estadoSustitucion: 'Aceptada',
              precioUnitario: sustituto.precioFinal,
            );
          } else {
            _detalles[i] = detalle.copyWith(estadoSustitucion: 'Rechazada');
          }
        }
      }
      double total = 0;
      for (final d in _detalles) {
        if (d.pedidoId == detalle.pedidoId) {
          total += d.subtotal;
        }
      }
      for (var i = 0; i < _pedidos.length; i++) {
        if (_pedidos[i].id == detalle.pedidoId) {
          _pedidos[i] = _pedidos[i].copyWith(total: total);
        }
      }
    });
  }

  void _abrirPedido(Pedido pedido) {
    final detallesPedido = <DetallePedido>[];
    for (final detalle in _detalles) {
      if (detalle.pedidoId == pedido.id) {
        detallesPedido.add(detalle);
      }
    }
    Direccion? direccion;
    for (final d in _direcciones) {
      if (d.id == pedido.direccionId) {
        direccion = d;
      }
    }
    Navigator.pushNamed(
      context,
      '/pedido',
      arguments: PedidoDetalleArgs(
        pedido: pedido,
        detalles: detallesPedido,
        productos: _productos,
        direccion: direccion,
      ),
    );
  }

  // ---------- perfil ----------

  Future<void> _cambiarFoto() async {
    if (_cargandoFoto) {
      return;
    }
    Uint8List bytes;
    String extension;
    try {
      final archivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        imageQuality: 85,
      );
      // Cancelar la selección deja la foto como estaba.
      if (archivo == null) {
        return;
      }
      bytes = await archivo.readAsBytes();
      final partes = archivo.name.split('.');
      extension = partes.length > 1 ? partes.last : 'jpg';
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No se pudo abrir la imagen.')),
        );
      }
      return;
    }
    await _subirFoto(bytes, extension);
  }

  Future<void> _subirFoto(Uint8List bytes, String extension) async {
    if (!mounted || _cargandoFoto) {
      return;
    }
    setState(() {
      _cargandoFoto = true;
    });
    try {
      final ruta = await widget.authService.actualizarFotoPerfil(
        clienteId: _cliente!.id,
        bytes: bytes,
        extension: extension,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _cliente = _cliente!.copyWith(fotoUrl: ruta);
        _cargandoFoto = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _cargandoFoto = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AuthService.mensajeError(error)),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () => _subirFoto(bytes, extension),
          ),
        ),
      );
    }
  }

  Future<void> _cerrarSesion() async {
    if (_cerrandoSesion) {
      return;
    }
    setState(() {
      _cerrandoSesion = true;
    });
    try {
      await widget.authService.signOut();
    } catch (error) {
      if (!mounted) {
        return;
      }
      // Solo se queda en la app si la sesión sigue abierta.
      if (widget.authService.usuarioActual != null) {
        setState(() {
          _cerrandoSesion = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AuthService.mensajeError(error))),
        );
        return;
      }
    }
    if (!mounted) {
      return;
    }
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    if (_cliente == null) {
      // Al recargar en la web se llega aquí sin argumentos: se vuelve a
      // resolver la sesión en lugar de fallar.
      final argumentos = ModalRoute.of(context)?.settings.arguments;
      if (argumentos is! Cliente) {
        return ArranqueScreen(authService: widget.authService);
      }
      _iniciar(argumentos);
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(_titulos[_tab]),
        bottom: _cerrandoSesion
            ? const PreferredSize(
                preferredSize: Size.fromHeight(4),
                child: LinearProgressIndicator(),
              )
            : null,
        actions: [
          BotonCarrito(
            unidades: unidadesCarrito(_carrito),
            onPressed: () => _abrirCarrito(),
          ),
        ],
      ),
      body: SafeArea(
        child: IndexedStack(
          index: _tab,
          children: [
            InicioPage(
              ciudad: _direccionActual()?.ciudad,
              promociones: _promocionesVisibles(),
              categorias: _categorias,
              categoriaId: _categoriaId,
              rescate: _productosRescate(),
              productos: _productosCatalogo(),
              onCategoria: (id) => _filtrarCategoria(id),
              onAbrir: (producto) => _abrirProducto(producto),
              onAgregar: (producto) => unawaited(_agregarAlCarrito(producto, 1)),
              cargando: _cargandoCatalogo,
              error: _errorCatalogo,
              onReintentar: () => _reintentarCatalogo(),
              urlImagen: (producto) => _urlImagen(producto),
            ),
            PedidosPage(
              pedidos: _pedidos,
              detalles: _detalles,
              productos: _productos,
              onAbrir: (pedido) => _abrirPedido(pedido),
              onResponderSustitucion: (detalle, aceptada) =>
                  _responderSustitucion(detalle, aceptada),
            ),
            PerfilPage(
              cliente: _cliente!,
              fotoUrl: _cliente!.fotoUrl == null
                  ? null
                  : widget.authService.urlFotoPerfil(_cliente!.fotoUrl!),
              cargandoFoto: _cargandoFoto,
              onCambiarFoto: () => _cambiarFoto(),
              direcciones: _direcciones,
              direccionId: _direccionId,
              avisos: _avisosVisibles(),
              productos: _productos,
              onSeleccionarDireccion: (id) => _seleccionarDireccion(id),
              onEliminarDireccion: (id) => _eliminarDireccion(id),
              onAgregarDireccion: () => _abrirAgregarDireccion(),
              onQuitarAviso: (aviso) => unawaited(_quitarAviso(aviso)),
              onGaleria: () => Navigator.pushNamed(context, '/galeria'),
              onCerrarSesion: () => _cerrarSesion(),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BarraNavegacion(
        indice: _tab,
        onTap: (i) => setState(() {
          _tab = i;
        }),
      ),
    );
  }
}
