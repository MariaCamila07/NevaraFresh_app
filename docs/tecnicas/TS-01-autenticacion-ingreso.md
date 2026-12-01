---
id: TS-01
titulo: Autenticación e ingreso de clientes
version: 0.2.0
fecha: 2026-11-30
estado: borrador
funcional: F-01 0.2.0
---

# TS-01 · Autenticación e ingreso de clientes

## Resumen

Configura `supabase_flutter` en `pubspec.yaml` e inicializa Supabase en `main.dart` mediante `--dart-define` (`String.fromEnvironment`). Implementa `AuthService` (ingreso, registro con inserción en `clientes`, cierre de sesión) y conecta `LoginScreen`, `RegistroScreen` y `HomeScreen`, actualizando el modelo `Cliente` con `fromMap`, `toMap` y `copyWith`.

## Preparación en Supabase

- Aplicar `supabase/migrations/20261130_initial_schema.sql` en el proyecto de Supabase para contar con `public.clientes` y permisos `grant` para `anon` y `authenticated`.
- Verificar en el dashboard de Supabase Auth que el proveedor Email/Password esté habilitado y definir si la confirmación por correo estará desactivada para pruebas inmediatas en desarrollo.

## Piezas

- `pubspec.yaml` · **cambia** · agrega la dependencia `supabase_flutter` **(T-01)**.
- `lib/main.dart` · **cambia** · lee `SUPABASE_URL` y `SUPABASE_PUBLISHABLE_KEY` con `String.fromEnvironment`, llama `Supabase.initialize` en `main()` **(T-01)** y define la ruta inicial según sesión activa (`AuthService.usuarioActual`) **(T-04)**.
- `lib/services/auth_service.dart` · **nueva** · servicio base de autenticación **(T-01)**; `signIn(String correo, String contrasena) → Future<Cliente>`, `signUp({required String nombre, required String correo, required String contrasena}) → Future<Cliente>` (crea cuenta en Auth, obtiene el `uuid` e inserta la fila en `clientes` con ese `id`), `signOut() → Future<void>`, `obtenerPerfil(String id) → Future<Cliente?>` **(T-02)**.
- `lib/services/catalogo_service.dart` · **nueva** · archivo base del servicio de catálogo **(T-01)**.
- `lib/services/pedido_service.dart` · **nueva** · archivo base del servicio de pedidos, carrito y direcciones **(T-01)**.
- `lib/screens/arranque_screen.dart` · **nueva** · ruta `/`: sin sesión muestra `LoginScreen`; con sesión carga el perfil (con cargando, error, reintentar y cerrar sesión) y pasa a `/home`. `main.dart` arranca siempre en `/`, aunque la URL web traiga otra ruta **(T-04)**.
- `lib/models/cliente.dart` · **cambia** · agrega `factory Cliente.fromMap(Map<String, dynamic> map)`, `Map<String, dynamic> toMap()` y `Cliente copyWith(...)` **(T-02)**.
- `lib/screens/login_screen.dart` · **cambia** · reemplaza credenciales demo de `datos_simulados.dart` por campos vacíos y llamada a `AuthService.signIn`, mostrando estado de carga y error bajo el formulario **(T-03)**.
- `lib/screens/registro_screen.dart` · **cambia** · conecta el formulario a `AuthService.signUp`, mostrando estado de carga y error bajo el formulario **(T-03)**.
- `lib/screens/home_screen.dart` · **cambia** · conecta `_cerrarSesion` a `AuthService.signOut()` y limpia estado en memoria antes de navegar a `/` **(T-04)**.

## Estado

- `_cargando` (`bool`) y `_error` (`String?`) en `_LoginScreenState` y `_RegistroScreenState`: controlan la deshabilitación de `BotonPrimario` / `BotonSecundario` durante la petición y el mensaje de error bajo `CampoTexto`.
- La sesión activa se consulta en `Supabase.instance.client.auth.currentUser` desde `AuthService`.

## Datos

- Tabla `public.clientes`: `id` (`uuid`, PK ref `auth.users(id)`), `nombre` (`text`), `correo` (`text`), `foto_url` (`text?`).
- Flujo de registro: `auth.signUp(email, password)` → devuelve `user.id` (`uuid`) → `insert` en `public.clientes` con `{'id': uuid, 'nombre': nombre, 'correo': correo}`.

## Paquetes y plataformas

- `supabase_flutter` · SDK oficial de Supabase (Auth, PostgREST y Storage). Requiere conexión a internet (`android.permission.INTERNET` en Android; ATS/HTTPS estándar en iOS).
- Variables en tiempo de ejecución: `--dart-define=SUPABASE_URL=...` y `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`.

## Tareas

- **T-01** Configuración inicial: agregar `supabase_flutter` a `pubspec.yaml`, inicializar Supabase en `lib/main.dart` con `String.fromEnvironment` y crear los servicios base (`auth_service.dart`, `catalogo_service.dart`, `pedido_service.dart`). · base · depende de: ninguna
  - Prueba: ejecutar `flutter pub get` y `flutter analyze` sin errores; arrancar la app con `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...` y confirmar que abre sin excepciones de inicialización.
- **T-02** Implementar `fromMap`, `toMap` y `copyWith` en `Cliente` y los métodos `signIn`, `signUp` (creación en Auth + inserción en `clientes` con el `uuid`), `signOut` y `obtenerPerfil` en `AuthService`. · CA-1, CA-2, CA-4, CA-5, CA-6, CA-7 · depende de: T-01
  - Prueba: ejecutar `flutter analyze` sin errores; verificar en código que `signUp` inserta en `clientes` usando exactamente el `uuid` retornado por Auth.
- **T-03** Conectar `LoginScreen` y `RegistroScreen` a `AuthService` con validación de campos obligatorios, estado cargando (acciones deshabilitadas), errores visibles bajo el formulario y sin referencias a `datos_simulados.dart`. · CA-1, CA-2, CA-3, CA-4, CA-5, CA-6 · depende de: T-02
  - Prueba: registrar un cliente nuevo y verificar la fila en `clientes`; cerrar y volver a ingresar con sus credenciales; probar campos vacíos, clave incorrecta y modo avión para verificar mensajes de error y reintento.
- **T-04** Conectar el cierre de sesión en `HomeScreen` con `AuthService.signOut()` y resolver la pantalla inicial en `main.dart` según si hay sesión activa. · CA-7 · depende de: T-02
  - Prueba: con sesión iniciada, ir a Perfil → Cerrar sesión; confirmar regreso a `LoginScreen`, y al reiniciar la app verificar que pide ingresar nuevamente.

## Preguntas abiertas

- ¿Se habilitará confirmación de correo obligatoria en Supabase Auth o inicio de sesión inmediato tras `signUp`?

## Historial

- 0.2.0 · 2026-11-30 · T-04: se agrega `ArranqueScreen` para resolver la ruta inicial según la sesión.
- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-01` `0.2.0`.
