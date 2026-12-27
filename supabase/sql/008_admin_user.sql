-- ═══════════════════════════════════════════════
-- Migration 008: Create admin user
-- ═══════════════════════════════════════════════
-- Run 007_admin_enum.sql FIRST, then this one.
-- Set v_email and v_password below before running. Never commit real values.
-- ═══════════════════════════════════════════════

begin;

create extension if not exists pgcrypto with schema extensions;

do $$
declare
  v_email    text := 'CHANGE_ME';
  v_password text := 'CHANGE_ME';
  v_user_id uuid;
  v_exists  int;
begin
  if v_email = 'CHANGE_ME' or v_password = 'CHANGE_ME' then
    raise exception 'Set v_email and v_password before running this script';
  end if;

  select count(*) into v_exists
  from auth.users
  where email = v_email;

  if v_exists = 0 then
    v_user_id := gen_random_uuid();

    insert into auth.users (
      instance_id,       id,              aud,
      role,              email,           encrypted_password,
      email_confirmed_at, confirmation_sent_at,
      raw_app_meta_data, raw_user_meta_data,
      created_at,        updated_at
    )
    values (
      '00000000-0000-0000-0000-000000000000',
      v_user_id,
      'authenticated',
      'authenticated',
      v_email,
      extensions.crypt(v_password, extensions.gen_salt('bf', 10)),
      now(),
      now(),
      '{"provider":"email","providers":["email"]}',
      '{"full_name":"Admin","role":"admin","department":"Admin","batch":"N/A"}',
      now(),
      now()
    );

    raise notice 'Admin user created: % (id: %)', v_email, v_user_id;
  else
    raise notice 'Admin user already exists — skipping.';
  end if;
end;
$$;

commit;
