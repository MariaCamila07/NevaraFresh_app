create table public.clientes (
  id uuid primary key references auth.users(id) on delete cascade,
  nombre text not null,
  correo text not null unique,
  foto_url text
);

create table public.direcciones (
  id uuid primary key default gen_random_uuid(),
  cliente_id uuid not null references public.clientes(id) on delete cascade,
  direccion text not null,
  ciudad text not null
);

create table public.categorias (
  id uuid primary key default gen_random_uuid(),
  nombre text not null,
  emoji text
);

create table public.productos (
  id uuid primary key default gen_random_uuid(),
  categoria_id uuid not null references public.categorias(id),
  nombre text not null,
  presentacion text not null,
  descripcion text,
  precio numeric(10,2) not null check (precio >= 0),
  imagen text,
  stock int not null default 0 check (stock >= 0),
  fecha_llegada timestamptz,
  descuento_rescate int check (descuento_rescate between 0 and 100)
);

create table public.promociones (
  id uuid primary key default gen_random_uuid(),
  categoria_id uuid not null references public.categorias(id),
  titulo text not null,
  subtitulo text,
  ciudad text,
  imagen text,
  fecha_inicio timestamptz,
  fecha_fin timestamptz
);

create table public.pedidos (
  id int generated always as identity primary key,
  cliente_id uuid not null references public.clientes(id),
  direccion_id uuid not null references public.direcciones(id),
  fecha timestamptz not null default now(),
  estado text not null default 'Recibido'
    check (estado in ('Recibido','Preparando','En camino','Entregado')),
  total numeric(10,2) not null default 0
);

create table public.detalle_pedido (
  id uuid primary key default gen_random_uuid(),
  pedido_id int not null references public.pedidos(id) on delete cascade,
  producto_id uuid not null references public.productos(id),
  cantidad int not null check (cantidad > 0),
  precio_unitario numeric(10,2) not null,
  subtotal numeric(10,2) not null,
  sustituto_id uuid references public.productos(id),
  estado_sustitucion text
    check (estado_sustitucion in ('Pendiente','Aceptada','Rechazada'))
);

create table public.items_carrito (
  id uuid primary key default gen_random_uuid(),
  cliente_id uuid not null references public.clientes(id) on delete cascade,
  producto_id uuid not null references public.productos(id),
  cantidad int not null check (cantidad > 0),
  unique (cliente_id, producto_id)
);

create table public.avisos_disponibilidad (
  id uuid primary key default gen_random_uuid(),
  cliente_id uuid not null references public.clientes(id) on delete cascade,
  producto_id uuid not null references public.productos(id),
  fecha_solicitud timestamptz not null default now()
);

grant select, insert, update, delete on
  public.clientes, public.direcciones, public.categorias, public.productos,
  public.promociones, public.pedidos, public.detalle_pedido,
  public.items_carrito, public.avisos_disponibilidad
to anon, authenticated;

insert into storage.buckets (id, name, public) values
  ('productos', 'productos', true),
  ('fotos_perfil', 'fotos_perfil', true)
on conflict (id) do nothing;

create policy "lectura publica de imagenes" on storage.objects
  for select using (bucket_id in ('productos', 'fotos_perfil'));
create policy "subir fotos de perfil" on storage.objects
  for insert to authenticated with check (bucket_id = 'fotos_perfil');
create policy "actualizar fotos de perfil" on storage.objects
  for update to authenticated using (bucket_id = 'fotos_perfil');

insert into public.categorias (nombre, emoji) values
  ('Frutas', '🍎'), ('Verduras', '🥦'), ('Cárnicos', '🥩'), ('Panadería', '🍞');

insert into public.productos (categoria_id, nombre, presentacion, descripcion, precio, stock)
select c.id, p.nombre, p.presentacion, p.descripcion, p.precio, p.stock
from (values
  ('Frutas', 'Manzana roja', '1 kg', 'Manzana roja fresca', 8900, 40),
  ('Frutas', 'Banano', '1 kg', 'Banano maduro', 4500, 60),
  ('Frutas', 'Fresa', '500 g', 'Fresa fresca', 9500, 0),
  ('Verduras', 'Tomate chonto', '1 kg', 'Tomate chonto fresco', 6200, 35),
  ('Verduras', 'Zanahoria', '1 kg', 'Zanahoria fresca', 3800, 50),
  ('Cárnicos', 'Pechuga de pollo', '1 kg', 'Pechuga fresca sin hueso', 16500, 20),
  ('Cárnicos', 'Carne molida de res', '500 g', 'Carne molida de res', 14000, 3),
  ('Panadería', 'Pan francés', '6 unidades', 'Pan francés recién horneado', 7200, 25)
) as p(categoria, nombre, presentacion, descripcion, precio, stock)
join public.categorias c on c.nombre = p.categoria;

update public.productos set imagen = case nombre
  when 'Manzana roja' then '🍎'
  when 'Banano' then '🍌'
  when 'Fresa' then '🍓'
  when 'Tomate chonto' then '🍅'
  when 'Zanahoria' then '🥕'
  when 'Pechuga de pollo' then '🍗'
  when 'Carne molida de res' then '🥩'
  when 'Pan francés' then '🥖'
end;