# Avance de la implementación · NevaraFresh · App de Domicilios

Actualizado: 2026-12-01 · Hechas: 19 de 19

Lo escribe la skill `sdd-tecnicas` (tareas nuevas, `[ ]`) y lo marca la skill `sdd-implementar` (`[x]`). Una tarea se marca cuando pasa `flutter analyze` sin errores. La prueba a mano la haces tú: si falla, desmárcala y vuelve a pedirla.

## Configuración inicial

- [x] **T-01** Agregar `supabase_flutter` a `pubspec.yaml`, inicializar Supabase en `lib/main.dart` con `String.fromEnvironment` (`SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY`) y crear los servicios base (`lib/services/auth_service.dart`, `lib/services/catalogo_service.dart`, `lib/services/pedido_service.dart`) · base · depende de: ninguna

## TS-01 · Autenticación e ingreso de clientes

- [x] **T-02** Implementar `fromMap`, `toMap` y `copyWith` en `Cliente` y los métodos `signIn`, `signUp` (Auth + inserción en `clientes` con el `uuid`), `signOut` y `obtenerPerfil` en `AuthService` · CA-1, CA-2, CA-4, CA-5, CA-6, CA-7 · depende de: T-01
- [x] **T-03** Conectar `LoginScreen` y `RegistroScreen` a `AuthService` con validación de campos, estado cargando, errores visibles y sin referencias a `datos_simulados.dart` · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-02
- [x] **T-04** Conectar el cierre de sesión en `HomeScreen` con `AuthService.signOut()` y resolver la ruta inicial en `lib/main.dart` según sesión activa · CA-7 · depende de: T-02
  - 2026-11-30: implementada con asistencia de IA (Claude) a partir de TS-01. Verificada: `flutter analyze` sin errores, `flutter test` 10/10 y prueba manual en Chrome (ingreso, recarga con sesión, cierre y recarga sin sesión). En la prueba, recargar mostró un error por falta de argumentos en `/home`; se corrigió en `HomeScreen`.

## TS-02 · Perfil del cliente

- [x] **T-05** Agregar `image_picker` en `pubspec.yaml`, configurar permisos de galería en Android e iOS e implementar `actualizarFotoPerfil` y `urlFotoPerfil` en `AuthService` · CA-2, CA-4 · depende de: T-01, T-02
- [x] **T-06** Actualizar `EncabezadoPerfil`, `PerfilPage` y `HomeScreen` para mostrar foto desde Storage (o avatar con inicial), cambiar foto desde galería, manejar cancelación, estado cargando y `SnackBar` de error · CA-1, CA-2, CA-3, CA-4 · depende de: T-05
  - 2026-11-30: T-05 y T-06 implementadas con asistencia de IA (Claude) a partir de TS-02. `flutter analyze` sin errores y `flutter test` 12/12. Comprobado en Supabase: archivos en `fotos_perfil` y ruta en `clientes.foto_url`.

## TS-03 · Catálogo de productos frescos

- [x] **T-07** Agregar `fromMap`, `toMap` y `copyWith` a `Categoria`, `Producto` y `Promocion`, e implementar `obtenerCategorias`, `obtenerProductos`, `obtenerPromociones` y `urlImagenProducto` en `CatalogoService` · CA-1, CA-2, CA-3, CA-4 · depende de: T-01
- [x] **T-08** Conectar `HomeScreen`, `InicioPage` y `ProductoCard` a `CatalogoService` con estado cargando/error y reintentar, distintivo "Agotado" y ocultamiento de secciones si su tabla viene vacía · CA-1, CA-2, CA-3, CA-4 · depende de: T-07
  - 2026-11-30: implementada con asistencia de IA (Claude) a partir de TS-03. Verificada con `flutter analyze` y `flutter test` sin errores, y prueba a mano en Chrome: catálogo desde Supabase, filtro por categoría, "Agotado" en Fresa y error con reintentar sin conexión.

## TS-04 · Detalle de producto fresco

- [x] **T-09** Agregar `fromMap`, `toMap` y `copyWith` a `AvisoDisponibilidad`, e implementar `obtenerProducto`, `obtenerAvisos`, `crearAviso` y `eliminarAviso` en `CatalogoService` · CA-1, CA-2, CA-3 · depende de: T-07
  - 2026-12-01: implementada con asistencia de IA (Claude) a partir de TS-04: `fromMap`, `toMap` y `copyWith` en `AvisoDisponibilidad` y los métodos `obtenerProducto`, `obtenerAvisos`, `crearAviso` y `eliminarAviso` en `CatalogoService`. Verificada con `flutter analyze` y `flutter test` sin errores.
- [x] **T-10** Actualizar `ProductoDetalleScreen` y `HomeScreen` para consultar el producto en vivo, mantener deshabilitada la compra si está agotado, mostrar cargando/error con volver y persistir avisos · CA-1, CA-2, CA-3 · depende de: T-08, T-09
  - 2026-12-01: implementada con asistencia de IA (Claude) a partir de TS-04. Se decidió ocultar la línea "Llegó el..." cuando `fecha_llegada` viene vacía y mostrar en el perfil solo los avisos cuyo producto ya cargó. Verificada con `flutter analyze` y `flutter test` sin errores, y prueba a mano: detalle en vivo, "Avísame" y "Quitar aviso" con la fila en `avisos_disponibilidad`, el aviso se conserva al recargar y error de red con volver al catálogo.

## TS-05 · Carrito de compras

