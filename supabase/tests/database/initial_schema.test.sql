begin;

create extension if not exists pgtap with schema extensions;
set local search_path = public, extensions;

select plan(31);

select has_table('public', 'profiles', 'profiles table exists');
select has_table('public', 'customers', 'customers table exists');
select has_table('public', 'vehicles', 'vehicles table exists');
select has_table('public', 'services', 'services table exists');
select has_table('public', 'workshop_settings', 'workshop settings table exists');
select has_table('public', 'operating_hours', 'operating hours table exists');
select has_table('public', 'workshop_holidays', 'workshop holidays table exists');

select has_fk(
  'public',
  'profiles',
  'profiles_auth_user_id_fkey',
  'profile identity references Supabase Auth'
);
select has_fk(
  'public',
  'customers',
  'customers_profile_customer_role_fkey',
  'customer account link references a customer-role profile'
);
select has_fk(
  'public',
  'vehicles',
  'vehicles_customer_id_fkey',
  'vehicle references its customer'
);
select has_index(
  'public',
  'vehicles',
  'vehicles_license_plate_normalized_key',
  'normalized license plate is unique'
);

insert into auth.users (
  id,
  aud,
  role,
  email,
  encrypted_password,
  email_confirmed_at,
  raw_app_meta_data,
  raw_user_meta_data
)
values
  (
    '50000000-0000-4000-8000-000000000001',
    'authenticated',
    'authenticated',
    'schema-admin@example.invalid',
    '',
    now(),
    '{}'::jsonb,
    '{}'::jsonb
  ),
  (
    '50000000-0000-4000-8000-000000000002',
    'authenticated',
    'authenticated',
    'schema-customer@example.invalid',
    '',
    now(),
    '{}'::jsonb,
    '{}'::jsonb
  );

insert into public.profiles (id, full_name, role)
values
  (
    '50000000-0000-4000-8000-000000000001',
    'Schema test admin',
    'admin'
  ),
  (
    '50000000-0000-4000-8000-000000000002',
    'Schema test customer',
    'customer'
  );

insert into public.customers (
  id,
  profile_id,
  customer_name,
  phone_display
)
values (
  '60000000-0000-4000-8000-000000000001',
  '50000000-0000-4000-8000-000000000002',
  'Linked schema test customer',
  '0812-3456-7891'
);

select throws_ok(
  $$insert into public.customers (
      profile_id, customer_name, phone_display
    ) values (
      '50000000-0000-4000-8000-000000000001',
      'Invalid linked profile',
      '0812-3456-7892'
    )$$,
  '23503',
  null,
  'customer cannot link to a non-customer role'
);
select throws_ok(
  $$update public.profiles
    set role = 'admin'
    where id = '50000000-0000-4000-8000-000000000002'$$,
  '23503',
  null,
  'linked customer profile cannot change to another role'
);
select throws_ok(
  $$delete from auth.users
    where id = '50000000-0000-4000-8000-000000000002'$$,
  '23503',
  null,
  'linked customer account cannot be deleted without unlinking its record'
);

select ok(
  (select relrowsecurity from pg_class where oid = 'public.profiles'::regclass),
  'RLS is enabled on profiles'
);
select ok(
  (select relrowsecurity from pg_class where oid = 'public.customers'::regclass),
  'RLS is enabled on customers'
);
select ok(
  (select relrowsecurity from pg_class where oid = 'public.vehicles'::regclass),
  'RLS is enabled on vehicles'
);
select ok(
  (select relrowsecurity from pg_class where oid = 'public.services'::regclass),
  'RLS is enabled on services'
);
select ok(
  (
    select relrowsecurity
    from pg_class
    where oid = 'public.workshop_settings'::regclass
  ),
  'RLS is enabled on workshop settings'
);
select ok(
  (
    select relrowsecurity
    from pg_class
    where oid = 'public.operating_hours'::regclass
  ),
  'RLS is enabled on operating hours'
);
select ok(
  (
    select relrowsecurity
    from pg_class
    where oid = 'public.workshop_holidays'::regclass
  ),
  'RLS is enabled on workshop holidays'
);

select is(
  (
    select numeric_precision
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'services'
      and column_name = 'price'
  ),
  14::smallint,
  'service prices use numeric precision 14'
);
select is(
  (
    select numeric_scale
    from information_schema.columns
    where table_schema = 'public'
      and table_name = 'services'
      and column_name = 'price'
  ),
  2::smallint,
  'service prices use two decimal places'
);

select throws_ok(
  $$insert into public.services (name, price, estimated_duration_minutes)
    values ('Test negative price', -1, 30)$$,
  '23514',
  null,
  'negative service price is rejected'
);
select throws_ok(
  $$insert into public.services (name, price, estimated_duration_minutes)
    values ('Test zero duration', 1000, 0)$$,
  '23514',
  null,
  'zero service duration is rejected'
);

insert into public.customers (
  id,
  customer_name,
  phone_display
)
values (
  '30000000-0000-4000-8000-000000000001',
  'Schema test customer',
  '0812-3456-7890'
);

insert into public.vehicles (
  id,
  customer_id,
  vehicle_type,
  brand,
  model,
  license_plate
)
values (
  '40000000-0000-4000-8000-000000000001',
  '30000000-0000-4000-8000-000000000001',
  'car',
  'Test',
  'Vehicle',
  'B 1234 TST'
);

select throws_ok(
  $$insert into public.vehicles (
      customer_id, vehicle_type, brand, model, license_plate
    ) values (
      '30000000-0000-4000-8000-000000000001',
      'car',
      'Test',
      'Duplicate',
      'B-1234 TST'
    )$$,
  '23505',
  null,
  'license plate uniqueness ignores spaces and punctuation'
);
select throws_ok(
  $$insert into public.vehicles (
      customer_id, vehicle_type, brand, model, license_plate
    ) values (
      '30000000-0000-4000-8000-000000000001',
      'truck',
      'Test',
      'Vehicle',
      'B 9999 TST'
    )$$,
  '23514',
  null,
  'unsupported vehicle type is rejected'
);
select throws_ok(
  $$insert into public.vehicles (
      customer_id, vehicle_type, brand, model, license_plate
    ) values (
      '30000000-0000-4000-8000-000000000099',
      'car',
      'Test',
      'Orphan',
      'B 9998 TST'
    )$$,
  '23503',
  null,
  'vehicle with unknown customer is rejected'
);
select throws_ok(
  $$insert into public.operating_hours (
      day_of_week, is_closed, opens_at, closes_at
    ) values (7, false, '08:00', '17:00')$$,
  '23514',
  null,
  'weekday outside Sunday-to-Saturday range is rejected'
);
select throws_ok(
  $$insert into public.operating_hours (
      day_of_week, is_closed, opens_at, closes_at
    ) values (1, false, '17:00', '08:00')$$,
  '23514',
  null,
  'closing time before opening time is rejected'
);
select throws_ok(
  $$insert into public.workshop_settings (
      id,
      workshop_name,
      booking_slot_duration_minutes,
      booking_capacity_per_slot,
      invoice_prefix
    ) values (false, 'Second workshop', 60, 1, 'TEST')$$,
  '23514',
  null,
  'workshop settings cannot create a second location row'
);

select * from finish();
rollback;
