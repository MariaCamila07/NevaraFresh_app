import 'package:nevarapp/models/categoria.dart';
import 'package:nevarapp/models/cliente.dart';
import 'package:nevarapp/models/detalle_pedido.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/pedido.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/models/promocion.dart';

/// Datos de ejemplo (Cali). Cada lista sigue las columnas del MER v2.

const Cliente clienteDemo = Cliente(
  id: 'c-demo',
  nombre: 'Camila Rojas',
  correo: 'camila@correo.com',
);
const String contrasenaDemo = '123456';

/// Hoy a la hora indicada.
DateTime _hoy(int hora, int minuto) {
  final ahora = DateTime.now();
  return DateTime(ahora.year, ahora.month, ahora.day, hora, minuto);
}

/// Hace [dias] días a las 10:00.
DateTime _hace(int dias) {
  return _hoy(10, 0).subtract(Duration(days: dias));
}

List<Categoria> datosCategorias() {
  return const [
    Categoria(id: 'cat-frutas', nombre: 'Frutas', emoji: '🍓'),
    Categoria(id: 'cat-verduras', nombre: 'Verduras', emoji: '🥬'),
    Categoria(id: 'cat-lacteos', nombre: 'Lácteos', emoji: '🥛'),
    Categoria(id: 'cat-carnes', nombre: 'Carnes', emoji: '🍗'),
  ];
}

List<Producto> datosProductos() {
  return [
    Producto(
      id: 'p-fresa',
      categoriaId: 'cat-frutas',
      nombre: 'Fresa',
      presentacion: 'Bandeja 500 g',
      descripcion: 'Fresas dulces y firmes. Mejor consumir hoy.',
      precio: 8900,
      imagen: '🍓',
      stock: 12,
      fechaLlegada: _hoy(6, 30),
      descuentoRescate: 30,
    ),
    Producto(
      id: 'p-mango',
      categoriaId: 'cat-frutas',
      nombre: 'Mango Tommy',
      presentacion: 'Kilo',
      descripcion: 'Mango maduro, jugoso y de pulpa firme.',
      precio: 6500,
      imagen: '🥭',
      stock: 40,
      fechaLlegada: _hace(1),
    ),
    Producto(
      id: 'p-banano',
      categoriaId: 'cat-frutas',
      nombre: 'Banano',
      presentacion: 'Kilo',
      descripcion: 'Banano maduro, ideal para consumir pronto.',
      precio: 3200,
      imagen: '🍌',
      stock: 3,
      fechaLlegada: _hace(1),
      descuentoRescate: 25,
    ),
    Producto(
      id: 'p-aguacate',
      categoriaId: 'cat-frutas',
      nombre: 'Aguacate Hass',
      presentacion: 'Unidad',
      descripcion: 'Aguacate cremoso, en su punto.',
      precio: 4500,
      imagen: '🥑',
      stock: 0,
      fechaLlegada: _hace(3),
    ),
    Producto(
      id: 'p-lechuga',
      categoriaId: 'cat-verduras',
      nombre: 'Lechuga crespa',
      presentacion: 'Unidad',
      descripcion: 'Lechuga fresca de cultivo local.',
      precio: 2800,
      imagen: '🥬',
      stock: 25,
      fechaLlegada: _hoy(7, 10),
    ),
    Producto(
      id: 'p-tomate',
      categoriaId: 'cat-verduras',
      nombre: 'Tomate chonto',
      presentacion: 'Kilo',
      descripcion: 'Tomate rojo para ensalada y guisos.',
      precio: 5400,
      imagen: '🍅',
      stock: 18,
      fechaLlegada: _hace(1),
    ),
    Producto(
      id: 'p-zanahoria',
      categoriaId: 'cat-verduras',
      nombre: 'Zanahoria',
      presentacion: 'Kilo',
      descripcion: 'Zanahoria crocante, lavada.',
      precio: 2900,
      imagen: '🥕',
      stock: 4,
      fechaLlegada: _hace(2),
    ),
    Producto(
      id: 'p-leche',
      categoriaId: 'cat-lacteos',
      nombre: 'Leche entera',
      presentacion: 'Bolsa 1 L',
      descripcion: 'Leche entera pasteurizada.',
      precio: 4800,
      imagen: '🥛',
      stock: 30,
      fechaLlegada: _hoy(5, 45),
    ),
    Producto(
      id: 'p-queso',
      categoriaId: 'cat-lacteos',
      nombre: 'Queso campesino',
      presentacion: '500 g',
      descripcion: 'Queso fresco campesino.',
      precio: 11500,
      imagen: '🧀',
      stock: 0,
      fechaLlegada: _hace(4),
    ),
    Producto(
      id: 'p-pollo',
      categoriaId: 'cat-carnes',
      nombre: 'Pechuga de pollo',
      presentacion: 'Kilo',
      descripcion: 'Pechuga fresca sin piel.',
      precio: 16900,
      imagen: '🍗',
      stock: 9,
      fechaLlegada: _hoy(6, 0),
    ),
    Producto(
      id: 'p-molida',
      categoriaId: 'cat-carnes',
      nombre: 'Carne molida',
      presentacion: '500 g',
      descripcion: 'Carne de res molida, corte magro.',
      precio: 13800,
      imagen: '🥩',
      stock: 15,
      fechaLlegada: _hace(1),
    ),
  ];
}

