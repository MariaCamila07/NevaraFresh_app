import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nevarapp/components/barra_total.dart';
import 'package:nevarapp/models/argumentos.dart';
import 'package:nevarapp/models/aviso_disponibilidad.dart';
import 'package:nevarapp/models/categoria.dart';
import 'package:nevarapp/models/cliente.dart';
import 'package:nevarapp/models/direccion.dart';
import 'package:nevarapp/models/item_carrito.dart';
import 'package:nevarapp/models/pedido.dart';
import 'package:nevarapp/models/producto.dart';
import 'package:nevarapp/models/promocion.dart';
import 'package:nevarapp/screens/carrito_screen.dart';
import 'package:nevarapp/screens/home_screen.dart';
import 'package:nevarapp/services/auth_service.dart';
import 'package:nevarapp/services/catalogo_service.dart';
import 'package:nevarapp/services/pedido_service.dart';

class _FakeAuthService extends AuthService {
  const _FakeAuthService();
}

class _FakeCatalogoService extends CatalogoService {
  final Future<List<Producto>> Function()? onObtenerProductos;

  const _FakeCatalogoService({
    this.onObtenerProductos,
  });

  @override
  Future<List<Categoria>> obtenerCategorias() => Future.value(const []);

  @override
  Future<List<Producto>> obtenerProductos() =>
      onObtenerProductos?.call() ?? Future.value(const []);

  @override
  Future<List<Promocion>> obtenerPromociones() => Future.value(const []);

  @override
  Future<List<AvisoDisponibilidad>> obtenerAvisos(String clienteId) =>
      Future.value(const []);
}

class _FakePedidoService extends PedidoService {
  final Future<List<ItemCarrito>> Function(String clienteId)? onObtenerCarrito;
  final Future<ItemCarrito> Function({
    required String clienteId,
    required String productoId,
    required int cantidad,
  })? onAgregarAlCarrito;
  final Future<ItemCarrito> Function({
    required String itemId,
    required int cantidad,
  })? onActualizarCantidadCarrito;
  final Future<void> Function(String itemId)? onEliminarItemCarrito;

  const _FakePedidoService({
    this.onObtenerCarrito,
    this.onAgregarAlCarrito,
    this.onActualizarCantidadCarrito,
    this.onEliminarItemCarrito,
  });

  @override
  Future<List<ItemCarrito>> obtenerCarrito(String clienteId) =>
      onObtenerCarrito?.call(clienteId) ?? Future.value(const []);

  @override
  Future<ItemCarrito> agregarAlCarrito({
    required String clienteId,
    required String productoId,
    required int cantidad,
  }) =>
      onAgregarAlCarrito!(
        clienteId: clienteId,
        productoId: productoId,
        cantidad: cantidad,
      );

  @override
  Future<ItemCarrito> actualizarCantidadCarrito({
    required String itemId,
    required int cantidad,
  }) =>
      onActualizarCantidadCarrito!(itemId: itemId, cantidad: cantidad);

  @override
  Future<void> eliminarItemCarrito(String itemId) =>
      onEliminarItemCarrito!(itemId);

  @override
  Future<List<Direccion>> obtenerDirecciones(String clienteId) =>
      Future.value(const []);
}

Producto _producto({
  required String id,
  required String nombre,
  required double precio,
  required int stock,
}) {
  return Producto(
    id: id,
    categoriaId: 'cat-1',
    nombre: nombre,
    presentacion: '500 g',
    precio: precio,
    imagen: '🍓',
    stock: stock,
    fechaLlegada: DateTime(2026, 11, 20),
  );
}

CarritoArgs _crearArgs({
  required List<ItemCarrito> items,
  required List<Producto> productos,
  Future<List<ItemCarrito>> Function(String itemId, int delta)?
      onCambiarCantidad,
  Future<List<ItemCarrito>> Function(String itemId)? onQuitar,
}) {
  return CarritoArgs(
    clienteId: 'cli-1',
    items: items,
    productos: productos,
    direcciones: const EstadoDirecciones(
      direcciones: [
        Direccion(
          id: 'dir-1',
          clienteId: 'cli-1',
          direccion: 'Cra 100 # 5-20',
          ciudad: 'Cali',
        ),
      ],
      seleccionadaId: 'dir-1',
    ),
    onCambiarCantidad: onCambiarCantidad ?? (_, _) async => items,
    onQuitar: onQuitar ?? (_) async => items,
    onSeleccionarDireccion: (_) =>
        const EstadoDirecciones(direcciones: [], seleccionadaId: null),
    onAgregarDireccion: (_) =>
        const EstadoDirecciones(direcciones: [], seleccionadaId: null),
    onEliminarDireccion: (_) async =>
        const EstadoDirecciones(direcciones: [], seleccionadaId: null),
    onConfirmar: () => Pedido(
      id: 1,
      clienteId: 'cli-1',
      direccionId: 'dir-1',
      fecha: DateTime(2026, 12, 1),
      estado: 'Recibido',
      total: 0,
    ),
  );
}

