---
id: F-02
titulo: Perfil del cliente
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-02, RF-16]
depende_de: [F-01]
---

# F-02 · Perfil del cliente

## Objetivo

Permite que el cliente comprador consulte la información básica de su cuenta y cambie su foto de perfil.

## Flujo principal

1. El cliente autenticado accede a la sección de perfil.
2. El sistema consulta y muestra el nombre completo, el correo electrónico y la foto de perfil del cliente (o un avatar predeterminado con su inicial si aún no tiene foto).

## Flujos alternos

- **A1 · Cambiar foto de perfil:** Desde la sección de perfil, el cliente selecciona la opción para cambiar su foto, elige una imagen desde su dispositivo, el sistema la guarda en el almacenamiento de imágenes, actualiza la foto asociada al cliente y la muestra inmediatamente en el perfil.
- **A2 · Cancelar selección de foto:** Si el cliente abre el selector de imágenes y cancela sin elegir fotografía, el sistema mantiene la foto o avatar actual sin realizar cambios.

## Reglas

- Solo se puede consultar y actualizar el perfil correspondiente a la cuenta que tiene la sesión activa.
- El nombre completo y el correo electrónico son de solo lectura en esta versión; únicamente la foto de perfil es editable.
- Cuando el cliente no cuenta con una foto de perfil guardada, se muestra un avatar predeterminado con la inicial de su nombre.
- La foto de perfil actualizada persiste entre sesiones.

## Estados

- **Cargando:** Indicador visual de carga mientras se obtienen los datos del perfil o mientras se guarda la nueva foto seleccionada.
- **Vacío:** Si no hay foto de perfil registrada, se muestra el avatar predeterminado con la inicial del nombre del cliente.
- **Error:** Mensaje informativo que indica que no fue posible cargar los datos del perfil o guardar la nueva foto de perfil, acompañado de opción para reintentar sin perder el estado anterior.

## Datos

- Nombre completo del cliente.
- Correo electrónico.
- Foto de perfil.

## Criterios de aceptación

- **CA-1** Dado un cliente con sesión activa, cuando ingresa a la sección de perfil, entonces visualiza su nombre completo, correo electrónico y su foto de perfil (o avatar predeterminado si aún no tiene foto).
- **CA-2** Dado un cliente en su perfil, cuando elige una nueva fotografía desde su dispositivo, entonces la imagen se guarda en el almacenamiento de imágenes y se muestra actualizada en su perfil de forma persistente.
- **CA-3** Dado un cliente que inicia el cambio de foto pero cancela sin seleccionar imagen, cuando vuelve al perfil, entonces su foto o avatar previo permanece sin cambios.
- **CA-4** Dado que ocurre una interrupción de conexión al consultar el perfil o al guardar la nueva foto, entonces visualiza un mensaje de error con opción para reintentar y se conserva la información previa.

## Fuera de alcance

- Modificación o edición de nombre o correo electrónico.
- Cierre de sesión de la cuenta (especificado en `F-01`).
- Eliminación de la cuenta de cliente.

## Preguntas abiertas

- ¿Cuál es el tamaño máximo en megabytes o los formatos de imagen permitidos para la foto de perfil?

## Historial

- 0.2.0 · 2026-11-30 · Se incorpora el cambio de foto de perfil con almacenamiento persistente (RF-16) y se alinea el perfil a nombre, correo y foto.
- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-02.
