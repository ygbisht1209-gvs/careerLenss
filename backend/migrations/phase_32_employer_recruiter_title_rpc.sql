-- Scoped employer-title update for clients blocked by direct table RLS writes.
-- Run manually after phase11_employer_profile.sql. This migration is rerunnable.

create or replace function public.update_my_employer_recruiter_title(
    _recruiter_title text
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
    if auth.uid() is null or not public.is_job_provider() then
        raise exception using errcode = '42501', message = 'Provider access required.';
    end if;

    if _recruiter_title is null
       or char_length(btrim(_recruiter_title)) not between 1 and 120 then
        raise exception using
            errcode = '22023',
            message = 'Job title must be between 1 and 120 characters.';
    end if;

    update public.user_accounts
    set recruiter_title = btrim(_recruiter_title)
    where user_id = (select auth.uid())
      and account_type = 'job_provider';

    if not found then
        raise exception using errcode = 'P0002', message = 'Provider profile unavailable.';
    end if;
end;
$$;

revoke all on function public.update_my_employer_recruiter_title(text)
    from public, anon;
grant execute on function public.update_my_employer_recruiter_title(text)
    to authenticated;

notify pgrst, 'reload schema';
