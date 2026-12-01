---
id: TS-02
titulo: Perfil del cliente
version: 0.2.0
fecha: 2026-11-30
estado: borrador
funcional: F-02 0.2.0
---

# TS-02 · Perfil del cliente

## Resumen

Muestra el perfil del cliente cargado desde `public.clientes` y permite seleccionar una imagen con `image_picker`, subirla al bucket `fotos_perfil` en Supabase Storage y guardar la ruta en `clientes.foto_url`. Si no hay foto o si la tabla/campo está vacío, se muestra el avatar con la inicial.

## Preparación en Supabase

- Confirmar en el dashboard de Storage que existe el bucket público `fotos_perfil` y las políticas de lectura pública e `insert`/`update` para `authenticated` creadas por `supabase/migrations/20261130_initial_schema.sql`.

## Piezas

- `pubspec.yaml` · **cambia** · agrega `image_picker` **(T-05)**.
- `android/app/src/main/AndroidManifest.xml` y `ios/Runner/Info.plist` · **cambia** · iOS declara `NSPhotoLibraryUsageDescription`; Android no requiere permiso de galería porque `image_picker` usa el selector del sistema **(T-05)**.
- `lib/services/auth_service.dart` · **cambia** · agrega `actualizarFotoPerfil({required String clienteId, required Uint8List bytes, required String extension}) → Future<String>` (sube a `fotos_perfil` y actualiza `clientes.foto_url` con la ruta) y `urlFotoPerfil(String ruta) → String` **(T-05)**.
- `lib/components/encabezado_perfil.dart` · **cambia** · recibe `String? fotoUrl`, `bool cargandoFoto` y `Function()? onCambiarFoto`; muestra `Image.network` cuando hay foto o el círculo con inicial si está vacía, más indicador de carga durante la subida **(T-06)**.
- `lib/pages/perfil_page.dart` · **cambia** · propaga `fotoUrl`, `cargandoFoto` y `onCambiarFoto` a `EncabezadoPerfil` y oculta secciones cuya tabla venga vacía (`direcciones` o `avisos`) cuando corresponda **(T-06)**.
- `lib/screens/home_screen.dart` · **cambia** · usa `ImagePicker().pickImage(source: ImageSource.gallery)`, llama a `AuthService.actualizarFotoPerfil`, actualiza `_cliente = _cliente!.copyWith(fotoUrl: ...)` y muestra `SnackBar` si falla **(T-06)**.

## Estado

- `_cliente` (`Cliente?`) y `_cargandoFoto` (`bool`) en `_HomeScreenState`: `_cargandoFoto` se activa durante la subida a Storage y se desactiva al terminar o fallar, evitando múltiples cargas simultáneas.
- Si el usuario cancela `pickImage` (retorna `null`), no se modifica `_cliente`.

## Datos

- Tabla `public.clientes`: columna `foto_url` (`text?`) almacena únicamente la ruta en Storage (ej. `<cliente_id>/avatar_<timestamp>.jpg`).
- Bucket Storage: `fotos_perfil` (público). La URL pública se resuelve en `AuthService.urlFotoPerfil` mediante `storage.from('fotos_perfil').getPublicUrl(ruta)`.

## Paquetes y plataformas

- `image_picker` · selección de imagen desde la galería del dispositivo.
  - iOS (`ios/Runner/Info.plist`): agregar `NSPhotoLibraryUsageDescription`.
  - Android: sin permisos adicionales (selector de fotos del sistema).
  - La imagen se pide con `maxWidth: 800` e `imageQuality: 85`.

## Tareas

- **T-05** Agregar `image_picker` en `pubspec.yaml`, configurar permisos en Android e iOS e implementar `actualizarFotoPerfil` y `urlFotoPerfil` en `AuthService`. · CA-2, CA-4 · depende de: T-01, T-02
  - Prueba: `flutter pub get` y `flutter analyze` sin errores; verificar que `actualizarFotoPerfil` sube al bucket `fotos_perfil` y actualiza `clientes.foto_url` con la ruta.
- **T-06** Actualizar `EncabezadoPerfil`, `PerfilPage` y `HomeScreen` para mostrar la foto de perfil desde Storage (o avatar con inicial si `foto_url` es nula), cambiar la foto desde galería manejando cancelación, estado cargando y `SnackBar` de error. · CA-1, CA-2, CA-3, CA-4 · depende de: T-05
  - Prueba: abrir Perfil sin foto (ver inicial), tocar para elegir foto y cancelar (sin cambios), elegir una foto (ver carga y nueva imagen persistida tras reiniciar sesión), y probar sin red (ver `SnackBar` de error conservando foto anterior).

## Preguntas abiertas

- Las fotos anteriores quedan en el bucket (no hay política de borrado).

## Historial

- 0.2.0 · 2026-11-30 · T-05/T-06: sin permiso en Android, redimensionamiento al elegir y `Uint8List` para los bytes.
- 0.1.0 · 2026-11-30 · Primera versión técnica basada en `F-02` `0.2.0`.
