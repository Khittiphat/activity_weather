begin;

create table public.profiles (
  user_id uuid primary key references auth.users(id),
  display_name text not null,
  preferred_city text
);

alter table public.profiles enable row level security;
revoke all on public.profiles from anon, authenticated;
grant select, insert, update on public.profiles to authenticated;

create policy "read own profile"
on public.profiles for select to authenticated
using ((select auth.uid()) = user_id);

create policy "insert own profile"
on public.profiles for insert to authenticated
with check ((select auth.uid()) = user_id);

create policy "update own profile"
on public.profiles for update to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

commit;
