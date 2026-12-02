---
id: F-06
titulo: Gestión de direcciones de entrega
version: 0.3.0
fecha: 2026-11-30
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-07, RF-17]
depende_de: [F-01]
---

# F-06 · Gestión de direcciones de entrega

## Objetivo

Permite que el cliente guarde múltiples direcciones de entrega a domicilio, seleccione una para su pedido dentro del flujo de compra y elimine direcciones guardadas que ya no necesite.

## Flujo principal

1. Desde el carrito de compras o la gestión de direcciones, el cliente accede a la lista de direcciones de entrega.
2. El sistema muestra las direcciones que el cliente ha guardado previamente.
3. El cliente presiona la opción para registrar una nueva dirección cuando lo requiera.
4. El cliente diligencia la dirección completa (calle, número, detalles) y la ciudad.
5. El cliente presiona la opción para guardar.
6. El sistema almacena la nueva dirección y la muestra en la lista.
7. El cliente selecciona la dirección deseada para el despacho de su pedido y avanza hacia el resumen del pedido.

## Flujos alternos

- **A1 · Datos obligatorios faltantes:** Si el cliente intenta guardar una dirección sin completar la dirección o la ciudad, el sistema muestra una alerta indicando los campos requeridos y no registra la dirección.
- **A2 · Eliminar una dirección guardada:** El cliente presiona la opción de eliminar en una de sus direcciones guardadas; el sistema borra la dirección de la lista del cliente y, si correspondía a la dirección seleccionada para compra, limpia o actualiza la selección activa.

## Reglas

- El cliente puede registrar, consultar, seleccionar y eliminar direcciones asociadas a su cuenta.
- El registro y la selección de direcciones están disponibles dentro del flujo de compra antes de la revisión del resumen del pedido.
- Toda dirección guardada pertenece de forma exclusiva al cliente que la registró.
- Para proceder con la compra, se debe contar con exactamente una dirección seleccionada como destino de entrega.
- Una dirección eliminada deja de aparecer disponible para nuevos pedidos.

## Estados

- **Cargando:** Indicador de carga visual mientras se recupera la lista de direcciones guardadas, se registra una nueva o se procesa una eliminación.
- **Vacío:** Mensaje visible que informa que aún no hay direcciones guardadas, junto con la opción para registrar la primera dirección.
- **Error:** Mensaje visible si ocurre una falla al cargar, guardar o eliminar direcciones, con opción para reintentar.

## Datos

- Dirección: texto de dirección completa (vía, número, detalles), ciudad e indicador de dirección seleccionada.

## Criterios de aceptación

- **CA-1** Dado un cliente con direcciones registradas, cuando accede a la gestión o selección de direcciones, entonces visualiza cada dirección con su detalle completo y ciudad.
- **CA-2** Dado un cliente que ingresa datos válidos para una nueva dirección y confirma el guardado, entonces la nueva dirección se añade a su lista de direcciones disponibles.
- **CA-3** Dado un listado de direcciones guardadas, cuando el cliente marca una de ellas y continúa, entonces queda establecida como la dirección seleccionada para la entrega en el resumen del pedido.
- **CA-4** Dado un fallo de comunicación al intentar registrar una nueva dirección, cuando el cliente presiona guardar, entonces ve un mensaje de error y los datos diligenciados no se pierden.
- **CA-5** Dado un cliente con al menos una dirección guardada, cuando presiona eliminar sobre una dirección, entonces la dirección desaparece de su lista de forma persistente.
- **CA-6** Dado un fallo de comunicación al intentar eliminar una dirección, cuando el cliente ejecuta la eliminación, entonces ve un mensaje de error y la dirección permanece en su lista.

## Fuera de alcance

- Geolocalización satelital o selección de dirección en un mapa interactivo.
- Modificación o edición en sitio de direcciones guardadas previamente.
- Validación automática de cobertura de reparto por coordenadas.

## Preguntas abiertas

- ¿Existe un límite máximo de direcciones permitidas por cada cuenta de cliente?

## Historial

- 0.3.0 · 2026-11-30 · Se incorpora la eliminación de direcciones guardadas (RF-17) y se alinean los campos a dirección y ciudad.
- 0.2.0 · 2026-11-06 · Se aclara que el registro y selección de direcciones ocurren dentro del flujo de compra antes del resumen del pedido.
- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-07.
