import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/models/detalle_pedido.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/pedido.dart';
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

  group('Pedido y DetallePedido', () {
    test('Pedido fromMap, toMap y copyWith mapean columnas de public.pedidos', () {
      final fecha = DateTime(2026, 11, 30, 14, 30);
      final pedido = Pedido.fromMap({
        'id': 1042,
        'cliente_id': 'cli-1',
        'direccion_id': 'dir-1',
        'fecha': fecha.toIso8601String(),
        'estado': 'Recibido',
        'total': 17800,
      });

      expect(pedido.id, 1042);
      expect(pedido.clienteId, 'cli-1');
      expect(pedido.direccionId, 'dir-1');
      expect(pedido.estado, 'Recibido');
      expect(pedido.total, 17800.0);

      final copia = pedido.copyWith(estado: 'Preparando');
      expect(copia.estado, 'Preparando');
      expect(copia.toMap()['id'], 1042);
      expect(copia.toMap()['cliente_id'], 'cli-1');
      expect(copia.toMap()['direccion_id'], 'dir-1');
      expect(copia.toMap()['estado'], 'Preparando');
      expect(copia.toMap()['total'], 17800.0);
    });

    test('DetallePedido fromMap, toMap (con subtotal) y copyWith funcionan correctamente', () {
      final detalle = DetallePedido.fromMap({
        'id': 'dp-1',
        'pedido_id': 1042,
        'producto_id': 'prod-1',
        'cantidad': 2,
        'precio_unitario': 8900,
        'sustituto_id': null,
        'estado_sustitucion': null,
      });

      expect(detalle.subtotal, 17800.0);
      expect(detalle.toMap(), {
        'id': 'dp-1',
        'pedido_id': 1042,
        'producto_id': 'prod-1',
        'cantidad': 2,
        'precio_unitario': 8900.0,
        'subtotal': 17800.0,
        'sustituto_id': null,
        'estado_sustitucion': null,
      });

      final rechazada = detalle.copyWith(estadoSustitucion: 'Rechazada');
      expect(rechazada.subtotal, 0);
      expect(rechazada.toMap()['subtotal'], 0);
    });
  });

  group('PedidoService', () {
    late HttpServer server;
    late SupabaseClient client;
    late PedidoService service;
    late List<({String method, Uri uri, String prefer, String body})> requests;
    late List<Map<String, dynamic>> productosDb;
    late bool fallarDetalle;
    late bool fallarBorradoCarrito;

    setUp(() async {
      requests = [];
      fallarDetalle = false;
      fallarBorradoCarrito = false;
      productosDb = [
        {
          'id': 'prod-1',
          'categoria_id': 'cat-1',
          'nombre': 'Manzana roja',
          'presentacion': '1 kg',
          'descripcion': 'Fresca',
          'precio': 8900,
          'imagen': null,
          'stock': 10,
          'fecha_llegada': null,
          'descuento_rescate': null,
        },
        {
          'id': 'prod-agotado',
          'categoria_id': 'cat-1',
          'nombre': 'Fresa',
          'presentacion': '500 g',
          'descripcion': 'Fresca',
          'precio': 9500,
          'imagen': null,
          'stock': 0,
          'fecha_llegada': null,
          'descuento_rescate': null,
        },
      ];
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
        if (req.uri.path == '/rest/v1/productos') {
          req.response.write(jsonEncode(productosDb));
        } else if (req.uri.path == '/rest/v1/pedidos') {
          if (req.method == 'GET') {
            req.response.write(jsonEncode([
              {
                'id': 1002,
                'cliente_id': 'cli-1',
                'direccion_id': 'dir-1',
                'fecha': '2026-11-30T23:30:00Z',
                'estado': 'Recibido',
                'total': 17800,
              },
              {
                'id': 1001,
                'cliente_id': 'cli-1',
                'direccion_id': 'dir-1',
                'fecha': '2026-11-29T10:00:00Z',
                'estado': 'Entregado',
                'total': 8900,
              },
            ]));
          } else if (req.method == 'POST') {
            final payload = jsonDecode(body) as Map<String, dynamic>;
            req.response.statusCode = HttpStatus.created;
            req.response.write(jsonEncode({
              'id': 1001,
              'cliente_id': payload['cliente_id'],
              'direccion_id': payload['direccion_id'],
              'fecha': '2026-11-30T23:20:00Z',
              'estado': payload['estado'],
              'total': payload['total'],
            }));
          } else if (req.method == 'PATCH') {
            req.response.statusCode = HttpStatus.noContent;
          } else if (req.method == 'DELETE') {
            req.response.statusCode = HttpStatus.noContent;
          }
        } else if (req.uri.path == '/rest/v1/detalle_pedido') {
          if (req.method == 'GET') {
            req.response.write(jsonEncode([
              {
                'id': 'dp-1',
                'pedido_id': 1002,
                'producto_id': 'prod-1',
                'cantidad': 2,
                'precio_unitario': 8900,
                'sustituto_id': 'prod-2',
                'estado_sustitucion': 'Pendiente',
              },
            ]));
          } else if (req.method == 'PATCH') {
            req.response.statusCode = HttpStatus.noContent;
          } else if (fallarDetalle) {
            req.response.statusCode = HttpStatus.internalServerError;
            req.response.write(jsonEncode({
              'code': 'XX000',
              'message': 'fallo al insertar detalle',
            }));
          } else {
            final filas = (jsonDecode(body) as List).cast<Map<String, dynamic>>();
            req.response.statusCode = HttpStatus.created;
            req.response.write(jsonEncode([
              for (var i = 0; i < filas.length; i++)
                {
                  'id': 'dp-${i + 1}',
                  ...filas[i],
                  'sustituto_id': null,
                  'estado_sustitucion': null,
                },
            ]));
          }
        } else if (req.uri.path == '/rest/v1/direcciones') {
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
          if (req.uri.path == '/rest/v1/items_carrito' && fallarBorradoCarrito) {
            req.response.statusCode = HttpStatus.internalServerError;
            req.response.write(jsonEncode({
              'code': 'XX000',
              'message': 'fallo al vaciar carrito',
            }));
          } else {
            req.response.statusCode = HttpStatus.noContent;
          }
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

    test('vaciarCarrito elimina todas las filas de items_carrito del cliente', () async {
      await service.vaciarCarrito('cli-1');

      expect(requests.single.method, 'DELETE');
      expect(requests.single.uri.path, '/rest/v1/items_carrito');
      expect(requests.single.uri.queryParameters['cliente_id'], 'eq.cli-1');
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

    test(
      'crearPedido valida stock sin descontar productos.stock, inserta pedido y detalle y vacía carrito',
      () async {
        final resultado = await service.crearPedido(
          clienteId: 'cli-1',
          direccionId: 'dir-1',
          items: const [
            ItemCarrito(
              id: 'item-1',
              clienteId: 'cli-1',
              productoId: 'prod-1',
              cantidad: 2,
            ),
          ],
        );

        expect(resultado.pedido.id, 1001);
        expect(resultado.pedido.estado, 'Recibido');
        expect(resultado.pedido.total, 17800.0);
        expect(resultado.detalles, hasLength(1));
        expect(resultado.detalles.first.subtotal, 17800.0);
        expect(resultado.productosActualizados, hasLength(2));
        expect(resultado.carritoVaciado, isTrue);

        // Orden de operaciones y ausencia de actualización sobre productos.stock.
        expect(
          requests.map((r) => '${r.method} ${r.uri.path}').toList(),
          [
            'GET /rest/v1/productos',
            'POST /rest/v1/pedidos',
            'POST /rest/v1/detalle_pedido',
            'DELETE /rest/v1/items_carrito',
          ],
        );
        expect(
          requests.where(
            (r) => r.uri.path == '/rest/v1/productos' && r.method != 'GET',
          ),
          isEmpty,
        );
        expect(
          jsonDecode(requests[2].body),
          [
            {
              'pedido_id': 1001,
              'producto_id': 'prod-1',
              'cantidad': 2,
              'precio_unitario': 8900.0,
              'subtotal': 17800.0,
            },
          ],
        );
        expect(requests[3].uri.queryParameters['cliente_id'], 'eq.cli-1');
      },
    );

    test('crearPedido bloquea y lanza PedidoException si algún producto tiene stock == 0', () async {
      await expectLater(
        () => service.crearPedido(
          clienteId: 'cli-1',
          direccionId: 'dir-1',
          items: const [
            ItemCarrito(
              id: 'item-2',
              clienteId: 'cli-1',
              productoId: 'prod-agotado',
              cantidad: 1,
            ),
          ],
        ),
        throwsA(
          isA<PedidoException>()
              .having((e) => e.productosSinStock.map((p) => p.id), 'agotados', [
                'prod-agotado',
              ]),
        ),
      );

      expect(
        requests.map((r) => '${r.method} ${r.uri.path}').toList(),
        ['GET /rest/v1/productos'],
      );
    });

    test(
      'crearPedido borra el pedido creado y no vacía carrito si falla detalle_pedido',
      () async {
        fallarDetalle = true;

        await expectLater(
          () => service.crearPedido(
            clienteId: 'cli-1',
            direccionId: 'dir-1',
            items: const [
              ItemCarrito(
                id: 'item-1',
                clienteId: 'cli-1',
                productoId: 'prod-1',
                cantidad: 2,
              ),
            ],
          ),
          throwsA(isA<PostgrestException>()),
        );

        expect(
          requests.map((r) => '${r.method} ${r.uri.path}').toList(),
          [
            'GET /rest/v1/productos',
            'POST /rest/v1/pedidos',
            'POST /rest/v1/detalle_pedido',
            'DELETE /rest/v1/pedidos',
          ],
        );
        expect(requests.last.uri.queryParameters['id'], 'eq.1001');
      },
    );

    test(
      'crearPedido devuelve pedido exitoso con carritoVaciado false si falla borrado de items_carrito',
      () async {
        fallarBorradoCarrito = true;

        final resultado = await service.crearPedido(
          clienteId: 'cli-1',
          direccionId: 'dir-1',
          items: const [
            ItemCarrito(
              id: 'item-1',
              clienteId: 'cli-1',
              productoId: 'prod-1',
              cantidad: 2,
            ),
          ],
        );

        expect(resultado.pedido.id, 1001);
        expect(resultado.detalles, hasLength(1));
        expect(resultado.carritoVaciado, isFalse);
        expect(
          requests.map((r) => '${r.method} ${r.uri.path}').toList(),
          [
            'GET /rest/v1/productos',
            'POST /rest/v1/pedidos',
            'POST /rest/v1/detalle_pedido',
            'DELETE /rest/v1/items_carrito',
          ],
        );
      },
    );

    test(
      'obtenerPedidos consulta pedidos del cliente ordenados por fecha descendente',
      () async {
        final pedidos = await service.obtenerPedidos('cli-1');

        expect(pedidos, hasLength(2));
        expect(pedidos.first.id, 1002);
        expect(pedidos.last.id, 1001);
        expect(requests.single.method, 'GET');
        expect(requests.single.uri.path, '/rest/v1/pedidos');
        expect(requests.single.uri.queryParameters['cliente_id'], 'eq.cli-1');
        expect(
          requests.single.uri.queryParameters['order'],
          startsWith('fecha.desc'),
        );
      },
    );

    test(
      'obtenerDetallesPedidos devuelve lista vacía sin consultar si pedidoIds está vacía',
      () async {
        final detalles = await service.obtenerDetallesPedidos([]);

        expect(detalles, isEmpty);
        expect(requests, isEmpty);
      },
    );

    test(
      'obtenerDetallesPedidos consulta detalle_pedido por pedido_id in (...)',
      () async {
        final detalles = await service.obtenerDetallesPedidos([1002, 1001]);

        expect(detalles, hasLength(1));
        expect(detalles.first.id, 'dp-1');
        expect(detalles.first.pedidoId, 1002);
        expect(requests.single.method, 'GET');
        expect(requests.single.uri.path, '/rest/v1/detalle_pedido');
        expect(
          requests.single.uri.queryParameters['pedido_id'],
          'in.(1002,1001)',
        );
      },
    );

    test(
      'responderSustitucion aceptada actualiza detalle_pedido y total en pedidos',
      () async {
        const detalle = DetallePedido(
          id: 'dp-1',
          pedidoId: 1002,
          productoId: 'prod-1',
          cantidad: 2,
          precioUnitario: 6500,
          sustitutoId: 'prod-2',
          estadoSustitucion: 'Pendiente',
        );

        await service.responderSustitucion(
          detalle: detalle,
          aceptada: true,
          nuevoTotalPedido: 13000,
        );

        expect(
          requests.map((r) => '${r.method} ${r.uri.path}').toList(),
          ['PATCH /rest/v1/detalle_pedido', 'PATCH /rest/v1/pedidos'],
        );
        expect(requests[0].uri.queryParameters['id'], 'eq.dp-1');
        expect(jsonDecode(requests[0].body), {
          'estado_sustitucion': 'Aceptada',
          'precio_unitario': 6500.0,
          'subtotal': 13000.0,
        });
        expect(requests[1].uri.queryParameters['id'], 'eq.1002');
        expect(jsonDecode(requests[1].body), {'total': 13000.0});
      },
    );

    test(
      'responderSustitucion rechazada registra subtotal 0 y actualiza total en pedidos',
      () async {
        const detalle = DetallePedido(
          id: 'dp-1',
          pedidoId: 1002,
          productoId: 'prod-1',
          cantidad: 2,
          precioUnitario: 8900,
          sustitutoId: 'prod-2',
          estadoSustitucion: 'Pendiente',
        );

        await service.responderSustitucion(
          detalle: detalle,
          aceptada: false,
          nuevoTotalPedido: 0,
        );

        expect(
          requests.map((r) => '${r.method} ${r.uri.path}').toList(),
          ['PATCH /rest/v1/detalle_pedido', 'PATCH /rest/v1/pedidos'],
        );
        expect(jsonDecode(requests[0].body), {
          'estado_sustitucion': 'Rechazada',
          'precio_unitario': 8900.0,
          'subtotal': 0.0,
        });
        expect(jsonDecode(requests[1].body), {'total': 0.0});
      },
    );
  });
}
