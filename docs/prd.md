---
documento: prd
proyecto: NevaraFresh · App de Domicilios
version: 0.1.0
fecha: 2026-11-06
estado: borrador
autores: [Equipo NevaraFresh]
---

# PRD · NevaraFresh · App de Domicilios

## Problema

NevaraFresh presenta un 12% de categorías de alta rotación con quiebres de inventario recurrentes varias veces por semana en las tiendas de mayor tráfico, y carece de una vista unificada del inventario entre tiendas y canales. Se tiene el supuesto (*por confirmar*) de que esta situación afecta a los clientes en las 5 ciudades de Colombia donde opera la cadena (85 tiendas), quienes compran a domicilio a través de la app propia (que representa el 22% de las ventas) y podrían no encontrar disponibles los productos frescos perecederos que desean adquirir.

## Usuarios

- **Cliente comprador registrado**: Persona que ingresa con su cuenta para consultar el catálogo de productos frescos (frutas, verduras, cárnicos, panadería), armar un carrito de compras, definir su dirección de entrega, confirmar el pedido y consultar el estado de sus órdenes realizadas. *(Supuesto por confirmar: no hay modo invitado)*.

## Objetivos

- **O-01** Mantener o superar el 22% de participación de la app en las ventas totales de NevaraFresh. *Se cumple si* las ventas por la app representan al menos el 22% de las ventas totales.
- **O-02** Facilitar que el cliente complete el flujo de compra desde el catálogo hasta la confirmación del pedido sin errores. *Se cumple si* la tasa de pedidos confirmados sobre carritos iniciados alcanza la meta establecida *(meta numérica por definir, ver Preguntas abiertas)*.
- **O-03** Reducir los pedidos cancelados o incompletos por productos sin disponibilidad. *Se cumple si* el porcentaje de pedidos afectados por quiebres disminuye *(meta numérica por definir, ver Preguntas abiertas)*.
- **O-04** Que el cliente pueda consultar el estado de cada pedido que hizo. *Se cumple si* todo pedido confirmado aparece en su historial con un estado *(la app no realiza seguimiento de la logística ni entrega física)*.

## Alcance

### Incluye

- Ingreso de clientes con cuenta existente.
- Catálogo de productos frescos organizado por categorías.
- Detalle de información y presentación de cada producto.
- Carrito de compras con gestión de cantidades y cálculo de subtotales.
- Selección o registro de dirección para entrega a domicilio.
- Revisión y confirmación del pedido.
- Historial de pedidos con visualización de su estado.
- Perfil básico del cliente.

### No incluye

- Sistemas internos de NevaraFresh (gestión central de inventarios, compras, operación logística y administración de proveedores).
- Aplicación o interfaz independiente para repartidores y conductores.
- Pronóstico de demanda, reposición o analítica operativa de tiendas.
- Seguimiento en mapa en tiempo real o ubicación en tiempo real de personas y repartidores.
- Pasarelas de pago reales o procesamiento transaccional financiero en línea (no se asume ninguna pasarela real en esta versión).
- Cupones o códigos de descuento promocionales.
- Módulo de chat o soporte al cliente.
- Calificaciones y comentarios o reseñas de productos.

## Restricciones

- **Plazo de entrega:** 9 de noviembre de 2026.
- **Equipo:** 2 personas.
- **Plataforma:** Exclusiva para dispositivos móviles (celulares) desarrollada con Flutter. La web no es prioridad.
- **Tratamiento de datos:** Los datos de los clientes (nombre, dirección, pedidos) son personales y se tratan bajo principios de privacidad de datos; no se asumen reglas adicionales no definidas en el caso.
- **Límites de dominio:** La app es exclusivamente para clientes finales; no cubre procesos ni sistemas internos de NevaraFresh.

## Preguntas abiertas

- ¿Qué es lo que más molesta o frustra a los clientes en la actualidad al comprar a domicilio?
- ¿Cuál es la frecuencia de compra o recurrencia esperada de los clientes en la app?
- ¿Se habilitará a futuro una opción de compra para usuarios invitados (sin registro previo)?
- ¿Cuál es la meta numérica para la tasa de pedidos confirmados sobre carritos iniciados (`O-02`)?
- ¿Cuál es la meta numérica de reducción en el porcentaje de pedidos afectados por quiebres de inventario (`O-03`)?
- ¿Cómo se gestionará la confirmación del pago en el checkout (ej. pago contra entrega o simulación)?
- ¿Cuál es el impacto real confirmado de los quiebres de inventario en los clientes de la app de domicilios?

## Historial

- 0.1.0 · 2026-11-06 · Primera versión (borrador).
