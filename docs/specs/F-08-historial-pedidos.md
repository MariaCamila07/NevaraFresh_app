---
id: F-08
titulo: Historial y estado de pedidos
version: 0.1.0
fecha: 2026-11-06
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-12, RF-13]
depende_de: [F-07]
---

# F-08 · Historial y estado de pedidos

## Objetivo

Permite que el cliente consulte la lista de todos los pedidos que ha realizado y verifique el estado actual de seguimiento de cada orden.

## Flujo principal

1. El cliente accede a la sección de pedidos.
2. El sistema consulta y muestra la lista cronológica de pedidos realizados por el cliente, ordenados desde el más reciente.
3. Para cada pedido, el sistema exhibe su identificador o código, la fecha de creación, el monto total y su estado actual (ej. Recibido, En preparación, Despachado, Entregado).
4. El cliente selecciona un pedido para consultar el detalle de los productos ordenados y la dirección de entrega correspondiente.

## Flujos alternos

- **A1 · Actualización del estado:** Al ingresar o refrescar la sección, el sistema refleja el cambio si el estado del pedido avanzó en su proceso de atención.

## Reglas

- El cliente únicamente puede visualizar los pedidos asociados a su cuenta autenticada.
- Todo pedido confirmado debe figurar en el historial con su respectivo estado asignado.
- El historial de pedidos es de consulta (solo lectura).

## Estados

- **Cargando:** Indicador de carga visual mientras se recupera la lista de pedidos del cliente.
- **Vacío:** Mensaje que informa "Aún no has realizado ningún pedido", acompañado de un enlace para ir al catálogo a comprar.
- **Error:** Mensaje de error si se interrumpe la comunicación al consultar el historial, junto con un botón para reintentar la carga.

## Datos

- Pedidos: código de pedido, fecha de compra, valor total, estado del pedido (ej. Recibido, En preparación, Despachado, Entregado, Cancelado), dirección de destino y detalle de productos comprados.

## Criterios de aceptación

- **CA-1** Dado un cliente con pedidos confirmados, cuando ingresa a la sección de pedidos, entonces visualiza la lista ordenada cronológicamente con el código, fecha, valor y estado de cada pedido.
- **CA-2** Dado un pedido en el historial, cuando el cliente lo selecciona, entonces visualiza el desglose de los productos que formaron parte de la compra y la dirección de entrega.
- **CA-3** Dado un cliente sin pedidos registrados, cuando accede al historial, entonces ve el mensaje "Aún no has realizado ningún pedido" y la opción para explorar el catálogo.
- **CA-4** Dado un fallo de comunicación al cargar el historial, cuando el cliente abre la sección, entonces ve un mensaje de error y un botón para reintentar.

## Fuera de alcance

- Cancelación de pedidos activos por parte del cliente desde la app.
- Seguimiento por geolocalización en mapa en tiempo real del repartidor.
- Calificaciones y comentarios posteriores a la entrega.

## Preguntas abiertas

- ¿Cuál es el catálogo cerrado de nombres de estados por los que transita formalmente un pedido?

## Historial

- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-12 y RF-13.
