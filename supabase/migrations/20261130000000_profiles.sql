-- Aşama 1: profiller tablosu iskeleti (docs/MIMARI.md §3.1).
-- İlke: RLS açık, varsayılan yasak; sadece açıkça izin verilen işlemler yapılabilir.
-- Aşama 2'de doğum tarihi, rıza, beden sistemi vb. alanlar eklenecek.

create table public.profiles (
  id           uuid primary key references auth.users (id) on delete cascade,
  username     text unique check (username ~ '^[a-z0-9_]{3,20}$'),
  display_name text check (char_length(display_name) between 1 and 40),
  locale       text not null default 'tr' check (locale in ('tr', 'en')),
  country      text check (country ~ '^[A-Z]{2}$'),
  role         text not null default 'user' check (role in ('user', 'moderator', 'admin')),
  status       text not null default 'active' check (status in ('active', 'suspended', 'deleting')),
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

comment on table public.profiles is 'Kullanıcı profili. role ve status sadece sunucu/yönetici tarafından değiştirilir.';

alter table public.profiles enable row level security;

-- Varsayılan yetkileri kaldır, sadece gerekenleri ver (sütun bazında).
revoke all on table public.profiles from anon, authenticated;
grant select on table public.profiles to authenticated;
grant update (username, display_name, locale, country) on table public.profiles to authenticated;

create policy "profiles: sahibi okur"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "profiles: sahibi günceller"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- updated_at otomatik güncellenir.
create function public.touch_updated_at()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;

create trigger profiles_touch_updated_at
  before update on public.profiles
  for each row execute function public.touch_updated_at();

-- Yeni kullanıcı kaydolunca boş profil satırı açılır.
create function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id) values (new.id);
  return new;
end;
$$;

revoke execute on function public.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();
