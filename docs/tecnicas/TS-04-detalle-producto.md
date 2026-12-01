---
id: TS-04
titulo: Detalle de producto fresco
version: 0.1.0
fecha: 2026-11-30
estado: borrador
funcional: F-04 0.1.0
---

# TS-04 · Detalle de producto fresco

## Resumen

Muestra el detalle actualizado de un producto consultado desde `CatalogoService`, renderizando su imagen desde Storage, bloqueando la adición al carrito si `stock == 0` ("Agotado") y persistiendo las solicitudes de aviso de disponibilidad en `public.avisos_disponibilidad`.

## Preparación en Supabase

- Confirmar que la tabla `public.avisos_disponibilidad` existe en Supabase y tiene permisos `grant` para `authenticated`.

## Piezas

- `lib/models/aviso_disponibilidad.dart` · **cambia** · agrega `fromMap`, `toMap` y `copyWith` **(T-09)**.
- `lib/services/catalogo_service.dart` · **cambia** · agrega `obtenerProducto(String productoId) → Future<Producto>`, `obtenerAvisos(String clienteId) → Future<List<AvisoDisponibilidad>>`, `crearAviso({required String clienteId, required String productoId}) → Future<AvisoDisponibilidad>` y `eliminarAviso(String avisoId) → Future<void>` **(T-09)**.
- `lib/screens/producto_detalle_screen.dart` · **cambia** · consulta `CatalogoService.obtenerProducto` al abrir para reflejar stock vigente, muestra estados cargando/error con opción para volver al catálogo, renderiza imagen desde Storage (o respaldo) y mantiene deshabilitada la acción de compra cuando `producto.agotado` es verdadero **(T-10)**.
- `lib/screens/home_screen.dart` · **cambia** · carga `_avisos` desde `CatalogoService.obtenerAvisos` y persiste `_alternarAviso` / `_quitarAviso` llamando a `crearAviso` y `eliminarAviso`, mostrando `SnackBar` si ocurre un error **(T-10)**.

## Estado

- `_cargando` (`bool`), `_error` (`String?`), `_producto` (`Producto?`) y `_cantidad` (`int`) en `_ProductoDetalleScreenState`.
- `_avisos` (`List<AvisoDisponibilidad>`) en `_HomeScreenState`.

## Datos

- Tabla `public.productos`: lectura por `id` para confirmar stock y precio vigentes.
- Tabla `public.avisos_disponibilidad`: `id` (`uuid`), `cliente_id` (`uuid`), `producto_id` (`uuid`), `fecha_solicitud` (`timestamptz`).

## Paquetes y plataformas

- `supabase_flutter` · consultas PostgREST a `productos` y `avisos_disponibilidad`.

## Tareas

- **T-09** Agregar `fromMap`, `toMap` y `copyWith` a `AvisoDisponibilidad`, e implementar `obtenerProducto`, `obtenerAvisos`, `crearAviso` y `eliminarAviso` en `CatalogoService`. · CA-1, CA-2, CA-3 · depende de: T-07
  - Prueba: `flutter analyze` sin errores; verificar firma y mapeo de columnas según `20261130_initial_schema.sql`.
- **T-10** Actualizar `ProductoDetalleScreen` y `HomeScreen` para cargar el detalle en vivo desde Supabase (con estado cargando y error con botón para regresar), deshabilitar agregar si está agotado y persistir avisos de disponibilidad. · CA-1, CA-2, CA-3 · depende de: T-08, T-09
  - Prueba: abrir un producto con stock (ver presentación, precio y botón Agregar habilitado), abrir `Fresa` (`stock = 0`, ver etiqueta "Agotado" sin acción de compra y probar "Avísame"), y simular falla de red al abrir detalle para ver mensaje de error y botón volver.

## Preguntas abiertas

- ¿Si `fecha_llegada` es `null` en Supabase, se oculta la línea `"Llegó el ..."` en `ProductoDetalleScreen`?

## Historial

- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-04` `0.1.0`.
