-- Smart Profile résumé check results.
-- This migration is intentionally rerunnable and must be run manually after Phase 29.

alter table public.profile_resume_data
    add column if not exists resume_checks jsonb not null default '[]'::jsonb
        check (jsonb_typeof(resume_checks) = 'array');

notify pgrst, 'reload schema';