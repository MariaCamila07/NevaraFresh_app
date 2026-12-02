---
id: F-07
titulo: Resumen y confirmación de pedido
version: 0.2.0
fecha: 2026-11-06
estado: implementada
autores: [Equipo NevaraFresh]
requisitos: [RF-08, RF-09, RF-11]
depende_de: [F-05, F-06]
---

# F-07 · Resumen y confirmación de pedido

## Objetivo

Permite que el cliente revise el resumen completo de su compra antes de confirmarla, validando que no existan artículos agotados, y formalice la creación del pedido.

## Flujo principal

1. El cliente procede desde la selección de dirección de entrega hacia la pantalla de revisión del pedido.
2. El sistema presenta el resumen consolidado: listado de productos, cantidades, precios unitarios, subtotales, total general a pagar y la dirección de entrega seleccionada.
3. El sistema comprueba que todos los artículos incluidos continúen disponibles y no cuenten con distintivo de agotado.
4. El cliente verifica la información y presiona la opción para confirmar el pedido.
5. El sistema procesa la orden, genera el identificador del pedido y muestra la pantalla de confirmación exitosa con los datos del pedido creado.
6. El carrito de compras se vacía tras la confirmación exitosa.

## Flujos alternos

- **A1 · Producto agotado al momento de confirmar:** Si durante la revisión o confirmación un producto pasa a tener quiebre de stock (distintivo de agotado), el sistema bloquea la acción de confirmación, resalta el artículo agotado, notifica al cliente que no puede continuar con productos agotados y permite regresar al carrito de compras para retirarlo (según RF-11 y F-05).
- **A2 · Sin dirección de entrega seleccionada:** Si no se ha elegido una dirección de entrega, el sistema bloquea la confirmación e instruye al cliente a seleccionar o registrar una dirección.

## Reglas

- El cliente debe revisar el resumen consolidado antes de confirmar el pedido.
- No se permite confirmar un pedido si uno o más productos presentes en el resumen cuentan con el distintivo de agotado (RF-11).
- La orden debe contar con al menos un artículo y una dirección de entrega válida asignada.
- Una vez confirmado, el pedido adquiere su estado inicial y queda asociado al cliente autenticado.

## Estados

- **Cargando:** Indicador visual de procesamiento mientras se valida la orden y se registra el pedido; las acciones se deshabilitan para evitar envíos duplicados.
- **Vacío:** Si se intenta acceder al resumen sin artículos en el carrito, el sistema redirige al carrito vacío.
- **Error:** Mensaje visible si ocurre una falla al registrar el pedido, manteniendo visible el resumen para que el cliente pueda reintentar sin perder sus datos.

## Datos

- Resumen: lista de artículos (nombre, presentación, cantidad, subtotal), monto total a pagar y dirección de entrega.
- Pedido confirmado: identificador o código de pedido, fecha y estado inicial asignado.

## Criterios de aceptación

- **CA-1** Dado un carrito con productos disponibles y una dirección elegida, cuando el cliente abre la revisión, entonces observa el resumen detallado con los productos, cantidades, subtotales, total y dirección de entrega.
- **CA-2** Dado un resumen válido con productos disponibles, cuando el cliente presiona confirmar el pedido, entonces el pedido se registra exitosamente, se muestra la pantalla de confirmación con el código del pedido y el carrito queda vacío.
- **CA-3** Dado un pedido en resumen que contiene uno o más productos con distintivo de agotado, cuando el cliente intenta confirmar, entonces el sistema impide la confirmación, muestra una alerta identificando los productos agotados e indica regresar al carrito para retirarlos.
- **CA-4** Dado un fallo de comunicación al momento de confirmar, cuando el cliente presiona la opción de confirmación, entonces ve un mensaje de error y no se genera una orden duplicada.

## Fuera de alcance

- Procesamiento transaccional mediante pasarelas de pago bancarias o electrónicas en línea (se asume confirmación operativa/simulada).
- Programación de franjas horarias específicas para el reparto.

## Preguntas abiertas

- ¿Cuál será el rótulo del método de pago informado al usuario en el resumen (ejemplo: "Pago contra entrega")?

## Historial

- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en RF-08, RF-09 y RF-11.
- 0.2.0 · 2026-11-06 · Reemplazo de redacción ambigua en regla de productos agotados y alineación con F-05 para permitir regresar al carrito a retirar artículos en quiebre de stock.
