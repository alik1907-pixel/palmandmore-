-- profiles tablosu erişim kuralları (RLS) testleri.
begin;
create extension if not exists pgtap with schema extensions;
select plan(12);

-- İki test kullanıcısı (kayıt tetikleyicisi profilleri otomatik açar).
insert into auth.users (id, email) values
  ('11111111-1111-1111-1111-111111111111', 'a@test.local'),
  ('22222222-2222-2222-2222-222222222222', 'b@test.local');

select ok(
  (select rowsecurity from pg_tables where schemaname = 'public' and tablename = 'profiles'),
  'profiles tablosunda RLS açık'
);
select is((select count(*)::int from public.profiles), 2, 'kayıt olunca profil satırı otomatik açılır');

-- Giriş yapmamış (anon) kullanıcı hiçbir şey göremez.
set local role anon;
select throws_ok('select * from public.profiles', '42501', null, 'anon profilleri okuyamaz');
reset role;

-- A kullanıcısı olarak giriş.
set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);

select is((select count(*)::int from public.profiles), 1, 'A sadece kendi profilini görür');
select is((select id from public.profiles), '11111111-1111-1111-1111-111111111111'::uuid, 'görünen profil A''nın');

update public.profiles set display_name = 'Ayşe', username = 'ayse_1' where id = '11111111-1111-1111-1111-111111111111';
select is((select display_name from public.profiles), 'Ayşe', 'A kendi görünen adını değiştirebilir');

-- A, B'nin profilini değiştiremez (satır görünmez, 0 satır güncellenir).
update public.profiles set display_name = 'hack' where id = '22222222-2222-2222-2222-222222222222';
reset role;
select is((select display_name from public.profiles where id = '22222222-2222-2222-2222-222222222222'), null, 'A, B''nin profilini değiştiremez');

set local role authenticated;
select set_config('request.jwt.claims', '{"sub":"11111111-1111-1111-1111-111111111111","role":"authenticated"}', true);
select throws_ok(
  $$update public.profiles set role = 'admin' where id = '11111111-1111-1111-1111-111111111111'$$,
  '42501', null, 'kullanıcı kendine yönetici rolü veremez'
);
select throws_ok(
  $$update public.profiles set status = 'active' where id = '11111111-1111-1111-1111-111111111111'$$,
  '42501', null, 'kullanıcı kendi askı durumunu değiştiremez'
);
select throws_ok(
  $$insert into public.profiles (id) values ('33333333-3333-3333-3333-333333333333')$$,
  '42501', null, 'kullanıcı elle profil satırı ekleyemez'
);
select throws_ok(
  $$delete from public.profiles where id = '11111111-1111-1111-1111-111111111111'$$,
  '42501', null, 'kullanıcı profil satırını doğrudan silemez'
);
select throws_ok(
  $$update public.profiles set username = 'AB' where id = '11111111-1111-1111-1111-111111111111'$$,
  '23514', null, 'geçersiz kullanıcı adı reddedilir'
);
reset role;

select * from finish();
rollback;
