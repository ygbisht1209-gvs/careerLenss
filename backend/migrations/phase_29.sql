-- Smart Profile review metadata for editable skills and private downloads.
-- This migration is intentionally rerunnable and must be run manually after Phase 14.

alter table public.profile_resume_data
    add column if not exists file_name text not null default 'resume.pdf'
        check (char_length(file_name) between 1 and 255),
    add column if not exists hidden_skills jsonb not null default '[]'::jsonb
        check (jsonb_typeof(hidden_skills) = 'array'),
    add column if not exists manually_added_skills jsonb not null default '[]'::jsonb
        check (jsonb_typeof(manually_added_skills) = 'array'),
    add column if not exists resolved_suggestions jsonb not null default '[]'::jsonb
        check (jsonb_typeof(resolved_suggestions) = 'array');

notify pgrst, 'reload schema';