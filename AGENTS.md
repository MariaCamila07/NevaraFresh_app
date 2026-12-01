# AGENTS.md

## Qué es la app

**NevaraFresh · App de Domicilios** es una aplicación móvil en Flutter **exclusivamente para clientes finales** que compran productos frescos a domicilio (según `docs/prd.md`).

Desde la app, el cliente registrado puede:
- Iniciar sesión y crear una cuenta.
- Consultar el catálogo de productos frescos por categorías, promociones y detalle de cada producto.
- Armar su carrito de compras, seleccionar o registrar direcciones de entrega y confirmar pedidos.
- Consultar el historial y el estado de sus pedidos, y gestionar su perfil básico.

No incluye sistemas internos de NevaraFresh (inventarios, compras, logística, proveedores), app para repartidores, pasarelas de pago reales, cupones, chat de soporte ni reseñas de productos. Tampoco forma parte de esta app ninguna red operativa interna.

## Stack y configuración

- **Frontend:** Flutter / Dart (`lib/main.dart`).
- **Backend (Supabase):** paquete `supabase_flutter`, usando:
  - **Auth:** registro, inicio y cierre de sesión con correo y contraseña.
  - **Postgres (PostgREST):** tablas operativas definidas en `supabase/migrations/20261130_initial_schema.sql`.
  - **Storage:** buckets públicos `productos` (imágenes del catálogo) y `fotos_perfil` (fotos de perfil de clientes). En las tablas solo se guarda la ruta del archivo en Storage.
- **Paquete adicional permitido:** `image_picker` (para seleccionar la foto de perfil desde galería).
- **Credenciales de Supabase:** la URL y la publishable key se leen en tiempo de compilación/ejecución con `String.fromEnvironment` mediante `--dart-define` (`SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY`). Nunca deben ir escritas en el código ni debe incluirse la `service_role` key.

## Registro y autenticación

- `AuthService.signUp` crea la cuenta en Supabase Auth, obtiene el `uuid` del usuario recién creado y después inserta la fila en `public.clientes` usando ese mismo `id` como llave primaria.
- Toda la información del cliente en la base de datos (`clientes`, `direcciones`, `items_carrito`, `avisos_disponibilidad` y `pedidos`) referencia ese `uuid` de Supabase Auth.

## Base de datos (`supabase/migrations/20261130_initial_schema.sql`)

Las tablas vigentes del proyecto son únicamente las definidas en la migración inicial (sin RLS activo; permisos otorgados a `anon` y `authenticated`):

- `clientes`: `id` (`uuid`, PK ref `auth.users(id)`), `nombre` (`text`), `correo` (`text`, único), `foto_url` (`text`, nullable).
- `direcciones`: `id` (`uuid`, PK), `cliente_id` (`uuid`, FK a `clientes`), `direccion` (`text`), `ciudad` (`text`).
- `categorias`: `id` (`uuid`, PK), `nombre` (`text`), `emoji` (`text`, nullable).
- `productos`: `id` (`uuid`, PK), `categoria_id` (`uuid`, FK a `categorias`), `nombre` (`text`), `presentacion` (`text`), `descripcion` (`text`, nullable), `precio` (`numeric(10,2)`), `imagen` (`text`, nullable), `stock` (`int`), `fecha_llegada` (`timestamptz`, nullable), `descuento_rescate` (`int`, nullable).
- `promociones`: `id` (`uuid`, PK), `categoria_id` (`uuid`, FK a `categorias`), `titulo` (`text`), `subtitulo` (`text`, nullable), `ciudad` (`text`, nullable), `imagen` (`text`, nullable), `fecha_inicio` (`timestamptz`, nullable), `fecha_fin` (`timestamptz`, nullable).
- `pedidos`: `id` (`int`, identity PK), `cliente_id` (`uuid`, FK a `clientes`), `direccion_id` (`uuid`, FK a `direcciones`), `fecha` (`timestamptz`), `estado` (`text`: `'Recibido'`, `'Preparando'`, `'En camino'`, `'Entregado'`), `total` (`numeric(10,2)`).
- `detalle_pedido`: `id` (`uuid`, PK), `pedido_id` (`int`, FK a `pedidos`), `producto_id` (`uuid`, FK a `productos`), `cantidad` (`int`), `precio_unitario` (`numeric(10,2)`), `subtotal` (`numeric(10,2)`), `sustituto_id` (`uuid`, nullable FK a `productos`), `estado_sustitucion` (`text`, nullable: `'Pendiente'`, `'Aceptada'`, `'Rechazada'`).
- `items_carrito`: `id` (`uuid`, PK), `cliente_id` (`uuid`, FK a `clientes`), `producto_id` (`uuid`, FK a `productos`), `cantidad` (`int`), único por `(cliente_id, producto_id)`.
- `avisos_disponibilidad`: `id` (`uuid`, PK), `cliente_id` (`uuid`, FK a `clientes`), `producto_id` (`uuid`, FK a `productos`), `fecha_solicitud` (`timestamptz`).

