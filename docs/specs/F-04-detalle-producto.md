---
id: F-04
titulo: Detalle de producto fresco
version: 0.1.0
fecha: 2026-11-06
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-04, RF-11]
depende_de: [F-03]
---

# F-04 · Detalle de producto fresco

## Objetivo

Permite que el cliente consulte la información completa de un producto fresco y mantiene deshabilitada la acción de compra si el producto se encuentra agotado.

## Flujo principal

1. El cliente selecciona un producto desde la vista de catálogo.
2. El sistema presenta la pantalla de detalle mostrando la imagen ampliada, nombre, presentación (unidad o peso), descripción y precio.
3. Al tratarse de un producto disponible, el sistema mantiene habilitado el botón para agregarlo al carrito de compras.

## Flujos alternos

- **A1 · Producto con distintivo de agotado:** Si el producto consultado no cuenta con stock disponible, el sistema muestra el distintivo "Agotado" y mantiene deshabilitada e inactiva la acción de agregar al carrito, impidiendo cualquier adición.

## Reglas

- Si un producto exhibe el distintivo de "Agotado", la acción de agregar al carrito debe permanecer estrictamente inactiva y deshabilitada.
- El precio debe estar claramente asociado a la presentación ofrecida (ej. por kilogramo, por paquete, por unidad).

## Estados

- **Cargando:** Indicador de carga visual mientras se recupera la información detallada del producto.
- **Vacío:** No aplica; el acceso ocurre a partir de un producto seleccionado.
- **Error:** Mensaje de error si la información del producto no puede recuperarse, con opción de regresar al catálogo.

## Datos

- Producto: nombre, imagen, descripción, presentación, precio unitario y estado de disponibilidad.

## Criterios de aceptación

- **CA-1** Dado un producto con disponibilidad confirmada, cuando el cliente abre su detalle, entonces visualiza nombre, presentación, descripción, precio y la acción para agregar al carrito habilitada.
- **CA-2** Dado un producto con distintivo de agotado, cuando el cliente abre su detalle, entonces visualiza el distintivo "Agotado" y la acción para agregar al carrito se encuentra deshabilitada.
- **CA-3** Dado un fallo al cargar la información del producto, cuando el cliente lo selecciona, entonces ve un mensaje de error y la opción para volver al catálogo.

## Fuera de alcance

- Sección de valoraciones, opiniones o reseñas de clientes.
- Recomendación de productos sustitutos o similares.

## Preguntas abiertas

- ¿Se mostrará en el detalle una fecha estimada de reposición para productos agotados?

## Historial

- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-04 y RF-11.