Widget _montarCarrito(CarritoArgs args) {
  return MaterialApp(
    home: Builder(
      builder: (context) => Scaffold(
        body: TextButton(
          onPressed: () =>
              Navigator.pushNamed(context, '/carrito', arguments: args),
          child: const Text('Abrir carrito'),
        ),
      ),
    ),
    routes: {
      '/carrito': (_) => const CarritoScreen(),
    },
  );
}

void main() {
  group('CarritoScreen', () {
    testWidgets(
      'muestra estado vacío "Tu carrito está vacío" y botón para volver al catálogo',
      (tester) async {
        final args = _crearArgs(items: const [], productos: const []);
        await tester.pumpWidget(_montarCarrito(args));

        await tester.tap(find.text('Abrir carrito'));
        await tester.pumpAndSettle();

        expect(find.text('Tu carrito está vacío'), findsOneWidget);
        expect(find.text('Volver al catálogo'), findsOneWidget);

        await tester.tap(find.text('Volver al catálogo'));
        await tester.pumpAndSettle();

        expect(find.text('Abrir carrito'), findsOneWidget);
        expect(find.text('Tu carrito está vacío'), findsNothing);
      },
    );

    testWidgets(
      'permite quitar un producto agotado, muestra carga e ignora toques repetidos',
      (tester) async {
        final fresaAgotada = _producto(
          id: 'p-1',
          nombre: 'Fresa orgánica',
          precio: 8000,
          stock: 0,
        );
        final mango = _producto(
          id: 'p-2',
          nombre: 'Mango Tommy',
          precio: 5000,
          stock: 4,
        );
        final items = [
          const ItemCarrito(
            id: 'item-1',
            clienteId: 'cli-1',
            productoId: 'p-1',
            cantidad: 2,
          ),
          const ItemCarrito(
            id: 'item-2',
            clienteId: 'cli-1',
            productoId: 'p-2',
            cantidad: 1,
          ),
        ];

        final completer = Completer<List<ItemCarrito>>();
        var llamadasQuitar = 0;

        final args = _crearArgs(
          items: items,
          productos: [fresaAgotada, mango],
          onQuitar: (itemId) {
            llamadasQuitar++;
            expect(itemId, 'item-1');
            return completer.future;
          },
        );

        await tester.pumpWidget(_montarCarrito(args));
        await tester.tap(find.text('Abrir carrito'));
        await tester.pumpAndSettle();

        expect(find.text('Fresa orgánica'), findsOneWidget);
        expect(find.text('Agotado'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BarraTotal),
            matching: find.text(r'$21.000'),
          ),
          findsOneWidget,
        );

        // El botón de eliminar del ítem agotado inicia la sincronización.
        await tester.tap(find.byIcon(Icons.delete_outline).first);
        await tester.pump();

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(llamadasQuitar, 1);

        // Un segundo toque mientras sincroniza se ignora.
        await tester.tap(find.byIcon(Icons.delete_outline).first);
        await tester.pump();
        expect(llamadasQuitar, 1);

        completer.complete([items[1]]);
        await tester.pumpAndSettle();

        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.text('Fresa orgánica'), findsNothing);
        expect(find.text('Mango Tommy'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BarraTotal),
            matching: find.text(r'$5.000'),
          ),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'muestra SnackBar con "Reintentar" si falla sincronizar y mantiene el carrito como estaba',
      (tester) async {
        final mango = _producto(
          id: 'p-2',
          nombre: 'Mango Tommy',
          precio: 5000,
          stock: 5,
        );
        const itemInicial = ItemCarrito(
          id: 'item-2',
          clienteId: 'cli-1',
          productoId: 'p-2',
          cantidad: 1,
        );

        var intentos = 0;
        var primerCompleter = Completer<List<ItemCarrito>>();
        var segundoCompleter = Completer<List<ItemCarrito>>();

        final args = _crearArgs(
          items: const [itemInicial],
          productos: [mango],
          onCambiarCantidad: (itemId, delta) {
            intentos++;
            expect(itemId, 'item-2');
            expect(delta, 1);
            return intentos == 1
                ? primerCompleter.future
                : segundoCompleter.future;
          },
        );

        await tester.pumpWidget(_montarCarrito(args));
        await tester.tap(find.text('Abrir carrito'));
        await tester.pumpAndSettle();

        expect(find.text('1'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BarraTotal),
            matching: find.text(r'$5.000'),
          ),
          findsOneWidget,
        );

        await tester.tap(find.byIcon(Icons.add_circle_outline));
        await tester.pump();

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(intentos, 1);

        // Toque repetido mientras sincroniza se ignora.
        await tester.tap(find.byIcon(Icons.add_circle_outline));
        await tester.pump();
        expect(intentos, 1);

        primerCompleter.completeError(const SocketException('Sin internet'));
        await tester.pumpAndSettle();

        // Carrito queda como estaba y aparece SnackBar con "Reintentar".
        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.text('1'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BarraTotal),
            matching: find.text(r'$5.000'),
          ),
          findsOneWidget,
        );
        expect(
          find.text('Error de conexión. Verifica tu internet e intenta de nuevo.'),
          findsOneWidget,
        );
        expect(find.text('Reintentar'), findsOneWidget);

        await tester.tap(find.text('Reintentar'));
        await tester.pump();
        expect(intentos, 2);
        expect(find.byType(LinearProgressIndicator), findsOneWidget);

        segundoCompleter.complete([itemInicial.copyWith(cantidad: 2)]);
        await tester.pumpAndSettle();

        expect(find.byType(LinearProgressIndicator), findsNothing);
        expect(find.text('2'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BarraTotal),
            matching: find.text(r'$10.000'),
          ),
          findsOneWidget,
        );
      },
    );
  });

  group('HomeScreen carrito', () {
    const clienteReal = Cliente(
      id: 'cli-real',
      nombre: 'Ana Gómez',
      correo: 'ana@correo.com',
    );

    Widget montarHome({
      required Cliente cliente,
      required CatalogoService catalogoService,
      required PedidoService pedidoService,
      Widget Function(BuildContext)? productoRoute,
    }) {
      return MaterialApp(
        onGenerateRoute: (settings) {
          if (settings.name == '/') {
            return MaterialPageRoute(
              settings: RouteSettings(name: '/home', arguments: cliente),
              builder: (_) => HomeScreen(
                authService: const _FakeAuthService(),
                catalogoService: catalogoService,
                pedidoService: pedidoService,
              ),
            );
          }
          if (settings.name == '/carrito') {
            return MaterialPageRoute(
              settings: settings,
              builder: (_) => const CarritoScreen(),
            );
          }
          if (settings.name == '/producto' && productoRoute != null) {
            return MaterialPageRoute(
              settings: settings,
              builder: productoRoute,
            );
          }
          return null;
        },
      );
    }

    testWidgets(
      'no abre carrito mientras carga y suma cantidad existente respetando stock',
      (tester) async {
        final mango = _producto(
          id: 'p-2',
          nombre: 'Mango Tommy',
          precio: 5000,
          stock: 3,
        );
        final carritoCompleter = Completer<List<ItemCarrito>>();
        int? cantidadEnviada;

        final catalogo = _FakeCatalogoService(
          onObtenerProductos: () async => [mango],
        );
        final pedido = _FakePedidoService(
          onObtenerCarrito: (_) => carritoCompleter.future,
          onAgregarAlCarrito: ({
            required clienteId,
            required productoId,
            required cantidad,
          }) async {
            cantidadEnviada = cantidad;
            return ItemCarrito(
              id: 'item-db',
              clienteId: clienteId,
              productoId: productoId,
              cantidad: cantidad,
            );
          },
        );

        await tester.pumpWidget(
          montarHome(
            cliente: clienteReal,
            catalogoService: catalogo,
            pedidoService: pedido,
          ),
        );
        await tester.pump();

        // El carrito sigue cargando: tocar el icono no abre CarritoScreen.
        await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
        await tester.pump();
        expect(find.text('Carrito'), findsNothing);

        carritoCompleter.complete([
          const ItemCarrito(
            id: 'item-db',
            clienteId: 'cli-real',
            productoId: 'p-2',
            cantidad: 2,
          ),
        ]);
        await tester.pumpAndSettle();

        expect(find.text(' 2'), findsOneWidget);

        // Agrega 1 más: suma 2 + 1 = 3 (stock máximo).
        await tester.tap(find.byIcon(Icons.add_shopping_cart));
        await tester.pumpAndSettle();

        expect(cantidadEnviada, 3);
        expect(find.text(' 3'), findsOneWidget);

        // Agregar otra unidad respeta el tope de stock (3).
        await tester.tap(find.byIcon(Icons.add_shopping_cart));
        await tester.pumpAndSettle();

        expect(cantidadEnviada, 3);
        expect(find.text(' 3'), findsOneWidget);

        // Con catálogo y carrito cargados, ya permite abrir el carrito.
        await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
        await tester.pumpAndSettle();
        expect(find.text('Carrito'), findsOneWidget);
        expect(find.text('Mango Tommy'), findsOneWidget);
      },
    );

    testWidgets(
      'muestra aviso y no llama a Supabase si se intenta agregar un producto agotado',
      (tester) async {
        final fresaAgotada = _producto(
          id: 'p-1',
          nombre: 'Fresa orgánica',
          precio: 8000,
          stock: 0,
        );
        var llamoAgregar = false;

        final catalogo = _FakeCatalogoService(
          onObtenerProductos: () async => [fresaAgotada],
        );
        final pedido = _FakePedidoService(
          onObtenerCarrito: (_) async => const [],
          onAgregarAlCarrito: ({
            required clienteId,
            required productoId,
            required cantidad,
          }) async {
            llamoAgregar = true;
            return ItemCarrito(
              id: 'x',
              clienteId: clienteId,
              productoId: productoId,
              cantidad: cantidad,
            );
          },
        );

        await tester.pumpWidget(
          montarHome(
            cliente: clienteReal,
            catalogoService: catalogo,
            pedidoService: pedido,
            productoRoute: (context) {
              Future.microtask(() {
                if (context.mounted) {
                  Navigator.pop(
                    context,
                    const ResultadoDetalle(accion: 'agregar', cantidad: 1),
                  );
                }
              });
              return const Scaffold(body: SizedBox.shrink());
            },
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('Fresa orgánica'));
        await tester.pumpAndSettle();

        expect(llamoAgregar, isFalse);
        expect(find.text('Este producto está agotado.'), findsOneWidget);
      },
    );

    testWidgets(
      'cambia cantidad y quita ítem a través de PedidoService desde CarritoScreen',
      (tester) async {
        final mango = _producto(
          id: 'p-2',
          nombre: 'Mango Tommy',
          precio: 5000,
          stock: 3,
        );
        final actualizaciones = <int>[];
        final eliminados = <String>[];

        final catalogo = _FakeCatalogoService(
          onObtenerProductos: () async => [mango],
        );
        final pedido = _FakePedidoService(
          onObtenerCarrito: (_) async => const [
            ItemCarrito(
              id: 'item-db',
              clienteId: 'cli-real',
              productoId: 'p-2',
              cantidad: 1,
            ),
          ],
          onActualizarCantidadCarrito: ({
            required itemId,
            required cantidad,
          }) async {
            actualizaciones.add(cantidad);
            return ItemCarrito(
              id: itemId,
              clienteId: 'cli-real',
              productoId: 'p-2',
              cantidad: cantidad,
            );
          },
          onEliminarItemCarrito: (itemId) async {
            eliminados.add(itemId);
          },
        );

        await tester.pumpWidget(
          montarHome(
            cliente: clienteReal,
            catalogoService: catalogo,
            pedidoService: pedido,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
        await tester.pumpAndSettle();

        // Incrementa de 1 a 2.
        await tester.tap(find.byIcon(Icons.add_circle_outline));
        await tester.pumpAndSettle();
        expect(actualizaciones, [2]);
        expect(find.text('2'), findsOneWidget);

        // Decrementa de 2 a 1.
        await tester.tap(find.byIcon(Icons.remove_circle_outline));
        await tester.pumpAndSettle();
        expect(actualizaciones, [2, 1]);
        expect(find.text('1'), findsOneWidget);

        // En cantidad 1 el botón - no llama al servicio.
        await tester.tap(find.byIcon(Icons.remove_circle_outline));
        await tester.pumpAndSettle();
        expect(actualizaciones, [2, 1]);

        // Quita el ítem.
        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pumpAndSettle();
        expect(eliminados, ['item-db']);
        expect(find.text('Tu carrito está vacío'), findsOneWidget);
      },
    );
  });
}
