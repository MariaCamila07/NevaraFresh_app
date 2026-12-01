---
documento: spine
proyecto: NevaraFresh · App de Domicilios
version: 0.2.0
fecha: 2026-11-30
estado: borrador
basado_en:
  prd: 0.1.0
  requisitos: 0.1.0
---

# Architectural Spine · NevaraFresh · App de Domicilios

## Resumen

Aplicación móvil de domicilios de productos frescos orientada a clientes finales de NevaraFresh. Se ejecuta en dispositivos móviles Android e iOS construida sobre Flutter. Se conecta de forma directa a un backend serverless provisto por Supabase para autenticación, gestión de datos transaccionales y almacenamiento de archivos.

## Diagrama

```mermaid
flowchart LR
  user([Cliente]) --> app[App Flutter]
  app --> services[Capa de servicios]
  services --> sdk[supabase_flutter]
  sdk --> auth[Auth]
  sdk --> db[(Base de datos · PostgREST)]
  sdk --> storage[(Storage)]
```

## Stack

- **Frontend:** Flutter 3.x y Dart 3.x. Plataformas: Android (10+) e iOS (14+).
- **Paquetes permitidos:** `supabase_flutter` e `image_picker`.
- **Backend:** Supabase con Auth, Base de datos relacional (Postgres expuesto mediante PostgREST) y Storage (buckets `productos` y `fotos_perfil`).

## Qué cubre cada servicio

- **Auth:** Registro de nuevos clientes, autenticación/inicio de sesión con credenciales y cierre de sesión seguro. Cada cliente queda asociado a un identificador único (`uuid`).
- **Base de datos (Postgres / PostgREST):** Tablas operativas para la app de clientes: perfil de clientes, categorías de productos, catálogo de productos frescos con disponibilidad, promociones, libreta de direcciones de entrega, carrito de compras, avisos de disponibilidad, pedidos confirmados y detalle/estado de cada pedido. En las columnas de imagen solo se almacena la ruta en Storage.
- **Storage:** Almacenamiento de imágenes de productos (bucket `productos`) y fotos de perfil de clientes (bucket `fotos_perfil`).

## Invariantes

### AD-01 · Sin backend intermedio propio
- **Regla:** La app Flutter se comunica directamente con las APIs de Supabase a través del SDK `supabase_flutter`; no se despliegan servidores propios, proxies ni microservicios intermedios.
- **Evita:** Agregar costos de mantenimiento, complejidad de despliegue y servidores adicionales para intermediar operaciones ya cubiertas por Supabase.

### AD-02 · Capa de servicios desacoplada de la interfaz
- **Regla:** Las pantallas y widgets visuales nunca consumen directamente el cliente de Supabase; toda consulta, mutación o llamada de autenticación debe estar encapsulada en clases de servicio dedicadas.
- **Evita:** Duplicar consultas SQL/PostgREST en la UI, dispersar la lógica de negocio y romper pantallas cuando cambie la estructura de datos.

### AD-03 · Identidad unificada con Supabase Auth
- **Regla:** Todo registro de datos correspondiente al cliente en la base de datos (perfil, direcciones, carrito, avisos y pedidos) utiliza como clave foránea el `uuid` asignado por Supabase Auth en la sesión.
- **Evita:** Duplicar registros de identidad, tener identificadores inconexos o inconsistencias entre el usuario autenticado y sus órdenes.

### AD-04 · Llaves públicas en el cliente y exclusión de secretos
- **Regla:** La aplicación solo utiliza la URL del proyecto Supabase y la publishable key configuradas en tiempo de compilación/ejecución (`--dart-define` / `String.fromEnvironment`); la clave de servicio (`service_role`) o credenciales administrativas nunca se incluyen en el código ni en el repositorio.
- **Evita:** Comprometer los privilegios administrativos de la base de datos y abrir vulnerabilidades de seguridad desde el cliente móvil.

### AD-05 · Archivos en Supabase Storage y ruta en base de datos
- **Regla:** Todos los archivos e imágenes (fotos de perfil e imágenes de productos) se almacenan en Supabase Storage (`fotos_perfil` y `productos`); la tabla correspondiente en Postgres guarda únicamente la ruta del archivo en Storage, nunca datos binarios ni URLs completas hardcodeadas.
- **Evita:** Sobrecargar la base de datos relacional con binarios o romper referencias cuando cambie la configuración del proyecto o del endpoint de Storage.

### AD-07 · Paquetes externos restringidos
- **Regla:** Los únicos paquetes externos permitidos en el proyecto son `supabase_flutter` e `image_picker` (además del SDK de Flutter y dependencias estándar de desarrollo/lints).
- **Evita:** Introducir dependencias innecesarias, aumentar la superficie de mantenimiento o fragmentar la arquitectura cliente.

## Diferido

- **Pasarela de pago transaccional en línea:** La integración con pasarelas de pago reales está diferida según el alcance del PRD; el checkout registrará la confirmación de pedidos de forma directa (ej. pago contra entrega simulado).
- **AD-06 · Seguridad de datos del cliente mediante Row Level Security (RLS) *(Riesgo)*:** Se difiere la activación de políticas RLS en Postgres para restringir por `uuid` de Supabase Auth las tablas de datos del cliente (`clientes`, `direcciones`, `pedidos`, `detalle_pedido`, `items_carrito`, `avisos_disponibilidad`). **Riesgo:** Mientras RLS permanezca desactivado y los permisos estén abiertos para `anon`/`authenticated`, cualquier cliente con la publishable key podría leer o modificar registros de otros usuarios directamente a través de PostgREST (conectada con `AD-03` y `RNF-04`).

## Historial

- 0.2.0 · 2026-11-30 · Se incorpora Supabase Storage al diagrama e invariantes (`AD-05`), se restringen los paquetes permitidos a `supabase_flutter` e `image_picker` (`AD-07`), se elimina la regla de inicialización en `main.dart` y se mueve `AD-06` (RLS) a Diferido anotado como riesgo.
- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en PRD 0.1.0 y Requisitos 0.1.0.
