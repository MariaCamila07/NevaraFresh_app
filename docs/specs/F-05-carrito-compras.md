---
id: F-05
titulo: Carrito de compras
version: 0.2.0
fecha: 2026-11-06
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-05, RF-06, RF-11]
depende_de: [F-04]
---

# F-05 · Carrito de compras

## Objetivo

Permite que el cliente agregue productos frescos disponibles, modifique las cantidades de los artículos en su compra, retire artículos que presenten quiebre de stock y visualice el desglose de subtotales y el valor total a pagar.

## Flujo principal

1. El cliente agrega al carrito un producto fresco disponible desde el detalle del producto.
2. El cliente ingresa a la vista del carrito de compras.
3. El sistema muestra la lista de artículos seleccionados con su presentación, precio unitario, cantidad y subtotal calculado por artículo.
4. El sistema presenta el valor total a pagar sumando todos los subtotales.
5. El cliente modifica la cantidad de un producto (incrementando o decrementando las unidades).
6. El sistema recalcula y actualiza de inmediato el subtotal del artículo y el total de la compra.

## Flujos alternos

- **A1 · Intento de agregar producto agotado:** Si un producto tiene el distintivo de agotado, el sistema impide agregarlo al carrito manteniendo deshabilitada la acción de compra.
- **A2 · Límite inferior de cantidad:** Al decrementar la cantidad de un artículo disponible, el valor mínimo permitido es de 1 unidad.
- **A3 · Quitar producto con distintivo de agotado:** Si un producto previamente agregado entra en quiebre de stock y exhibe el distintivo de "Agotado", el sistema habilita una opción para removerlo del carrito. Al confirmar el retiro, el producto se elimina del carrito y se recalculan los subtotales y el total.

## Reglas

- Únicamente se pueden agregar al carrito productos que no cuenten con el distintivo de agotado.
- El cliente puede modificar las cantidades de los productos disponibles (mínimo 1 unidad).
- Solo se permite quitar o eliminar del carrito aquellos artículos que presenten el distintivo de "Agotado". Los productos disponibles no admiten eliminación directa.
- El subtotal por producto equivale a multiplicar el precio unitario por la cantidad seleccionada.
- El valor total a pagar equivale a la suma exacta de los subtotales de todos los artículos presentes en el carrito.

## Estados

- **Cargando:** Indicador visual mientras se recalculan los totales o se actualizan las cantidades en el carrito.
- **Vacío:** Mensaje que informa "Tu carrito está vacío" con un enlace hacia el catálogo de productos cuando no se han agregado artículos.
- **Error:** Mensaje de error visible si ocurre una falla al sincronizar las cantidades o totales del carrito, con opción para reintentar.

## Datos

- Artículos en el carrito: producto, precio unitario, cantidad seleccionada y subtotal.
- Total a pagar consolidado.

## Criterios de aceptación

- **CA-1** Dado un producto disponible, cuando el cliente lo añade al carrito, entonces se muestra en el listado del carrito con cantidad inicial de 1 y su subtotal correspondiente.
- **CA-2** Dado un producto presente en el carrito, cuando el cliente incrementa o disminuye su cantidad, entonces el subtotal del artículo y el total a pagar se recalculan de forma inmediata.
- **CA-3** Dado un producto con distintivo de agotado, cuando el cliente intenta agregarlo, entonces la acción permanece deshabilitada impidiendo su ingreso al carrito.
- **CA-4** Dado un artículo disponible en el carrito con cantidad igual a 1, cuando el cliente intenta decrementar la cantidad, entonces la cantidad se mantiene en 1 sin reducirse.
- **CA-5** Dado un artículo en el carrito que presenta el distintivo de "Agotado", cuando el cliente presiona la opción para quitarlo, entonces el producto se remueve del carrito y el total a pagar se recalcula de inmediato.
- **CA-6** Dado un carrito sin artículos, cuando el cliente accede a la vista, entonces visualiza el estado vacío con el mensaje "Tu carrito está vacío".

## Fuera de alcance

- Eliminación de productos disponibles del carrito de compras (solo se permite retirar artículos agotados).
- Aplicación de cupones de descuento, promociones o códigos de beneficio.
- Guardado de artículos para comprar más tarde (lista de deseos).

## Preguntas abiertas

- ¿Existe un tope máximo de unidades por producto al modificar cantidades en el carrito?

## Historial

- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-05, RF-06 y RF-11.
- 0.2.0 · 2026-11-06 · Se habilita la opción de retirar del carrito únicamente productos que cuenten con distintivo de agotado.
