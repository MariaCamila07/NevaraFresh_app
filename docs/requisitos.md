---
documento: requisitos
proyecto: NevaraFresh · App de Domicilios
version: 0.2.0
fecha: 2026-11-30
estado: borrador
basado_en: prd 0.1.0
---

# Requisitos · NevaraFresh · App de Domicilios

## Funcionales

### O-01 · Mantener o superar el 22% de participación de la app en las ventas totales de NevaraFresh

- **RF-01** El sistema debe permitir que el cliente comprador ingrese con las credenciales de su cuenta registrada. (O-01) *Debe*
- **RF-02** El sistema debe permitir que el cliente comprador consulte su información básica de perfil. (O-01) *Debe*
- **RF-14** El sistema debe permitir que el cliente comprador se registre creando una cuenta con correo electrónico y contraseña. (O-01) *Debe*
- **RF-15** El sistema debe permitir que el cliente comprador cierre la sesión activa de su cuenta. (O-01) *Debe*
- **RF-16** El sistema debe permitir que el cliente comprador cambie su foto de perfil y la conserve en el almacenamiento de imágenes. (O-01) *Debe*

### O-02 · Facilitar que el cliente complete el flujo de compra desde el catálogo hasta la confirmación del pedido sin errores

- **RF-03** El sistema debe permitir que el cliente comprador explore el catálogo de productos frescos organizados por categorías. (O-02) *Debe*
- **RF-04** El sistema debe permitir que el cliente comprador consulte el detalle de un producto fresco, incluyendo precio y presentación. (O-02) *Debe*
- **RF-05** El sistema debe permitir que el cliente comprador agregue productos frescos disponibles al carrito de compras y modifique sus cantidades. (O-02) *Debe*
- **RF-06** El sistema debe permitir que el cliente comprador visualice el subtotal acumulado y el valor total a pagar en el carrito. (O-02) *Debe*
- **RF-07** El sistema debe permitir que el cliente comprador guarde múltiples direcciones de entrega y seleccione una para cada pedido. (O-02) *Debe*
- **RF-08** El sistema debe permitir que el cliente comprador revise el resumen de su compra antes de confirmar el pedido. (O-02) *Debe*
- **RF-09** El sistema debe permitir que el cliente comprador confirme la creación de su pedido. (O-02) *Debe*
- **RF-17** El sistema debe permitir que el cliente comprador elimine una dirección de entrega guardada. (O-02) *Debe*

### O-03 · Reducir los pedidos cancelados o incompletos por productos sin disponibilidad

- **RF-10** El sistema debe permitir que el cliente comprador visualice un distintivo de "Agotado" en los productos frescos que no cuenten con disponibilidad de stock. (O-03) *Debe*
- **RF-11** El sistema debe impedir que el cliente comprador agregue al carrito productos que tengan el distintivo de agotado manteniendo deshabilitada la acción de compra. (O-03) *Debe*

### O-04 · Que el cliente pueda consultar el estado de cada pedido que hizo

- **RF-12** El sistema debe permitir que el cliente comprador consulte el historial de los pedidos que ha realizado. (O-04) *Debe*
- **RF-13** El sistema debe permitir que el cliente comprador visualice el estado actual de cada pedido de su historial. (O-04) *Debe*

## No funcionales

- **RNF-01** El sistema debe ejecutarse de forma operativa en dispositivos móviles con sistemas operativos Android (versión 10 o superior) e iOS (versión 14 o superior). (O-01) *Debe*
- **RNF-02** El catálogo de productos debe mostrarse en menos de 2 segundos al cambiar de categoría bajo una conexión de red de al menos 5 Mbps. (O-02) *Debería*
- **RNF-03** El flujo de compra desde el carrito hasta la confirmación del pedido no debe requerir más de 3 interacciones o pasos principales consecutivos. (O-02) *Debería*
- **RNF-04** Todas las solicitudes de red que transmitan datos de cuentas de clientes, direcciones o pedidos deben utilizar canales seguros HTTPS con TLS 1.2 o superior. (O-01) *Debe*
- **RNF-05** Todo pedido confirmado debe aparecer listado en el historial de pedidos del cliente en menos de 5 segundos tras su confirmación. (O-04) *Debe*

## Preguntas abiertas

- ¿Cuál es la lista definitiva de estados por los que transita un pedido en el historial (ej. recibido, en preparación, despachado, entregado, cancelado)?
- ¿Cuál será el mecanismo formal para registrar la confirmación del pedido en el checkout sin pasarela de pago real (ej. confirmación directa con método simulado como "Pago contra entrega")?

## Historial

- 0.2.0 · 2026-11-30 · Se agregan RF-14 (registro), RF-15 (cierre de sesión), RF-16 (foto de perfil) y RF-17 (eliminar dirección), citando el objetivo del PRD en cada requisito.
- 0.1.0 · 2026-11-06 · Primera versión (borrador) basada en PRD 0.1.0.
