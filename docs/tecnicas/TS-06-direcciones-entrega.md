---
id: TS-06
titulo: Gestión de direcciones de entrega
version: 0.1.0
fecha: 2026-11-30
estado: borrador
funcional: F-06 0.3.0
---

# TS-06 · Gestión de direcciones de entrega

## Resumen

Persiste las direcciones del cliente en `public.direcciones` mediante `PedidoService`, conectando `DireccionesScreen`, `AgregarDireccionScreen`, `PerfilPage` y `HomeScreen` para listar, crear, seleccionar y eliminar direcciones, ocultando la lista o mostrando estado vacío cuando no hay registros.

## Preparación en Supabase

- Confirmar que la tabla `public.direcciones` existe y tiene permisos `select, insert, update, delete` para `authenticated`.
- Tener en cuenta que `pedidos.direccion_id` referencia `direcciones.id` sin `on delete cascade`: si una dirección ya está usada en un pedido, Postgres responde con error de llave foránea (`23503`) y no se borra.

## Piezas

- `lib/models/direccion.dart` · **cambia** · agrega `fromMap`, `toMap` y `copyWith` **(T-13)**.
- `lib/services/pedido_service.dart` · **cambia** · implementa `obtenerDirecciones(String clienteId) → Future<List<Direccion>>`, `crearDireccion({required String clienteId, required String direccion, required String ciudad}) → Future<Direccion>` y `eliminarDireccion(String direccionId) → Future<void>` (si ocurre error de llave foránea `23503`, no se borra y devuelve `"No puedes eliminar una dirección usada en un pedido"`) **(T-13)**.
- `lib/screens/agregar_direccion_screen.dart` · **cambia** · llama a `PedidoService.crearDireccion` al guardar (con estado cargando, validación de campos obligatorios y error visible bajo el formulario conservando los datos digitados) antes de hacer `pop(context, direccionCreada)` **(T-14)**.
- `lib/screens/direcciones_screen.dart` · **cambia** · agrega estado cargando durante eliminación y `SnackBar` de error si falla `onEliminar`, manteniendo la dirección en lista si la operación falla **(T-14)**.
- `lib/screens/home_screen.dart` y `lib/pages/perfil_page.dart` · **cambia** · cargan `_direcciones` desde `PedidoService.obtenerDirecciones`, persisten la eliminación vía `PedidoService.eliminarDireccion`, actualizan `_direccionId` si se borra la seleccionada y ocultan la lista en `PerfilPage` (mostrando estado vacío o solo la acción agregar) cuando `direcciones` viene vacía **(T-14)**.

## Estado

- `_direcciones` (`List<Direccion>`) y `_direccionId` (`String?`) en `_HomeScreenState`.
- `_guardando` (`bool`) y `_error` (`String?`) en `_AgregarDireccionScreenState`.
- `_eliminandoId` (`String?`) en `_DireccionesScreenState` para deshabilitar acciones repetidas mientras se elimina.

## Datos

- Tabla `public.direcciones`: `id` (`uuid`), `cliente_id` (`uuid`), `direccion` (`text`), `ciudad` (`text`).

## Paquetes y plataformas

- `supabase_flutter` · consultas y mutaciones PostgREST sobre `direcciones`.

## Tareas

- **T-13** Agregar `fromMap`, `toMap` y `copyWith` a `Direccion` e implementar `obtenerDirecciones`, `crearDireccion` y `eliminarDireccion` en `PedidoService`. · CA-1, CA-2, CA-4, CA-5, CA-6 · depende de: T-01
  - Prueba: `flutter analyze` sin errores; comprobar mapeo exacto de columnas `id`, `cliente_id`, `direccion`, `ciudad`.
- **T-14** Conectar `HomeScreen`, `DireccionesScreen`, `AgregarDireccionScreen` y `PerfilPage` a `PedidoService` para crear, seleccionar y eliminar direcciones en Supabase, conservando datos del formulario si falla el guardado y ocultando la lista si la tabla viene vacía. · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-13
  - Prueba: crear una dirección (verla guardada tras recargar), seleccionarla para el carrito, eliminar una dirección sin pedidos asociados (verificar que desaparece de Postgres), probar guardado/borrado sin conexión para confirmar error y conservación de datos.

## Decisiones

- **Dirección usada en un pedido (`FK 23503`):** Si una dirección está referenciada en `public.pedidos` (error de llave foránea `23503`), no se elimina y `PedidoService` devuelve el mensaje `"No puedes eliminar una dirección usada en un pedido"` (tanto en la excepción de `eliminarDireccion` como en `PedidoService.mensajeError`).

## Historial

- 0.1.1 · 2026-11-30 · Se registra la decisión sobre error de llave foránea `23503` al eliminar direcciones usadas en pedidos.
- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-06` `0.3.0`.
