---
id: TS-03
titulo: Catálogo de productos frescos
version: 0.1.0
fecha: 2026-11-30
estado: borrador
funcional: F-03 0.1.0
---

# TS-03 · Catálogo de productos frescos

## Resumen

Consulta `categorias`, `productos` y `promociones` desde Supabase mediante `CatalogoService`, resuelve imágenes desde el bucket `productos` y conecta `InicioPage` y `ProductoCard` en `HomeScreen`. Si una tabla (`promociones`, `categorias` o rescate) viene vacía, la pantalla oculta esa sección.

## Preparación en Supabase

- Confirmar que la migración `20261130_initial_schema.sql` creó las tablas `categorias`, `productos` y `promociones`, y el bucket público `productos`.
- Subir imágenes al bucket `productos` si se desea mostrar fotografías en lugar de respaldo visual, e insertar filas en `promociones` si se quiere visualizar el carrusel/banners promocionales.

## Piezas

- `lib/models/categoria.dart` · **cambia** · agrega `fromMap`, `toMap`, `copyWith` y maneja `emoji` nullable (`String?` o valor por defecto vacío) **(T-07)**.
- `lib/models/producto.dart` · **cambia** · agrega `fromMap`, `toMap`, `copyWith` y maneja campos nullable de Postgres (`descripcion`, `imagen`, `fechaLlegada`, `descuentoRescate`) **(T-07)**.
- `lib/models/promocion.dart` · **cambia** · agrega `fromMap`, `toMap`, `copyWith` y maneja campos nullable (`subtitulo`, `ciudad`, `imagen`, `fechaInicio`, `fechaFin`) **(T-07)**.
- `lib/services/catalogo_service.dart` · **cambia** · implementa `obtenerCategorias() → Future<List<Categoria>>`, `obtenerProductos() → Future<List<Producto>>`, `obtenerPromociones() → Future<List<Promocion>>` y `urlImagenProducto(String? ruta) → String?` usando el bucket `productos` **(T-07)**.
- `lib/screens/home_screen.dart` · **cambia** · reemplaza `datosCategorias()`, `datosProductos()` y `datosPromociones()` por carga asíncrona desde `CatalogoService` con estado cargando/error y reintento **(T-08)**.
- `lib/pages/inicio_page.dart` · **cambia** · muestra estados cargando/error (con botón reintentar), estado vacío cuando no hay productos en la categoría, y oculta las secciones de promociones, categorías o rescate cuando sus listas vienen vacías **(T-08)**.
- `lib/components/producto_card.dart` · **cambia** · renderiza imagen desde URL pública de Storage cuando `producto.imagen` contiene una ruta válida (con respaldo visual si es nula o falla la carga) y mantiene el distintivo "Agotado" mediante `EtiquetasProducto` **(T-08)**.

## Estado

- `_cargandoCatalogo` (`bool`), `_errorCatalogo` (`String?`), `_categorias`, `_productos`, `_promociones` y `_categoriaId` en `_HomeScreenState`.
- Al seleccionar una categoría se actualiza `_categoriaId` (o se filtra localmente/por consulta según catálogo cargado) y al fallar la carga inicial se expone `_recargarCatalogo()`.

## Datos

- Tabla `public.categorias`: `id`, `nombre`, `emoji`.
- Tabla `public.productos`: `id`, `categoria_id`, `nombre`, `presentacion`, `descripcion`, `precio`, `imagen` (ruta en bucket `productos`), `stock`, `fecha_llegada`, `descuento_rescate`.
- Tabla `public.promociones`: `id`, `categoria_id`, `titulo`, `subtitulo`, `ciudad`, `imagen`, `fecha_inicio`, `fecha_fin`.
- Bucket Storage: `productos` (público).

## Paquetes y plataformas

- `supabase_flutter` · consultas PostgREST y resolución de URLs públicas de Storage.

## Tareas

- **T-07** Agregar `fromMap`, `toMap` y `copyWith` a `Categoria`, `Producto` y `Promocion`, e implementar `obtenerCategorias`, `obtenerProductos`, `obtenerPromociones` y `urlImagenProducto` en `CatalogoService`. · CA-1, CA-2, CA-3, CA-4 · depende de: T-01
  - Prueba: `flutter analyze` sin errores; comprobar que los `fromMap` toleran columnas nulas definidas en `20261130_initial_schema.sql`.
- **T-08** Conectar `HomeScreen`, `InicioPage` y `ProductoCard` a `CatalogoService`, mostrando cargando/error con reintento, etiqueta "Agotado" cuando `stock == 0`, e ocultando cualquier sección cuya tabla venga vacía. · CA-1, CA-2, CA-3, CA-4 · depende de: T-07
  - Prueba: abrir Inicio con datos de Supabase, filtrar por cada categoría (incluyendo una sin productos para ver mensaje vacío), verificar "Agotado" en `Fresa` (`stock = 0`), dejar `promociones` vacía y confirmar que no se muestra la sección de promociones, y probar sin red para ver error y reintentar.

## Preguntas abiertas

- ¿El orden de las categorías se definirá alfabéticamente por `nombre` al consultar `public.categorias`?

## Historial

- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-03` `0.1.0`.
