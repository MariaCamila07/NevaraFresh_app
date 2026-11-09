# NevaraFresh — Prototipo navegable (Flutter)

App móvil de domicilios para clientes. Funciona con **datos simulados en memoria**
(`lib/data/datos_simulados.dart`) que siguen el **MER v2** (`docs/mer_nevarafresh_v2.png`).

## Cómo correrla
```
flutter pub get
flutter run -d chrome
```
Usuario de prueba (ya escrito en la pantalla de entrada): `camila@correo.com` / `123456`.
También se puede **Crear cuenta** (cliente nuevo, sin direcciones ni pedidos).

## Estructura
- `lib/models/` una clase por tabla del MER (+ `argumentos.dart` con lo que viaja entre pantallas).
- `lib/components/` widgets reutilizables, cada uno una sola vez (se ven en `/galeria`).
- `lib/pages/` Inicio, Pedidos y Perfil: solo muestran y reportan con callbacks.
- `lib/screens/` pantallas con Scaffold. `HomeScreen` es la anfitriona y guarda todo el estado.
- `lib/core/` tema, formato y cálculos (total del carrito, estados del pedido).

## Rutas
`/` entrar · `/registro` · `/home` (pestañas Inicio / Pedidos / Perfil) · `/producto` ·
`/carrito` · `/direcciones` · `/agregar-direccion` · `/confirmado` · `/pedido` · `/galeria`

## Guion para el video (≈1:45)
1. Entrar → Inicio: banner del festivo en Cali, "Rescate de frescos", etiquetas "Llegó hoy" / "Quedan pocas".
2. Filtrar por categoría → abrir **Aguacate** (agotado) → **Avísame**.
3. Abrir **Fresa** → cantidad 2 → Agregar → carrito (arriba a la derecha).
4. Carrito: cambiar cantidad, quitar un ítem, **Elegir o agregar dirección** (agregar una nueva) → Confirmar.
5. Pedido confirmado → Mis pedidos: pedido en curso, **aceptar el sustituto** (el total cambia) → abrir detalle.
6. Perfil: direcciones, avisos activos, Galería de componentes, Cerrar sesión.
