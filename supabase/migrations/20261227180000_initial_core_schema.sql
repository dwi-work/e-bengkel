create type public.app_role as enum (
  'owner',
  'admin',
  'technician',
  'customer'
);

create table public.profiles (
  id uuid primary key,
  full_name text not null,
  phone_display text,
  phone_normalized text generated always as (
    case
      when phone_display is null then null
      else regexp_replace(phone_display, '[^0-9]', '', 'g')
    end
  ) stored,
  role public.app_role not null default 'customer',
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint profiles_full_name_not_blank check (length(btrim(full_name)) > 0),
  constraint profiles_phone_normalized_not_empty check (
    phone_normalized is null or length(phone_normalized) > 0
  ),
  constraint profiles_id_role_key unique (id, role),
  constraint profiles_auth_user_id_fkey foreign key (id)
    references auth.users (id) on delete cascade
);

create table public.customers (
  id uuid primary key default gen_random_uuid(),
  profile_id uuid unique,
  profile_role public.app_role not null default 'customer',
  customer_name text not null,
  phone_display text not null,
  phone_normalized text generated always as (
    regexp_replace(phone_display, '[^0-9]', '', 'g')
  ) stored,
  email text,
  address text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint customers_name_not_blank check (length(btrim(customer_name)) > 0),
  constraint customers_phone_normalized_not_empty check (
    length(phone_normalized) > 0
  ),
  constraint customers_email_trimmed check (
    email is null or email = btrim(email)
  ),
  constraint customers_profile_role_customer check (
    profile_role = 'customer'
  ),
  constraint customers_profile_customer_role_fkey foreign key (
    profile_id,
    profile_role
  ) references public.profiles (id, role) on delete restrict
);

create table public.vehicles (
  id uuid primary key default gen_random_uuid(),
  customer_id uuid not null references public.customers (id) on delete restrict,
  vehicle_type text not null,
  brand text not null,
  model text not null,
  license_plate text not null,
  license_plate_normalized text generated always as (
    regexp_replace(upper(btrim(license_plate)), '[^A-Z0-9]', '', 'g')
  ) stored,
  model_year smallint,
  current_odometer_km integer not null default 0,
  color text,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint vehicles_type_allowed check (
    vehicle_type in ('car', 'motorcycle')
  ),
  constraint vehicles_brand_not_blank check (length(btrim(brand)) > 0),
  constraint vehicles_model_not_blank check (length(btrim(model)) > 0),
  constraint vehicles_license_plate_not_blank check (
    length(license_plate_normalized) > 0
  ),
  constraint vehicles_model_year_valid check (
    model_year is null or model_year > 0
  ),
  constraint vehicles_odometer_nonnegative check (current_odometer_km >= 0),
  constraint vehicles_license_plate_normalized_key unique (
    license_plate_normalized
  )
);

create table public.services (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  description text,
  price numeric(14, 2) not null,
  estimated_duration_minutes integer not null,
  is_active boolean not null default true,
  sort_order integer not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint services_name_not_blank check (length(btrim(name)) > 0),
  constraint services_price_nonnegative check (price >= 0),
  constraint services_duration_positive check (
    estimated_duration_minutes > 0
  ),
  constraint services_sort_order_nonnegative check (sort_order >= 0)
);

create table public.workshop_settings (
  id boolean primary key default true,
  workshop_name text not null,
  address text,
  phone_display text,
  email text,
  timezone text not null default 'Asia/Jakarta',
  currency_code text not null default 'IDR',
  booking_slot_duration_minutes integer not null,
  booking_capacity_per_slot integer not null,
  invoice_prefix text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint workshop_settings_singleton check (id),
  constraint workshop_settings_name_not_blank check (
    length(btrim(workshop_name)) > 0
  ),
  constraint workshop_settings_timezone_fixed check (
    timezone = 'Asia/Jakarta'
  ),
  constraint workshop_settings_currency_fixed check (currency_code = 'IDR'),
  constraint workshop_settings_slot_duration_positive check (
    booking_slot_duration_minutes > 0
  ),
  constraint workshop_settings_capacity_positive check (
    booking_capacity_per_slot > 0
  ),
  constraint workshop_settings_invoice_prefix_not_blank check (
    length(btrim(invoice_prefix)) > 0
  )
);

create table public.operating_hours (
  day_of_week smallint primary key,
  is_closed boolean not null default false,
  opens_at time,
  closes_at time,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint operating_hours_day_valid check (day_of_week between 0 and 6),
  constraint operating_hours_schedule_valid check (
    (is_closed and opens_at is null and closes_at is null)
    or (
      not is_closed
      and opens_at is not null
      and closes_at is not null
      and opens_at < closes_at
    )
  )
);

create table public.workshop_holidays (
  holiday_date date primary key,
  reason text not null,
  created_at timestamptz not null default now(),
  constraint workshop_holidays_reason_not_blank check (
    length(btrim(reason)) > 0
  )
);

create index profiles_role_active_idx on public.profiles (role, is_active);
create index customers_phone_normalized_idx on public.customers (
  phone_normalized
);
create index vehicles_customer_id_idx on public.vehicles (customer_id);
create index services_active_sort_order_idx on public.services (
  is_active,
  sort_order,
  name
);

create function public.set_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := pg_catalog.now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create trigger customers_set_updated_at
before update on public.customers
for each row execute function public.set_updated_at();

create trigger vehicles_set_updated_at
before update on public.vehicles
for each row execute function public.set_updated_at();

create trigger services_set_updated_at
before update on public.services
for each row execute function public.set_updated_at();

create trigger workshop_settings_set_updated_at
before update on public.workshop_settings
for each row execute function public.set_updated_at();

create trigger operating_hours_set_updated_at
before update on public.operating_hours
for each row execute function public.set_updated_at();

alter table public.profiles enable row level security;
alter table public.customers enable row level security;
alter table public.vehicles enable row level security;
alter table public.services enable row level security;
alter table public.workshop_settings enable row level security;
alter table public.operating_hours enable row level security;
alter table public.workshop_holidays enable row level security;