List<Promocion> datosPromociones() {
  final ahora = DateTime.now();
  return [
    Promocion(
      id: 'pr-festivo-cali',
      categoriaId: 'cat-frutas',
      titulo: 'Festivo en Cali',
      subtitulo: 'Frutas frescas para disfrutar el puente',
      ciudad: 'Cali',
      imagen: '🍍',
      fechaInicio: ahora.subtract(const Duration(days: 1)),
      fechaFin: ahora.add(const Duration(days: 4)),
    ),
    Promocion(
      id: 'pr-bogota',
      categoriaId: 'cat-verduras',
      titulo: 'Mercado campesino',
      subtitulo: 'Verduras de la sabana',
      ciudad: 'Bogotá',
      imagen: '🥕',
      fechaInicio: ahora.subtract(const Duration(days: 1)),
      fechaFin: ahora.add(const Duration(days: 4)),
    ),
    Promocion(
      id: 'pr-pasada',
      categoriaId: 'cat-lacteos',
      titulo: 'Semana del lácteo',
      subtitulo: 'Ya terminó',
      ciudad: 'Cali',
      imagen: '🧀',
      fechaInicio: ahora.subtract(const Duration(days: 12)),
      fechaFin: ahora.subtract(const Duration(days: 5)),
    ),
  ];
}

List<Direccion> datosDirecciones() {
  return const [
    Direccion(
      id: 'd-casa',
      clienteId: 'c-demo',
      direccion: 'Cra 100 # 5-20, Ciudad Jardín',
      ciudad: 'Cali',
    ),
    Direccion(
      id: 'd-oficina',
      clienteId: 'c-demo',
      direccion: 'Calle 5 # 38-12, San Fernando',
      ciudad: 'Cali',
    ),
  ];
}

List<Pedido> datosPedidos() {
  return [
    Pedido(
      id: 1042,
      clienteId: 'c-demo',
      direccionId: 'd-casa',
      fecha: DateTime.now().subtract(const Duration(hours: 1)),
      estado: 'Preparando',
      total: 32500,
    ),
    Pedido(
      id: 1038,
      clienteId: 'c-demo',
      direccionId: 'd-casa',
      fecha: _hace(5),
      estado: 'Entregado',
      total: 26900,
    ),
    Pedido(
      id: 1031,
      clienteId: 'c-demo',
      direccionId: 'd-oficina',
      fecha: _hace(12),
      estado: 'Entregado',
      total: 28200,
    ),
  ];
}

/// Los precios unitarios son los de la fecha de compra (pueden diferir del actual).
List<DetallePedido> datosDetalles() {
  return const [
    DetallePedido(
      id: 'dp-1',
      pedidoId: 1042,
      productoId: 'p-fresa',
      cantidad: 2,
      precioUnitario: 9200,
    ),
    DetallePedido(
      id: 'dp-2',
      pedidoId: 1042,
      productoId: 'p-aguacate',
      cantidad: 1,
      precioUnitario: 4500,
      sustitutoId: 'p-mango',
      estadoSustitucion: 'Pendiente',
    ),
    DetallePedido(
      id: 'dp-3',
      pedidoId: 1042,
      productoId: 'p-leche',
      cantidad: 2,
      precioUnitario: 4800,
    ),
    DetallePedido(
      id: 'dp-4',
      pedidoId: 1038,
      productoId: 'p-tomate',
      cantidad: 2,
      precioUnitario: 5200,
    ),
    DetallePedido(
      id: 'dp-5',
      pedidoId: 1038,
      productoId: 'p-pollo',
      cantidad: 1,
      precioUnitario: 16500,
    ),
    DetallePedido(
      id: 'dp-6',
      pedidoId: 1031,
      productoId: 'p-mango',
      cantidad: 3,
      precioUnitario: 6000,
    ),
    DetallePedido(
      id: 'dp-7',
      pedidoId: 1031,
      productoId: 'p-leche',
      cantidad: 1,
      precioUnitario: 4600,
    ),
    DetallePedido(
      id: 'dp-8',
      pedidoId: 1031,
      productoId: 'p-lechuga',
      cantidad: 2,
      precioUnitario: 2800,
    ),
  ];
}
