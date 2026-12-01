---
id: TS-08
titulo: Historial y estado de pedidos
version: 0.1.1
fecha: 2026-11-30
estado: borrador
funcional: F-08 0.1.0
---

# TS-08 · Historial y estado de pedidos

## Resumen

Consulta los pedidos del cliente y su detalle desde `public.pedidos` y `public.detalle_pedido` ordenados desde el más reciente, muestra estados y sustituciones en `PedidosPage` y `PedidoDetalleScreen` (ocultando secciones vacías), y completa la eliminación definitiva de `lib/data/datos_simulados.dart`.

## Preparación en Supabase

- Para probar cambios de estado (`Preparando`, `En camino`, `Entregado`) o sustituciones (`sustituto_id` y `estado_sustitucion = 'Pendiente'`), actualizar manualmente las filas de `pedidos` o `detalle_pedido` desde el dashboard de Supabase.

## Piezas

- `lib/services/pedido_service.dart` · **cambia** · implementa `obtenerPedidos(String clienteId) → Future<List<Pedido>>` (ordenado por `fecha` descendente), `obtenerDetallesPedidos(List<int> pedidoIds) → Future<List<DetallePedido>>` y `responderSustitucion({required DetallePedido detalle, required bool aceptada, required double nuevoTotalPedido}) → Future<void>` **(T-17)**.
- `lib/screens/home_screen.dart` · **cambia** · carga `_pedidos` y `_detalles` desde `PedidoService`, expone recarga/refresh para reflejar cambios de estado, conecta `_responderSustitucion` con Supabase y elimina el import de `datos_simulados.dart` **(T-18)**.
- `lib/pages/pedidos_page.dart` · **cambia** · muestra estados cargando/error con reintentar, estado vacío `"Aún no has realizado ningún pedido"` con acción hacia el catálogo cuando no hay pedidos, y oculta las secciones `"En curso"` o `"Historial"` cuando su lista viene vacía **(T-18)**.
- `lib/screens/pedido_detalle_screen.dart` · **cambia** · muestra el detalle del pedido con dirección y productos desde Supabase (ocultando dirección si no está disponible y mostrando estado vacío si no tiene líneas) **(T-18)**.
- `lib/screens/galeria_screen.dart` · **cambia** · elimina la dependencia de `datos_simulados.dart` usando instancias locales de vista previa o retirando el import **(T-19)**.
- `lib/data/datos_simulados.dart` · **se elimina** · se borra por completo del repositorio para garantizar que todos los datos provienen de Supabase **(T-19)**.

## Estado

- `_cargandoPedidos` (`bool`), `_errorPedidos` (`String?`), `_pedidos` (`List<Pedido>`) y `_detalles` (`List<DetallePedido>`) en `_HomeScreenState`.

## Datos

- Tabla `public.pedidos`: filtrado por `cliente_id`, ordenado por `fecha` descendente (`order('fecha', ascending: false)`).
- Tabla `public.detalle_pedido`: filtrado por `pedido_id in (...)`; si la lista `pedidoIds` viene vacía, `obtenerDetallesPedidos` devuelve `[]` sin consultar Supabase.

- `responderSustitucion`: al aceptar, quien llama (T-18) entrega el `detalle` con el precio del sustituto y el total recalculado. Son dos escrituras sin transacción; reintentar con los mismos datos las deja consistentes.

## Paquetes y plataformas

- `supabase_flutter` · consultas y actualizaciones PostgREST sobre `pedidos` y `detalle_pedido`.

## Tareas

- **T-17** Implementar `obtenerPedidos`, `obtenerDetallesPedidos` y `responderSustitucion` en `PedidoService`. · CA-1, CA-2, CA-3, CA-4 · depende de: T-15
  - Prueba: `flutter analyze` sin errores; verificar orden descendente por `fecha` en `obtenerPedidos`.
- **T-18** Conectar `HomeScreen`, `PedidosPage` y `PedidoDetalleScreen` a `PedidoService` con cargando, error con reintentar, estado vacío con acceso al catálogo y ocultamiento de secciones vacías. · CA-1, CA-2, CA-3, CA-4 · depende de: T-08, T-16, T-17
  - Prueba: abrir Pedidos sin compras (ver estado vacío y botón al catálogo); confirmar un pedido y recargar (verlo en `"En curso"` con estado `"Recibido"`, abrir su detalle); cambiar su estado a `"Entregado"` en Supabase y refrescar (verlo pasar a `"Historial"` sin mostrar `"En curso"` si no quedan otros); probar sin red (ver error y reintentar).
- **T-19** Limpieza final: retirar el import de `datos_simulados.dart` en `GaleriaScreen`, eliminar `lib/data/datos_simulados.dart` y verificar que no quede ninguna referencia a datos simulados en el código. · base · depende de: T-03, T-08, T-18
  - Prueba: confirmar que `lib/data/datos_simulados.dart` no existe, que la búsqueda de `datos_simulados` en `lib/` y `test/` no arroja coincidencias y que `flutter analyze` y `flutter test` pasan sin errores.

## Preguntas abiertas

- ¿Se agregará un botón o gesto `RefreshIndicator` en `PedidosPage` para refrescar estados manualmente además de recargar al cambiar de pestaña?

## Historial

- 0.1.1 · 2026-11-30 · Se precisa que `obtenerDetallesPedidos` devuelve `[]` sin consultar Supabase cuando `pedidoIds` está vacía.
- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-08` `0.1.0`.