- [x] **T-11** Agregar `fromMap`, `toMap` y `copyWith` a `ItemCarrito` e implementar `obtenerCarrito`, `agregarAlCarrito`, `actualizarCantidadCarrito` y `eliminarItemCarrito` en `PedidoService` · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-01, T-07
  - 2026-11-30: implementada con Antigravity a partir de TS-05. Verificada con `flutter analyze` sin errores y `flutter test` (26/26), incluyendo pruebas de `ItemCarrito` (`fromMap`, `toMap`, `copyWith`) y `PedidoService` contra servidor HTTP local verificando `obtenerCarrito`, `agregarAlCarrito` (`upsert` con `on_conflict=cliente_id,producto_id`), `actualizarCantidadCarrito` y `eliminarItemCarrito`.
- [x] **T-12** Conectar `HomeScreen` y `CarritoScreen` a `PedidoService` para persistir ítems, bloquear agotados, mantener mínimo 1 unidad, retirar agotados y mostrar estado vacío/cargando/error · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-10, T-11
  - 2026-12-01: implementada con Antigravity a partir de TS-05 y F-05. Verificada con `flutter analyze --no-pub` sin errores (`No issues found!`) y `flutter test --no-pub` (49/49 pruebas aprobadas, incluyendo pruebas de widget para `CarritoScreen` e integración de carrito en `HomeScreen` con `PedidoService` simulado). Falta la prueba manual contra Supabase.

## TS-06 · Gestión de direcciones de entrega

- [x] **T-13** Agregar `fromMap`, `toMap` y `copyWith` a `Direccion` e implementar `obtenerDirecciones`, `crearDireccion` y `eliminarDireccion` en `PedidoService` · CA-1, CA-2, CA-4, CA-5, CA-6 · depende de: T-01
  - 2026-11-30: implementada con Antigravity a partir de TS-06 (incluyendo manejo de error de llave foránea `23503` al intentar borrar una dirección usada en un pedido). Verificada con `flutter analyze` sin errores y `flutter test` (32/32), incluyendo pruebas de `Direccion` (`fromMap`, `toMap`, `copyWith`) y `PedidoService` contra servidor HTTP local (`obtenerDirecciones`, `crearDireccion`, `eliminarDireccion` y respuesta ante código `23503`).
- [x] **T-14** Conectar `HomeScreen`, `DireccionesScreen`, `AgregarDireccionScreen` y `PerfilPage` a `PedidoService` para crear, seleccionar y eliminar direcciones en Supabase, ocultando la lista si viene vacía · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-13

## TS-07 · Resumen y confirmación de pedido

- [x] **T-15** Agregar `fromMap`, `toMap` y `copyWith` a `Pedido` y `DetallePedido`, e implementar `crearPedido` en `PedidoService` validando stock vigente y vaciando `items_carrito` · CA-1, CA-2, CA-3, CA-4 · depende de: T-11, T-13
  - 2026-11-30: implementada con Antigravity a partir de TS-07 (sin descontar `productos.stock`, borrando el pedido creado si falla `detalle_pedido` y vaciando `items_carrito` solo cuando todo sale bien). En revisión se detectó el riesgo de crear pedidos duplicados si fallaba el borrado de `items_carrito` tras guardar `pedidos` y `detalle_pedido`; se corrigió para devolver el pedido exitoso con `carritoVaciado: false` sin lanzar error para que T-16 limpie el carrito. Verificada con `flutter analyze` sin errores y `flutter test` (38/38), incluyendo pruebas de `Pedido`, `DetallePedido` (`toMap` con `subtotal`) y `PedidoService.crearPedido` contra servidor HTTP local (flujo exitoso, bloqueo por `stock == 0`, compensación al fallar `detalle_pedido` y retorno exitoso con `carritoVaciado: false` al fallar el borrado de `items_carrito`).
- [x] **T-16** Conectar `CarritoScreen`, `HomeScreen` y `PedidoConfirmadoScreen` a `PedidoService.crearPedido` bloqueando confirmación con agotados, previniendo duplicados y manejando errores · CA-1, CA-2, CA-3, CA-4 · depende de: T-12, T-14, T-15
  - 2026-12-01: implementada con Antigravity a partir de TS-07 y F-07 (incluyendo `vaciarCarrito` en `PedidoService` para manejar `carritoVaciado: false` sin duplicar pedidos). Verificada con `flutter analyze --no-pub` sin errores (`No issues found!`) y `flutter test --no-pub` (57/57 pruebas aprobadas, cubriendo `vaciarCarrito` contra servidor HTTP local y los flujos de `CarritoScreen` y `HomeScreen` con `PedidoService` simulado). Falta la prueba manual contra Supabase (flujo real de confirmación con dirección real en Supabase, `stock = 0` en vivo y falla de red).

## TS-08 · Historial y estado de pedidos

- [x] **T-17** Implementar `obtenerPedidos`, `obtenerDetallesPedidos` y `responderSustitucion` en `PedidoService` ordenando desde el más reciente · CA-1, CA-2, CA-3, CA-4 · depende de: T-15
  - 2026-12-01: implementada con Antigravity a partir de TS-08 (tres métodos y sus pruebas). Revisada y cerrada con asistencia de IA (Claude): se aclaró en el código y en TS-08 cómo usar `responderSustitucion`, y se corrigió la prueba de orden descendente, que fallaba. Verificada con `flutter analyze` y `flutter test` sin errores, ejecutados por la estudiante. Falta la prueba a mano, que depende de T-18.
- [x] **T-18** Conectar `HomeScreen`, `PedidosPage` y `PedidoDetalleScreen` a `PedidoService` con estado cargando/error, vacío con enlace al catálogo y ocultamiento de secciones vacías · CA-1, CA-2, CA-3, CA-4 · depende de: T-08, T-16, T-17
- [x] **T-19** Retirar el import de `datos_simulados.dart` en `GaleriaScreen`, eliminar `lib/data/datos_simulados.dart` y verificar cero referencias a datos simulados en el proyecto · base · depende de: T-03, T-08, T-18
