-- AFSTORE · Activar el acceso de administrador
-- Ejecuta este script en Supabase > SQL Editor DESPUÉS de crear la cuenta
-- con el correo afstore.central@gmail.com.
-- Solo este correo se añadirá a la lista de administradores.

create schema if not exists private;

create table if not exists private.admin_users (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

revoke all on schema private from public, anon, authenticated;
alter table private.admin_users enable row level security;
revoke all on table private.admin_users from public, anon, authenticated;

create or replace function public.is_current_user_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from private.admin_users
    where user_id = (select auth.uid())
  );
$$;

revoke all on function public.is_current_user_admin() from public, anon;
grant execute on function public.is_current_user_admin() to authenticated;

do $$
declare
  admin_id uuid;
begin
  select id
    into admin_id
  from auth.users
  where lower(email) = lower('afstore.central@gmail.com')
  limit 1;

  if admin_id is null then
    raise exception 'No existe una cuenta registrada con afstore.central@gmail.com. Regístrate primero con ese correo y vuelve a ejecutar este script.';
  end if;

  insert into private.admin_users (user_id)
  values (admin_id)
  on conflict (user_id) do nothing;
end;
$$;

-- Comprobación: debe devolver una fila con el correo y admin = true.
select u.email, true as admin
from private.admin_users a
join auth.users u on u.id = a.user_id
where lower(u.email) = lower('afstore.central@gmail.com');
