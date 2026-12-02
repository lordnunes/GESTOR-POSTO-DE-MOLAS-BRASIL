-- Esquema inicial sugerido para Supabase (PostgreSQL).
-- Execute somente depois de criar seu projeto Supabase e revisar as permissões.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  role text not null default 'funcionario' check (role in ('admin','recepcao','mecanico','financeiro')),
  created_at timestamptz not null default now()
);
create table if not exists public.clients (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  phone text,
  created_at timestamptz not null default now()
);
create table if not exists public.vehicles (
  id uuid primary key default gen_random_uuid(),
  client_id uuid references public.clients(id),
  plate text not null,
  model text not null,
  driver text,
  mileage bigint,
  entry_at timestamptz not null default now(),
  exit_at timestamptz,
  problem text,
  notes text,
  status text not null default 'Aguardando',
  created_by uuid references auth.users(id)
);
create table if not exists public.service_orders (
  id uuid primary key default gen_random_uuid(),
  vehicle_id uuid references public.vehicles(id) on delete cascade,
  description text not null,
  assigned_to uuid references public.profiles(id),
  amount numeric(12,2) not null default 0,
  status text not null default 'Aberta',
  notes text,
  created_at timestamptz not null default now()
);
create table if not exists public.transactions (
  id uuid primary key default gen_random_uuid(),
  type text not null check (type in ('Receita','Despesa')),
  category text not null,
  description text not null,
  amount numeric(12,2) not null check (amount > 0),
  transaction_date date not null default current_date,
  created_by uuid references auth.users(id),
  created_at timestamptz not null default now()
);
-- IMPORTANTE: antes de uso real, habilite RLS em todas as tabelas,
-- crie políticas por função/empresa e não exponha a chave service_role no navegador.