No inventes tablas, columnas ni buckets adicionales sin consultar primero.

## Estructura de `lib/`

- `lib/main.dart`: `MaterialApp` con la configuración de tema y tabla de rutas nombradas (`/` para login, `/registro`, `/home`, `/producto`, `/carrito`, `/direcciones`, `/agregar-direccion`, `/confirmado`, `/pedido`, `/galeria`).
- `lib/components/`: widgets reutilizables de la interfaz (tarjetas, botones, campos de texto, encabezados, etiquetas de estado, barra de navegación, etc.).
- `lib/core/`: utilidades y configuración compartida (`tema.dart`, `formato.dart`, `calculos.dart`).
- `lib/data/`: datos simulados temporales (`datos_simulados.dart`) en proceso de reemplazo por los servicios de Supabase.
- `lib/models/`: modelos de dominio y argumentos de navegación (`cliente.dart`, `direccion.dart`, `categoria.dart`, `producto.dart`, `promocion.dart`, `pedido.dart`, `detalle_pedido.dart`, `item_carrito.dart`, `aviso_disponibilidad.dart`, `argumentos.dart`).
- `lib/pages/`: vistas de las pestañas principales dentro de `HomeScreen` (`inicio_page.dart`, `pedidos_page.dart`, `perfil_page.dart`).
- `lib/screens/`: pantallas con `Scaffold` (`login_screen.dart`, `registro_screen.dart`, `home_screen.dart`, `producto_detalle_screen.dart`, `carrito_screen.dart`, `direcciones_screen.dart`, `agregar_direccion_screen.dart`, `pedido_confirmado_screen.dart`, `pedido_detalle_screen.dart`, `galeria_screen.dart`).
- *(Capa de servicios en `lib/services/` por crear según `docs/impl_progress.md` y `docs/architectural_spine.md`: `auth_service.dart`, `catalogo_service.dart`, `pedido_service.dart` para desacoplar Supabase de la UI).*

## Documentos

La documentación de referencia del proyecto está en `docs/`:
- `docs/prd.md`: PRD con el problema, usuarios, objetivos, alcance y restricciones de la app de domicilios.
- `docs/requisitos.md`: requisitos funcionales (`RF-xx`) y no funcionales (`RNF-xx`).
- `docs/architectural_spine.md`: spine arquitectónica (diagrama, stack, alcance por servicio e invariantes `AD-xx`).
- `docs/specs/`: especificaciones funcionales (`F-01` a `F-08`), sin detalles tecnológicos.
- `docs/tecnicas/`: especificaciones técnicas (`TS-01` a `TS-08`), una por spec funcional, con sus tareas `T-xx`.
- `docs/impl_progress.md`: registro de avance de implementación de las tareas (`T-01` a `T-19`).
