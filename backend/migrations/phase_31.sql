-- Smart Profile résumé review timestamp.
-- This migration is intentionally rerunnable and must be run manually after Phase 30.

alter table public.profile_resume_data
    add column if not exists reviewed_at timestamptz;

notify pgrst, 'reload schema';