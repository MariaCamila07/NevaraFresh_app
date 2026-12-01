---
id: TS-05
titulo: Carrito de compras
version: 0.1.0
fecha: 2026-11-30
estado: borrador
funcional: F-05 0.2.0
---

# TS-05 · Carrito de compras

## Resumen

Persiste los artículos del carrito del cliente en `public.items_carrito` mediante `PedidoService`, impidiendo agregar productos agotados, manteniendo el mínimo de 1 unidad en productos disponibles, permitiendo eliminar artículos agotados y recalculando subtotales y total en `CarritoScreen`.

## Preparación en Supabase

- Confirmar que la tabla `public.items_carrito` existe con la restricción `unique (cliente_id, producto_id)` y permisos para `authenticated`.

## Piezas

- `lib/models/item_carrito.dart` · **cambia** · agrega `fromMap`, `toMap` y `copyWith` **(T-11)**.
- `lib/services/pedido_service.dart` · **cambia** · implementa `obtenerCarrito(String clienteId) → Future<List<ItemCarrito>>`, `agregarAlCarrito({required String clienteId, required String productoId, required int cantidad}) → Future<ItemCarrito>`, `actualizarCantidadCarrito({required String itemId, required int cantidad}) → Future<ItemCarrito>` y `eliminarItemCarrito(String itemId) → Future<void>` **(T-11)**.
- `lib/screens/home_screen.dart` · **cambia** · carga `_carrito` desde `PedidoService.obtenerCarrito` al iniciar sesión y sincroniza `_agregarAlCarrito`, `_cambiarCantidad` y `_quitarItem` con Supabase, mostrando `SnackBar` ante errores **(T-12)**.
- `lib/screens/carrito_screen.dart` · **cambia** · maneja estado cargando mientras sincroniza cantidades o retira ítems agotados, muestra `SnackBar` con opción de reintento si falla la sincronización y muestra estado vacío `"Tu carrito está vacío"` cuando `_items.isEmpty` **(T-12)**.

## Estado

- `_carrito` (`List<ItemCarrito>`) en `_HomeScreenState` y `_items` (`List<ItemCarrito>`), `_sincronizando` (`bool`) en `_CarritoScreenState`.
- Los cálculos de subtotales y total continúan usando `lib/core/calculos.dart` (`totalCarrito`, `unidadesCarrito`) y `ItemCarritoTile` ya limita quitar solo cuando `producto.agotado` y bajar cantidad cuando `item.cantidad > 1`.

## Datos

- Tabla `public.items_carrito`: `id` (`uuid`), `cliente_id` (`uuid`), `producto_id` (`uuid`), `cantidad` (`int > 0`), con restricción única `(cliente_id, producto_id)` para hacer `upsert` o actualización de cantidad al volver a agregar el mismo producto.

## Paquetes y plataformas

- `supabase_flutter` · operaciones PostgREST sobre `items_carrito`.

## Tareas

- **T-11** Agregar `fromMap`, `toMap` y `copyWith` a `ItemCarrito` e implementar `obtenerCarrito`, `agregarAlCarrito`, `actualizarCantidadCarrito` y `eliminarItemCarrito` en `PedidoService`. · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-01, T-07
  - Prueba: `flutter analyze` sin errores; comprobar manejo de conflicto `(cliente_id, producto_id)` en `agregarAlCarrito`.
- **T-12** Conectar `HomeScreen` y `CarritoScreen` a `PedidoService` para persistir cantidades, bloquear adición de agotados, mantener mínimo de 1 unidad, retirar ítems agotados, mostrar estado vacío/cargando y `SnackBar` de error al sincronizar. · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-10, T-11
  - Prueba: abrir carrito vacío (ver `"Tu carrito está vacío"`), agregar producto disponible (cantidad 1, persiste tras reiniciar sesión), subir y bajar cantidad (mínimo 1, recalcula total), marcar un producto del carrito con `stock = 0` en Supabase y quitarlo desde la app, e intentar agregar un producto agotado.

## Preguntas abiertas

- ¿Qué ocurre si al agregar un producto existente en `items_carrito` la suma supera `producto.stock`? (Se propone limitar la cantidad final a `producto.stock` como ya hace el prototipo).

## Historial

- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-05` `0.2.0`.
