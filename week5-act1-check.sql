-- Run in Supabase SQL Editor after applying the classroom setup SQL.
-- Expect profiles_exists = true, rls_enabled = true, and policy_count = 3.
select
  exists (
    select 1 from pg_catalog.pg_tables
    where schemaname = 'public' and tablename = 'profiles'
  ) as profiles_exists,
  coalesce((
    select rowsecurity from pg_catalog.pg_tables
    where schemaname = 'public' and tablename = 'profiles'
  ), false) as rls_enabled,
  (
    select count(*) from pg_catalog.pg_policies
    where schemaname = 'public' and tablename = 'profiles'
  ) as policy_count;

-- Review who each policy applies to and which ownership condition it checks.
select policyname, cmd, roles, qual as using_condition, with_check
from pg_catalog.pg_policies
where schemaname = 'public' and tablename = 'profiles'
order by cmd, policyname;
