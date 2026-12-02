---
id: TS-07
titulo: Resumen y confirmación de pedido
version: 0.1.3
fecha: 2026-12-01
estado: borrador
funcional: F-07 0.2.0
---

# TS-07 · Resumen y confirmación de pedido

## Resumen

Valida en vivo desde Supabase que ninguno de los productos del carrito esté agotado al momento de confirmar, registra la orden en `public.pedidos` y sus líneas en `public.detalle_pedido`, vacía `public.items_carrito` en `PedidoService` y muestra `PedidoConfirmadoScreen` sin generar órdenes duplicadas.

## Preparación en Supabase

- Confirmar que las tablas `public.pedidos`, `public.detalle_pedido` y `public.items_carrito` existen con el `check` de `estado in ('Recibido','Preparando','En camino','Entregado')` y permisos para `authenticated`.

## Piezas

- `lib/models/pedido.dart` · **cambia** · agrega `fromMap`, `toMap` y `copyWith` **(T-15)**.
- `lib/models/detalle_pedido.dart` · **cambia** · agrega `fromMap`, `toMap` (incluyendo `subtotal` que exige `detalle_pedido.subtotal not null`) y `copyWith` **(T-15)**.
- `lib/services/pedido_service.dart` · **cambia** · implementa `crearPedido({required String clienteId, required String direccionId, required List<ItemCarrito> items}) → Future<({Pedido pedido, List<DetallePedido> detalles, List<Producto> productosActualizados, bool carritoVaciado})>` que reconsulta `productos` sin descontar `productos.stock`, bloquea si algún ítem quedó con `stock == 0`, inserta en `pedidos` y `detalle_pedido` (si falla `detalle_pedido`, borra el pedido recién creado), e intenta limpiar `items_carrito`; si falla el borrado de `items_carrito`, no lanza error y devuelve `carritoVaciado: false` para que T-16 lo limpie sin crear otro pedido **(T-15)**; agrega `vaciarCarrito(String clienteId) → Future<void>` para reintentar la limpieza de `items_carrito` sin duplicar el pedido **(T-16)**.
- `lib/screens/carrito_screen.dart` · **cambia** · incorpora estado `_confirmando` (`bool`) para deshabilitar `BarraTotal` / botón confirmar durante el envío, mantiene copia mutable de `_productos` para marcar `"Agotado"` si `crearPedido` devuelve `productosSinStock`, bloquea confirmación con aviso de productos agotados o falta de dirección y muestra `SnackBar` de error si falla la red **(T-16)**.
- `lib/screens/home_screen.dart` · **cambia** · conecta `_confirmarPedido` con `PedidoService.crearPedido`, actualiza `_productos`, `_pedidos`, `_detalles` y vacía `_carrito` solo tras confirmación exitosa **(T-16)**.
- `lib/screens/pedido_confirmado_screen.dart` · **cambia** · recibe el `Pedido` confirmado con el `id` asignado por Postgres y navega de regreso a la pestaña de pedidos **(T-16)**.

## Estado

- `_confirmando` (`bool`) en `_CarritoScreenState`: impide doble envío mientras espera respuesta de `crearPedido`.
- `_carrito`, `_pedidos`, `_detalles`, `_productos` en `_HomeScreenState`: se actualizan al completarse `crearPedido`.

## Datos

- Tabla `public.pedidos`: `id` (`int` autogenerado), `cliente_id`, `direccion_id`, `fecha`, `estado` (`'Recibido'`), `total`.
- Tabla `public.detalle_pedido`: `id`, `pedido_id`, `producto_id`, `cantidad`, `precio_unitario`, `subtotal`, `sustituto_id`, `estado_sustitucion`.
- Tabla `public.items_carrito`: eliminación de filas por `cliente_id` tras confirmar.

## Paquetes y plataformas

- `supabase_flutter` · consultas de validación de stock e inserciones en `pedidos` y `detalle_pedido`.

## Tareas

- **T-15** Agregar `fromMap`, `toMap` y `copyWith` a `Pedido` y `DetallePedido`, e implementar `crearPedido` en `PedidoService` con validación de stock vigente, inserción en `pedidos` / `detalle_pedido` y vaciado de `items_carrito`. · CA-1, CA-2, CA-3, CA-4 · depende de: T-11, T-13
  - Prueba: `flutter analyze` sin errores; comprobar que `toMap` de `DetallePedido` incluye `subtotal` y que `crearPedido` lanza excepción controlada si algún producto tiene `stock == 0`.
- **T-16** Conectar `CarritoScreen`, `HomeScreen` y `PedidoConfirmadoScreen` a `PedidoService.crearPedido`, bloqueando confirmación si hay agotados o falta dirección, deshabilitando doble toque mientras carga y manejando error sin duplicar órdenes. · CA-1, CA-2, CA-3, CA-4 · depende de: T-12, T-14, T-15
  - Prueba: revisar resumen con producto y dirección, confirmar pedido (ver código `#id` generado por Postgres en `PedidoConfirmadoScreen` y carrito vacío); repetir bajando `stock` a `0` en Supabase antes de confirmar (ver bloqueo y aviso para retirar del carrito); probar sin red (ver error sin orden duplicada).

## Decisiones

- **Validación sin descuento de `productos.stock`:** La app no descuenta `productos.stock`; únicamente consulta y valida disponibilidad antes de crear el pedido.
- **Compensación si falla `detalle_pedido` y vaciado del carrito:** Si falla la inserción en `detalle_pedido`, se borra el pedido recién creado en `pedidos` para no dejarlo incompleto; `items_carrito` solo se intenta vaciar cuando `pedidos` y `detalle_pedido` se guardaron bien. Si falla el borrado de `items_carrito`, `crearPedido` no lanza error y devuelve el pedido exitoso con `carritoVaciado: false` para que la capa de presentación (T-16) limpie el carrito sin crear una orden duplicada.

## Historial

- 0.1.3 · 2026-12-01 · Se agrega `vaciarCarrito(String clienteId)` en `PedidoService` para limpiar `items_carrito` cuando `crearPedido` devuelve `carritoVaciado: false` sin duplicar la orden (T-16).
- 0.1.2 · 2026-11-30 · Se ajusta `crearPedido` para devolver `carritoVaciado: false` sin lanzar error si falla el borrado de `items_carrito` tras guardar pedido y detalle.
- 0.1.1 · 2026-11-30 · Se registra la decisión de no descontar `productos.stock` desde la app, compensar el pedido si falla `detalle_pedido` y vaciar el carrito solo al finalizar con éxito.
- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-07` `0.2.0`.
