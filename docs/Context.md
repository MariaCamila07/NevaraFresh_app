# NevaraFresh — Aplicación de domicilios

## Qué es

NevaraFresh es un proyecto de comercialización y distribución de productos frescos. Esta aplicación es **exclusivamente la app móvil de domicilios para clientes**: desde ella el cliente explora el catálogo, consulta los detalles de cada producto, arma su carrito, elige la dirección de entrega, confirma su pedido y sigue su estado.

## Problema y propuesta de valor

La app no se limita a vender: también ataca tres problemas del negocio de frescos que identifica el estudio de referencia del proyecto.

| Problema | Dato | Cómo responde la app |
|---|---|---|
| La frescura es la principal ventaja frente a la competencia, pero el cliente no la ve | — | Etiqueta **“🌿 Llegó hoy”** con la hora de llegada, en la tarjeta y en el detalle del producto. |
| Quiebres de inventario | Afectan al **12 %** de las categorías de alta rotación | Etiquetas **“Quedan pocas unidades”** y **“Agotado”**, botón **“Avísame”** para que el cliente reciba un aviso cuando el producto vuelva y **sustituto sugerido** cuando algo falta en un pedido en preparación. |
| Merma | Creció **18 %** | Sección **“Rescate de frescos”**: productos a punto de vencer con descuento (por ejemplo: “Fresa, mejor consumir hoy, −30 %”). |
| Demanda que cambia con fechas y eventos locales | — | **Banner de festivo o promoción regional**, filtrado por la ciudad del cliente. |

## Plataforma

- App **móvil** (Android e iOS) desarrollada con **Flutter** y **Dart**.
- Ciudad de referencia para los datos de ejemplo: **Cali**.

## Recorrido principal del cliente

1. **Entrar** o **crear cuenta**.
2. **Inicio / catálogo**: promoción regional, categorías, rescate de frescos y productos.
3. **Detalle de producto**, incluida la variante de producto agotado con “Avísame”.
4. **Carrito**: cantidades, dirección de entrega y total.
5. **Elegir o agregar dirección** de entrega.
6. **Pedido confirmado**.
7. **Mis pedidos**: pedido en curso con sus pasos, aviso de sustitución e historial.
8. **Detalle de pedido**: productos, cantidades, precios unitarios y subtotales.
9. **Perfil**: datos del cliente, direcciones y cerrar sesión.

La navegación inferior tiene tres pestañas: **Inicio**, **Pedidos** y **Perfil**. Cada pantalla con datos remotos contempla además sus estados de **cargando**, **vacío** y **error**.

## Modelo de datos

El modelo de datos válido para esta app es el **MER v2**:

- Código: [`docs/mer_nevarafresh_v2.mmd`](mer_nevarafresh_v2.mmd) (Mermaid)
- Imagen: [`docs/mer_nevarafresh_v2.png`](mer_nevarafresh_v2.png)

Entidades: `CLIENTES`, `CATEGORIAS`, `PRODUCTOS`, `DIRECCIONES`, `ITEMS_CARRITO`, `PEDIDOS`, `DETALLE_PEDIDO`, `AVISOS_DISPONIBILIDAD` y `PROMOCIONES`.

Valores fijos:
- `PEDIDOS.estado`: Recibido → Preparando → En camino → Entregado.
- `DETALLE_PEDIDO.estado_sustitucion`: Pendiente / Aceptada / Rechazada (vacío si no hay sustitución).

Toda la información que muestre una pantalla debe salir de un atributo de este modelo o calcularse a partir de él. Si una pantalla necesita un dato nuevo, primero se agrega al MER.

## Qué no incluye

- Sistemas internos de administración, inventario, logística o proveedores. La app **muestra** el stock y la fecha de llegada, pero no los gestiona.
- Una app para repartidores.
- La red operativa entre tiendas (publicaciones, mensajes y seguidores entre el personal). Es otro componente del proyecto y no forma parte de esta app.

## Reglas de negocio

**Definidas:**
- El total del carrito es la suma de cantidad × precio de cada ítem.
- `DETALLE_PEDIDO.precio_unitario` guarda el precio al momento de la compra, que puede ser distinto del precio actual del producto.
- Las promociones solo se muestran si su `ciudad` coincide con la ciudad de la dirección del cliente y la fecha actual está entre `fecha_inicio` y `fecha_fin`.
- “🌿 Llegó hoy” aparece solo si `fecha_llegada` es del día actual.

**Propuestas (pendientes de confirmar con el equipo):**
- “Quedan pocas unidades” cuando `stock` ≤ 5; “Agotado” cuando `stock` = 0.
- Precio de rescate = `precio` × (1 − `descuento_rescate` / 100).
- El sustituto sugerido es un producto de la misma categoría con stock disponible. Si el cliente lo acepta, el `precio_unitario` del renglón cambia al del sustituto y se recalcula `PEDIDOS.total`.

**Por definir:**
- Pagos, costo y tiempos de envío, autenticación real e integraciones externas. Mientras no se definan, se simulan con datos de ejemplo y no se muestran en la interfaz.

## Organización del proyecto

- Separación clara entre pantallas (`lib/screens/`), componentes reutilizables (`lib/components/`), modelos de datos y lógica.
- Cada componente que se repite entre pantallas vive en `lib/components/` y aparece una sola vez en la pantalla **Galería de componentes** (`/galeria`).
- La documentación del modelo de datos (`docs/`) se mantiene separada de la implementación visual.

## Estado del proyecto

En desarrollo. El alcance, el recorrido y el modelo de datos de este documento son la base vigente; las reglas marcadas como propuestas pueden cambiar cuando el equipo las confirme.
