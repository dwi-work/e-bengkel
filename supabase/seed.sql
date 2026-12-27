-- Fictional local/demo fixtures only. Never run this file against production.

insert into public.workshop_settings (
  id,
  workshop_name,
  address,
  phone_display,
  email,
  booking_slot_duration_minutes,
  booking_capacity_per_slot,
  invoice_prefix
)
values (
  true,
  'Bengkel Demo Nusantara',
  'Jl. Contoh No. 10, Jakarta',
  '021-5550-0100',
  'demo@example.invalid',
  60,
  3,
  'DEMO'
)
on conflict (id) do update
set workshop_name = excluded.workshop_name,
    address = excluded.address,
    phone_display = excluded.phone_display,
    email = excluded.email,
    booking_slot_duration_minutes = excluded.booking_slot_duration_minutes,
    booking_capacity_per_slot = excluded.booking_capacity_per_slot,
    invoice_prefix = excluded.invoice_prefix;

insert into public.operating_hours (
  day_of_week,
  is_closed,
  opens_at,
  closes_at
)
values
  (0, true, null, null),
  (1, false, '08:00', '17:00'),
  (2, false, '08:00', '17:00'),
  (3, false, '08:00', '17:00'),
  (4, false, '08:00', '17:00'),
  (5, false, '08:00', '17:00'),
  (6, false, '08:00', '15:00')
on conflict (day_of_week) do update
set is_closed = excluded.is_closed,
    opens_at = excluded.opens_at,
    closes_at = excluded.closes_at;

insert into public.services (
  name,
  description,
  price,
  estimated_duration_minutes,
  sort_order
)
values
  ('Ganti Oli Mesin', 'Paket contoh untuk data demo.', 150000.00, 45, 1),
  ('Servis Berkala Ringan', 'Paket contoh untuk data demo.', 250000.00, 90, 2),
  ('Pemeriksaan Rem', 'Paket contoh untuk data demo.', 100000.00, 60, 3)
on conflict (name) do update
set description = excluded.description,
    price = excluded.price,
    estimated_duration_minutes = excluded.estimated_duration_minutes,
    sort_order = excluded.sort_order;

insert into public.customers (
  id,
  customer_name,
  phone_display,
  email,
  address
)
values
  (
    '10000000-0000-4000-8000-000000000001',
    'Pelanggan Demo Satu',
    '0812-0000-0001',
    'pelanggan1@example.invalid',
    'Jl. Contoh No. 1, Jakarta'
  ),
  (
    '10000000-0000-4000-8000-000000000002',
    'Pelanggan Demo Dua',
    '0812-0000-0002',
    'pelanggan2@example.invalid',
    'Jl. Contoh No. 2, Jakarta'
  )
on conflict (id) do update
set customer_name = excluded.customer_name,
    phone_display = excluded.phone_display,
    email = excluded.email,
    address = excluded.address;

insert into public.vehicles (
  id,
  customer_id,
  vehicle_type,
  brand,
  model,
  license_plate,
  model_year,
  current_odometer_km,
  color
)
values
  (
    '20000000-0000-4000-8000-000000000001',
    '10000000-0000-4000-8000-000000000001',
    'car',
    'Toyota',
    'Avanza',
    'B 1234 DEM',
    2022,
    32000,
    'Putih'
  ),
  (
    '20000000-0000-4000-8000-000000000002',
    '10000000-0000-4000-8000-000000000002',
    'motorcycle',
    'Honda',
    'Vario',
    'B 5678 DEM',
    2023,
    8500,
    'Hitam'
  )
on conflict (id) do update
set customer_id = excluded.customer_id,
    vehicle_type = excluded.vehicle_type,
    brand = excluded.brand,
    model = excluded.model,
    license_plate = excluded.license_plate,
    model_year = excluded.model_year,
    current_odometer_km = excluded.current_odometer_km,
    color = excluded.color;
