# NevaraFresh · App de domicilios (Flutter + Supabase)

Aplicación móvil de domicilios para los **clientes** de NevaraFresh (Caso 1 de los retos del
Seminario de Ingeniería de Software). El cliente explora el catálogo de frescos, arma su carrito,
elige una dirección de entrega, confirma el pedido y consulta su estado. Todos los datos viven en
**Supabase** (base de datos, autenticación y almacenamiento de archivos).

No incluye los sistemas internos de NevaraFresh (inventario, logística, proveedores), la app de
repartidores ni el pronóstico de demanda. Ver `docs/prd.md`.

## Funcionalidades

| Spec | Funcionalidad |
|------|---------------|
| F-01 | Registro, ingreso y cierre de sesión (Supabase Auth); la sesión se conserva al reabrir |
| F-02 | Perfil del cliente y cambio de foto (Supabase Storage, bucket `fotos_perfil`) |
| F-03 | Catálogo por categorías, con distintivo "Agotado" según el stock |
| F-04 | Detalle del producto y aviso de disponibilidad |
| F-05 | Carrito guardado en la base de datos (agregar, cambiar cantidad, quitar agotados) |
| F-06 | Direcciones de entrega: crear, elegir y eliminar |
| F-07 | Resumen y confirmación del pedido |
| F-08 | Historial y estado de los pedidos, y respuesta a sustituciones |

## Requisitos

