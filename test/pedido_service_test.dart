import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/services/pedido_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  group('ItemCarrito', () {
    test('fromMap lee las columnas de public.items_carrito', () {
      final item = ItemCarrito.fromMap({
        'id': 'item-1',
        'cliente_id': 'cli-1',
        'producto_id': 'prod-1',
        'cantidad': 3,
      });

      expect(item.id, 'item-1');
      expect(item.clienteId, 'cli-1');
      expect(item.productoId, 'prod-1');
      expect(item.cantidad, 3);
    });

    test('toMap y copyWith serializan y actualizan campos correctamente', () {
      const original = ItemCarrito(
        id: 'item-1',
        clienteId: 'cli-1',
        productoId: 'prod-1',
        cantidad: 2,
      );

      final copia = original.copyWith(cantidad: 5);

      expect(copia.id, 'item-1');
      expect(copia.clienteId, 'cli-1');
      expect(copia.productoId, 'prod-1');
      expect(copia.cantidad, 5);
      expect(copia.toMap(), {
        'id': 'item-1',
        'cliente_id': 'cli-1',
        'producto_id': 'prod-1',
        'cantidad': 5,
      });
    });
  });

  group('Direccion', () {
    test('fromMap lee columnas id, cliente_id, direccion y ciudad', () {
      final dir = Direccion.fromMap({
        'id': 'dir-1',
        'cliente_id': 'cli-1',
        'direccion': 'Cra 100 # 5-20',
        'ciudad': 'Cali',
      });

      expect(dir.id, 'dir-1');
      expect(dir.clienteId, 'cli-1');
      expect(dir.direccion, 'Cra 100 # 5-20');
      expect(dir.ciudad, 'Cali');
    });

    test('toMap y copyWith serializan y actualizan campos correctamente', () {
      const original = Direccion(
        id: 'dir-1',
        clienteId: 'cli-1',
        direccion: 'Cra 100 # 5-20',
        ciudad: 'Cali',
      );

      final copia = original.copyWith(ciudad: 'Jamundí');

      expect(copia.id, 'dir-1');
      expect(copia.clienteId, 'cli-1');
      expect(copia.direccion, 'Cra 100 # 5-20');
      expect(copia.ciudad, 'Jamundí');
      expect(copia.toMap(), {
        'id': 'dir-1',
        'cliente_id': 'cli-1',
        'direccion': 'Cra 100 # 5-20',
        'ciudad': 'Jamundí',
      });
    });
  });

  group('PedidoService', () {
    late HttpServer server;
    late SupabaseClient client;
    late PedidoService service;
    late List<({String method, Uri uri, String prefer, String body})> requests;

    setUp(() async {
      requests = [];
      server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      server.listen((HttpRequest req) async {
        final body = await utf8.decoder.bind(req).join();
        requests.add((
          method: req.method,
          uri: req.uri,
          prefer: req.headers.value('prefer') ?? '',
          body: body,
        ));

        req.response.headers.contentType = ContentType.json;
        if (req.uri.path == '/rest/v1/direcciones') {
          if (req.method == 'GET') {
            req.response.write(jsonEncode([
              {
                'id': 'dir-1',
                'cliente_id': 'cli-1',
                'direccion': 'Cra 100 # 5-20',
                'ciudad': 'Cali',
              },
            ]));
          } else if (req.method == 'POST') {
            final payload = jsonDecode(body) as Map<String, dynamic>;
            req.response.statusCode = HttpStatus.created;
            req.response.write(jsonEncode({
              'id': 'dir-2',
              'cliente_id': payload['cliente_id'],
              'direccion': payload['direccion'],
              'ciudad': payload['ciudad'],
            }));
          } else if (req.method == 'DELETE') {
            if (req.uri.queryParameters['id'] == 'eq.dir-usada') {
              req.response.statusCode = HttpStatus.conflict;
              req.response.write(jsonEncode({
                'code': '23503',
                'message': 'update or delete on table "direcciones" violates foreign key constraint',
                'details': 'Key (id)=(dir-usada) is still referenced from table "pedidos".',
                'hint': null,
              }));
            } else {
              req.response.statusCode = HttpStatus.noContent;
            }
          }
        } else if (req.method == 'GET') {
          req.response.write(jsonEncode([
            {
              'id': 'item-1',
              'cliente_id': 'cli-1',
              'producto_id': 'prod-1',
              'cantidad': 2,
            },
          ]));
        } else if (req.method == 'POST') {
          final payload = jsonDecode(body) as Map<String, dynamic>;
          req.response.statusCode = HttpStatus.created;
          req.response.write(jsonEncode({
            'id': 'item-1',
            'cliente_id': payload['cliente_id'],
            'producto_id': payload['producto_id'],
            'cantidad': payload['cantidad'],
          }));
        } else if (req.method == 'PATCH') {
          final payload = jsonDecode(body) as Map<String, dynamic>;
          req.response.write(jsonEncode({
            'id': 'item-1',
            'cliente_id': 'cli-1',
            'producto_id': 'prod-1',
            'cantidad': payload['cantidad'],
          }));
        } else if (req.method == 'DELETE') {
          req.response.statusCode = HttpStatus.noContent;
        }
        await req.response.close();
      });

      client = SupabaseClient(
        'http://127.0.0.1:${server.port}',
        'anon-key',
        authOptions: const AuthClientOptions(autoRefreshToken: false),
      );
      service = PedidoService(client);
    });

    tearDown(() async {
      await client.dispose();
      await server.close(force: true);
    });

    test('obtenerCarrito consulta items_carrito filtrado por cliente_id', () async {
      final items = await service.obtenerCarrito('cli-1');

      expect(items, hasLength(1));
      expect(items.first.id, 'item-1');
      expect(items.first.cantidad, 2);
      expect(requests.single.method, 'GET');
      expect(requests.single.uri.path, '/rest/v1/items_carrito');
      expect(requests.single.uri.queryParameters['cliente_id'], 'eq.cli-1');
    });

    test('agregarAlCarrito hace upsert con onConflict cliente_id,producto_id', () async {
      final item = await service.agregarAlCarrito(
        clienteId: 'cli-1',
        productoId: 'prod-1',
        cantidad: 3,
      );

      expect(item.id, 'item-1');
      expect(item.cantidad, 3);
      expect(requests.single.method, 'POST');
      expect(requests.single.uri.path, '/rest/v1/items_carrito');
      expect(
        requests.single.uri.queryParameters['on_conflict'],
        'cliente_id,producto_id',
      );
      expect(requests.single.prefer, contains('resolution=merge-duplicates'));
      expect(jsonDecode(requests.single.body), {
        'cliente_id': 'cli-1',
        'producto_id': 'prod-1',
        'cantidad': 3,
      });
    });

    test('actualizarCantidadCarrito actualiza cantidad por itemId', () async {
      final item = await service.actualizarCantidadCarrito(
        itemId: 'item-1',
        cantidad: 4,
      );

      expect(item.cantidad, 4);
      expect(requests.single.method, 'PATCH');
      expect(requests.single.uri.path, '/rest/v1/items_carrito');
      expect(requests.single.uri.queryParameters['id'], 'eq.item-1');
      expect(jsonDecode(requests.single.body), {'cantidad': 4});
    });

    test('eliminarItemCarrito elimina la fila por itemId', () async {
      await service.eliminarItemCarrito('item-1');

      expect(requests.single.method, 'DELETE');
      expect(requests.single.uri.path, '/rest/v1/items_carrito');
      expect(requests.single.uri.queryParameters['id'], 'eq.item-1');
    });

    test('rechaza cantidades menores a 1 antes de llamar a Supabase', () async {
      await expectLater(
        () => service.agregarAlCarrito(
          clienteId: 'cli-1',
          productoId: 'prod-1',
          cantidad: 0,
        ),
        throwsArgumentError,
      );
      await expectLater(
        () => service.actualizarCantidadCarrito(
          itemId: 'item-1',
          cantidad: 0,
        ),
        throwsArgumentError,
      );
      expect(requests, isEmpty);
    });

    test('obtenerDirecciones consulta direcciones filtrado por cliente_id', () async {
      final direcciones = await service.obtenerDirecciones('cli-1');

      expect(direcciones, hasLength(1));
      expect(direcciones.first.id, 'dir-1');
      expect(direcciones.first.direccion, 'Cra 100 # 5-20');
      expect(direcciones.first.ciudad, 'Cali');
      expect(requests.single.method, 'GET');
      expect(requests.single.uri.path, '/rest/v1/direcciones');
      expect(requests.single.uri.queryParameters['cliente_id'], 'eq.cli-1');
    });

    test('crearDireccion inserta en direcciones y devuelve la Direccion creada', () async {
      final dir = await service.crearDireccion(
        clienteId: 'cli-1',
        direccion: 'Calle 5 # 38-12',
        ciudad: 'Cali',
      );

      expect(dir.id, 'dir-2');
      expect(dir.clienteId, 'cli-1');
      expect(dir.direccion, 'Calle 5 # 38-12');
      expect(dir.ciudad, 'Cali');
      expect(requests.single.method, 'POST');
      expect(requests.single.uri.path, '/rest/v1/direcciones');
      expect(jsonDecode(requests.single.body), {
        'cliente_id': 'cli-1',
        'direccion': 'Calle 5 # 38-12',
        'ciudad': 'Cali',
      });
    });

    test('eliminarDireccion borra una dirección sin pedidos asociados', () async {
      await service.eliminarDireccion('dir-1');

      expect(requests.single.method, 'DELETE');
      expect(requests.single.uri.path, '/rest/v1/direcciones');
      expect(requests.single.uri.queryParameters['id'], 'eq.dir-1');
    });

    test(
      'eliminarDireccion con error FK 23503 no borra y devuelve mensaje controlado',
      () async {
        await expectLater(
          () => service.eliminarDireccion('dir-usada'),
          throwsA(
            isA<PostgrestException>()
                .having((e) => e.code, 'code', '23503')
                .having(
                  (e) => e.message,
                  'message',
                  'No puedes eliminar una dirección usada en un pedido',
                ),
          ),
        );

        expect(
          PedidoService.mensajeError(
            const PostgrestException(message: 'fk', code: '23503'),
          ),
          'No puedes eliminar una dirección usada en un pedido',
        );
      },
    );
  });
}
