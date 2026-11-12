create or replace function private.is_store_admin()
returns boolean
language sql
stable
security definer
set search_path = ''
as $function$
  select exists (
    select 1 from public.store_admins
    where user_id = (select auth.uid())
      and exists (
        select 1
        from jsonb_array_elements(coalesce((auth.jwt() -> 'amr')::jsonb, '[]'::jsonb)) as auth_method
        where auth_method ->> 'method' = 'password'
      )
  );
$function$;
