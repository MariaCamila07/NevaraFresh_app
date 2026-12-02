---
id: F-03
titulo: Catálogo de productos frescos
version: 0.1.0
fecha: 2026-11-06
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-03, RF-10]
depende_de: [F-01]
---

# F-03 · Catálogo de productos frescos

## Objetivo

Permite que el cliente explore los productos frescos disponibles organizados por categorías e identifique con claridad aquellos que presentan quiebre de inventario mediante un distintivo de agotado.

## Flujo principal

1. El cliente ingresa a la vista del catálogo de productos.
2. El sistema presenta el selector de categorías disponibles.
3. El cliente selecciona una categoría para filtrar.
4. El sistema muestra la lista de productos pertenecientes a esa categoría, exhibiendo imagen, nombre y precio unitario.

## Flujos alternos

- **A1 · Producto sin disponibilidad:** Si un producto del catálogo no cuenta con unidades disponibles en el inventario, el sistema muestra sobre dicho producto un distintivo visible y destacado con la etiqueta "Agotado".
- **A2 · Selección de otra categoría:** El cliente elige una categoría diferente y el sistema actualiza el listado con los productos correspondientes.

## Reglas

- Todo producto catalogado debe estar asociado a una categoría válida.
- Todo producto que carezca de stock disponible debe mostrar de forma obligatoria el distintivo "Agotado".

## Estados

- **Cargando:** Indicador visual de carga al inicializar el catálogo o cambiar de categoría seleccionada.
- **Vacío:** Mensaje visible que informa "No hay productos disponibles en esta categoría" cuando una categoría no registra artículos.
- **Error:** Mensaje de error si falla la consulta de categorías o productos, junto con una opción para reintentar la carga.

## Datos

- Categorías: nombre e identificador.
- Productos: nombre, imagen, precio de venta, presentación e indicador de disponibilidad en inventario.

## Criterios de aceptación

- **CA-1** Dado que el cliente se encuentra en el catálogo, cuando selecciona una categoría, entonces se muestran los productos asociados a ella con su nombre, imagen y precio.
- **CA-2** Dado un producto sin stock disponible en inventario, cuando se lista en el catálogo, entonces muestra de forma visible el distintivo de "Agotado".
- **CA-3** Dado que una categoría no tiene productos asociados, cuando el cliente la selecciona, entonces visualiza el mensaje "No hay productos disponibles en esta categoría".
- **CA-4** Dado un fallo de comunicación al consultar el catálogo, cuando el cliente abre la sección, entonces ve un mensaje de error y la opción para reintentar.

## Fuera de alcance

- Búsqueda libre por texto o barra de búsqueda predictiva.
- Filtros por rango de precios o por ofertas especiales.
- Ordenamiento personalizado (ej. menor a mayor precio).

## Preguntas abiertas

- ¿El orden de visualización de las categorías es configurable dinámicamente o predeterminado?

## Historial

- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-03 y RF-10.