- [Flutter](https://docs.flutter.dev/get-started/install) con Dart `^3.9.0` y Chrome (la app se probó en Chrome).
- Una cuenta de [Supabase](https://supabase.com) (el plan gratuito sirve).
- En Windows, activar el **Modo de desarrollador** (Configuración → Para programadores); Flutter lo
  necesita para compilar los plugins.

## Configuración de Supabase

1. Crear un proyecto nuevo en Supabase.
2. En **SQL Editor**, pegar y ejecutar **una sola vez** el archivo
   `supabase/migrations/20261130_initial_schema.sql`. Crea las 9 tablas del MER v2
   (`clientes`, `direcciones`, `categorias`, `productos`, `promociones`, `pedidos`,
   `detalle_pedido`, `items_carrito`, `avisos_disponibilidad`), los buckets `productos` y
   `fotos_perfil` con sus políticas, y datos de ejemplo (4 categorías y 8 productos).
3. En **Authentication → Providers → Email**, dejar activo el registro con correo y **desactivar
   "Confirm email"**, para poder ingresar justo después de registrarse.
4. En **Project Settings → API Keys**, copiar la **Project URL** (en **Data API**) y la
   **publishable key**.

> La contraseña la guarda Supabase Auth: la tabla `clientes` solo trae el `id` de Auth, el nombre,
> el correo y la foto. Por eso no existe la columna `contrasena_hash` que aparece en
> `docs/mer_nevarafresh_v2.png`.

## Variables de entorno

La app lee dos variables con `String.fromEnvironment`, así que **no hay claves en el código**:

| Variable | Qué es |
|----------|--------|
| `SUPABASE_URL` | Project URL, por ejemplo `https://abcdefgh.supabase.co` (sin nada después de `.supabase.co`) |
| `SUPABASE_PUBLISHABLE_KEY` | Publishable key, empieza por `sb_publishable_` |

Crear un archivo `env.json` en la raíz del proyecto (ya está en el `.gitignore`, no se sube):

```json
{
  "SUPABASE_URL": "https://fktziimotgaedqbcrvkt.supabase.co",
  "SUPABASE_PUBLISHABLE_KEY": "sb_publishable_tKkTCLpU8AzduldVRe4usw_xJAsS8M3"
}
```

**Nunca** usar ni publicar la *secret key* ni la `service_role`.

## Cómo ejecutar

```
flutter pub get
flutter run -d chrome --dart-define-from-file=env.json
```

Sin el archivo, también se puede pasar cada variable con
`--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...`.

Pruebas y análisis:

```
flutter analyze
flutter test
```

## Cómo probar

1. **Crear cuenta** con un correo de prueba y una contraseña de mínimo 6 caracteres.
2. En **Perfil**, agregar una dirección y cambiar la foto.
3. En **Inicio**, abrir un producto, agregarlo al carrito y confirmar el pedido. Los productos
   "Agotado" no se pueden agregar; "Avísame" crea un aviso de disponibilidad.
4. En **Pedidos**, ver el pedido "En curso". Para ver cambios de estado o sustituciones hay que
   editar las filas de `pedidos` y `detalle_pedido` desde el **Table Editor** de Supabase (no hay
   aplicación de administración): por ejemplo, poner `estado = Entregado` y deslizar hacia abajo en
   Pedidos para refrescar.

## Estructura del código

- `lib/models/` una clase por tabla, con `fromMap`, `toMap` y `copyWith` (y `argumentos.dart`).
- `lib/services/` acceso a Supabase: `auth_service.dart`, `catalogo_service.dart`, `pedido_service.dart`.
- `lib/components/` widgets reutilizables.
- `lib/pages/` pestañas Inicio, Pedidos y Perfil. Solo muestran y reportan con callbacks.
- `lib/screens/` pantallas con `Scaffold`; `HomeScreen` guarda el estado de la app.
- `lib/core/` tema, formato y cálculos.
- `supabase/migrations/` el script SQL de la base de datos.

## Desarrollo guiado por especificaciones (SDD)

Los artefactos están en `docs/` y se pueden seguir de principio a fin:

| Artefacto | Dónde | Códigos |
|-----------|-------|---------|
| Contexto y PRD | `AGENTS.md`, `docs/prd.md` | O-01 a O-04 |
| Requisitos | `docs/requisitos.md` | RF-01 a RF-17, RNF-01 a RNF-05 |
| Arquitectura | `docs/architectural_spine.md` | AD-xx |
| **Specs** (qué debe hacer) | `docs/specs/` | F-01 a F-08 |
| **Plans** (cómo se programa) | `docs/tecnicas/` | TS-01 a TS-08 |
| **Tasks** (pasos verificables) | `docs/impl_progress.md` | T-01 a T-19 |

La trazabilidad sigue la cadena **RF → F → TS → T**. Por ejemplo, el ingreso va
RF-01 → F-01 → TS-01 → T-02 y T-03. Cada spec y cada plan lista los requisitos o criterios que
cubre, y `docs/impl_progress.md` marca cada tarea con la prueba que se hizo.

### Uso de IA

Las herramientas de IA (Antigravity CLI y Claude) se usaron **a partir de estos documentos** y no
con instrucciones sueltas: las specs y los planes se generaron con las skills del curso
(`sdd-prd`, `sdd-requisitos`, `sdd-arquitectura`, `sdd-specs`, `sdd-critica`, `sdd-tecnicas`,
`sdd-implementar`, en `.agents/skills/`) y el código se pidió tarea por tarea (T-01 a T-19). Cada
tarea se revisó y se probó antes de marcarla como hecha (`flutter analyze`, `flutter test` y
prueba a mano), y los commits de código llevan el identificador de la tarea (por ejemplo `T-08: ...`).

## Limitaciones conocidas

- **Seguridad por filas (RLS) diferida:** las tablas no tienen RLS (decisión de la spine, anotada
  como riesgo). Para uso real hay que activarla antes de publicar la app.
- Las **promociones** no traen datos de ejemplo, así que ese banner no aparece hasta que se agreguen
  filas en `promociones`.
- Las **imágenes de los productos** son emojis guardados en `productos.imagen`; si ese campo
  trae un nombre de archivo (`.jpg`, `.png`), se muestra desde el bucket `productos`. Storage se
  usa de extremo a extremo con la foto de perfil.
- Las **sustituciones** de productos y los cambios de estado de un pedido se hacen a mano desde
  Supabase; la app solo los muestra y permite aceptar o rechazar la sustitución.
