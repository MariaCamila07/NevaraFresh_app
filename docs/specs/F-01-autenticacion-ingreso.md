---
id: F-01
titulo: Autenticación e ingreso de clientes
version: 0.2.0
fecha: 2026-11-30
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-01, RF-14, RF-15]
depende_de: []
---

# F-01 · Autenticación e ingreso de clientes

## Objetivo

Permite que el cliente comprador se registre con correo electrónico y contraseña, ingrese a la aplicación con sus credenciales y cierre su sesión activa.

## Flujo principal

1. El cliente abre la aplicación y visualiza el formulario de ingreso.
2. El cliente ingresa su correo electrónico y su contraseña.
3. El cliente presiona la opción para ingresar.
4. El sistema valida las credenciales y da acceso al catálogo principal de productos.

## Flujos alternos

- **A1 · Credenciales inválidas:** Si el correo electrónico o la contraseña no coinciden con una cuenta registrada, el sistema muestra el mensaje "Credenciales incorrectas", mantiene al usuario en la pantalla y conserva el correo ingresado.
- **A2 · Campos obligatorios incompletos:** Si el cliente intenta ingresar dejando el correo o la contraseña en blanco, el sistema muestra una advertencia indicando que ambos campos son obligatorios y no envía la solicitud.
- **A3 · Registro de nueva cuenta:** El usuario selecciona la opción para crear una cuenta, diligencia su nombre, correo electrónico y contraseña, y confirma el registro; el sistema crea la cuenta del cliente y le da acceso al catálogo principal.
- **A4 · Registro con datos faltantes o correo ya existente:** Si el usuario intenta registrarse dejando campos obligatorios vacíos o con un correo electrónico ya asociado a otra cuenta, el sistema muestra un mensaje de error claro y mantiene al usuario en el formulario conservando los datos digitados.
- **A5 · Cierre de sesión:** El cliente con sesión activa selecciona la opción para cerrar sesión; el sistema finaliza la sesión actual y redirige al cliente al formulario de ingreso.

## Reglas

- Solo los clientes con cuenta registrada pueden acceder al sistema (no se admite modo invitado).
- La contraseña no se muestra en texto legible durante su digitación tanto en ingreso como en registro.
- Para ingresar, correo electrónico y contraseña son obligatorios; para registrarse, nombre, correo electrónico y contraseña son obligatorios.
- Cada correo electrónico puede asociarse únicamente a una cuenta de cliente.
- Al cerrar sesión, el cliente pierde el acceso a su catálogo, carrito, perfil y pedidos hasta que vuelva a ingresar.

## Estados

- **Cargando:** Indicador visual de espera mientras se validan las credenciales, se crea la cuenta o se cierra la sesión; las acciones del formulario se deshabilitan temporalmente.
- **Vacío:** Formulario inicial de ingreso o registro con los campos limpios, listos para la captura de datos.
- **Error:** Mensaje de error visible si ocurre una falla en la comunicación con el servicio de autenticación o datos inválidos, con opción para reintentar.

## Datos

- Nombre completo del cliente (para registro).
- Correo electrónico del cliente.
- Contraseña.

## Criterios de aceptación

- **CA-1** Dado un cliente registrado con credenciales correctas, cuando ingresa su correo y contraseña y presiona ingresar, entonces accede exitosamente al catálogo de productos.
- **CA-2** Dado un cliente que ingresa una contraseña incorrecta o un correo inexistente, cuando presiona ingresar, entonces visualiza el mensaje "Credenciales incorrectas" y permanece en la pantalla de ingreso.
- **CA-3** Dado un cliente en el formulario de ingreso, cuando presiona ingresar con uno o ambos campos vacíos, entonces visualiza un mensaje indicando que los campos son obligatorios.
- **CA-4** Dado un fallo de comunicación con el servicio de autenticación, cuando el cliente presiona ingresar o registrarse, entonces ve un mensaje de error de conexión con la opción de reintentar.
- **CA-5** Dado un usuario sin cuenta previa, cuando completa nombre, correo electrónico válido y contraseña y confirma el registro, entonces su cuenta queda creada y accede al catálogo de productos.
- **CA-6** Dado un usuario en el formulario de registro con campos vacíos o un correo electrónico ya registrado, cuando intenta crear la cuenta, entonces visualiza un mensaje de error y permanece en el formulario de registro.
- **CA-7** Dado un cliente con sesión activa, cuando selecciona cerrar sesión, entonces su sesión se finaliza y visualiza nuevamente el formulario de ingreso.

## Fuera de alcance

- Recuperación o cambio de contraseña olvidada.
- Acceso en modalidad de cliente invitado sin credenciales.

## Preguntas abiertas

- ¿Se establecerá una cantidad máxima de intentos fallidos consecutivos antes de un bloqueo temporal?

## Historial

- 0.2.0 · 2026-11-30 · Se incorporan el registro de nuevas cuentas (RF-14) y el cierre de sesión (RF-15).
- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-01.
