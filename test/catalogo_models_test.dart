import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/models/categoria.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/models/promocion.dart';
import 'package:nevarapp/services/catalogo_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('Categoria', () {
    test('fromMap lee columnas de public.categorias y tolera emoji nulo', () {
      final categoria = Categoria.fromMap({
        'id': 'cat-1',
        'nombre': 'Frutas',
        'emoji': null,
      });

      expect(categoria.id, 'cat-1');
      expect(categoria.nombre, 'Frutas');
      expect(categoria.emoji, '');
    });

    test('toMap y copyWith serializan y actualizan campos correctamente', () {
      const original = Categoria(id: 'cat-1', nombre: 'Frutas', emoji: '🍎');
      final copia = original.copyWith(nombre: 'Frutas frescas');

      expect(copia.id, 'cat-1');
      expect(copia.nombre, 'Frutas frescas');
      expect(copia.emoji, '🍎');
      expect(copia.toMap(), {
        'id': 'cat-1',
        'nombre': 'Frutas frescas',
        'emoji': '🍎',
      });
    });
  });

  group('Producto', () {
    test('fromMap tolera columnas nulas de public.productos y precio entero', () {
      final producto = Producto.fromMap({
        'id': 'prod-1',
        'categoria_id': 'cat-1',
        'nombre': 'Fresa',
        'presentacion': '500 g',
        'descripcion': null,
        'precio': 9500,
        'imagen': null,
        'stock': 0,
        'fecha_llegada': null,
        'descuento_rescate': null,
      });

      expect(producto.id, 'prod-1');
      expect(producto.categoriaId, 'cat-1');
      expect(producto.nombre, 'Fresa');
      expect(producto.presentacion, '500 g');
      expect(producto.descripcion, '');
      expect(producto.precio, 9500.0);
      expect(producto.imagen, '');
      expect(producto.stock, 0);
      expect(producto.agotado, isTrue);
      expect(producto.llegoHoy, isFalse);
      expect(producto.descuentoRescate, isNull);
    });

    test('fromMap, toMap y copyWith funcionan con valores completos', () {
      final fecha = DateTime.now().toUtc();
      final producto = Producto.fromMap({
        'id': 'prod-2',
        'categoria_id': 'cat-1',
        'nombre': 'Manzana roja',
        'presentacion': '1 kg',
        'descripcion': 'Manzana roja fresca',
        'precio': 8900.5,
        'imagen': 'frutas/manzana.jpg',
        'stock': 4,
        'fecha_llegada': fecha.toIso8601String(),
        'descuento_rescate': 20,
      });

      expect(producto.precio, 8900.5);
      expect(producto.quedanPocas, isTrue);
      expect(producto.esRescate, isTrue);
      expect(producto.llegoHoy, isTrue);

      final actualizado = producto.copyWith(stock: 10);
      expect(actualizado.stock, 10);
      expect(actualizado.toMap()['categoria_id'], 'cat-1');
      expect(actualizado.toMap()['descuento_rescate'], 20);
      expect(actualizado.toMap()['imagen'], 'frutas/manzana.jpg');
    });
  });

  group('Promocion', () {
    test('fromMap tolera columnas nulas de public.promociones', () {
      final promo = Promocion.fromMap({
        'id': 'promo-1',
        'categoria_id': 'cat-1',
        'titulo': 'Festival de frutas',
        'subtitulo': null,
        'ciudad': null,
        'imagen': null,
        'fecha_inicio': null,
        'fecha_fin': null,
      });

      expect(promo.id, 'promo-1');
      expect(promo.categoriaId, 'cat-1');
      expect(promo.titulo, 'Festival de frutas');
      expect(promo.subtitulo, '');
      expect(promo.ciudad, isNull);
      expect(promo.imagen, '');
    });

    test('toMap y copyWith serializan y actualizan campos correctamente', () {
      final inicio = DateTime(2026, 11, 30, 8, 0);
      final fin = DateTime(2026, 12, 5, 23, 59);
      final promo = Promocion(
        id: 'promo-2',
        categoriaId: 'cat-1',
        titulo: 'Oferta',
        subtitulo: 'En Cali',
        ciudad: 'Cali',
        imagen: 'promos/cali.jpg',
        fechaInicio: inicio,
        fechaFin: fin,
      );

      final copia = promo.copyWith(titulo: 'Oferta especial');
      expect(copia.titulo, 'Oferta especial');
      expect(copia.toMap(), {
        'id': 'promo-2',
        'categoria_id': 'cat-1',
        'titulo': 'Oferta especial',
        'subtitulo': 'En Cali',
        'ciudad': 'Cali',
        'imagen': 'promos/cali.jpg',
        'fecha_inicio': inicio.toIso8601String(),
        'fecha_fin': fin.toIso8601String(),
      });
    });
  });

  group('CatalogoService', () {
    test('urlImagenProducto devuelve null si ruta es nula o vacía y URL pública en bucket productos', () {
      final client = SupabaseClient('https://ejemplo.supabase.co', 'anon-key');
      final service = CatalogoService(client);

      expect(service.urlImagenProducto(null), isNull);
      expect(service.urlImagenProducto(''), isNull);
      expect(service.urlImagenProducto('   '), isNull);
      expect(
        service.urlImagenProducto('frutas/manzana.jpg'),
        'https://ejemplo.supabase.co/storage/v1/object/public/productos/frutas/manzana.jpg',
      );
    });
  });
}
