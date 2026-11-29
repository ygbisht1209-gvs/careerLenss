-- Smart Profile: one private résumé per job seeker.
-- This migration is intentionally rerunnable and must be run in Supabase SQL Editor.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('profile-resumes', 'profile-resumes', false, 5242880, array['application/pdf'])
on conflict (id) do update
set public = false,
    file_size_limit = 5242880,
    allowed_mime_types = array['application/pdf'];

create table if not exists public.profile_resume_data (
    user_id uuid primary key references auth.users (id) on delete cascade,
    file_path text not null unique,
    uploaded_at timestamptz not null default now(),
    extracted_skills jsonb not null default '[]'::jsonb,
    extracted_text_summary text not null default '',
    consent_given boolean not null default false,
    consent_at timestamptz,
    constraint profile_resume_file_path_check
        check (file_path ~ '^[0-9a-f-]{36}/profile/resume[.]pdf$'),
    constraint profile_resume_skills_array_check
        check (jsonb_typeof(extracted_skills) = 'array'),
    constraint profile_resume_summary_length_check
        check (char_length(extracted_text_summary) <= 4000),
    constraint profile_resume_consent_check
        check (consent_given and consent_at is not null or not consent_given)
);

alter table public.profile_resume_data enable row level security;

drop policy if exists "Job seekers can view their smart profile résumé"
    on public.profile_resume_data;
create policy "Job seekers can view their smart profile résumé"
    on public.profile_resume_data for select to authenticated
    using (
        user_id = (select auth.uid())
        and (select public.is_job_seeker())
    );

drop policy if exists "Job seekers can create their smart profile résumé"
    on public.profile_resume_data;
create policy "Job seekers can create their smart profile résumé"
    on public.profile_resume_data for insert to authenticated
    with check (
        user_id = (select auth.uid())
        and (select public.is_job_seeker())
        and (file_path like ((select auth.uid())::text || '/profile/%'))
    );

drop policy if exists "Job seekers can update their smart profile résumé"
    on public.profile_resume_data;
create policy "Job seekers can update their smart profile résumé"
    on public.profile_resume_data for update to authenticated
    using (
        user_id = (select auth.uid())
        and (select public.is_job_seeker())
    )
    with check (
        user_id = (select auth.uid())
        and (select public.is_job_seeker())
        and (file_path like ((select auth.uid())::text || '/profile/%'))
    );

drop policy if exists "Job seekers can delete their smart profile résumé"
    on public.profile_resume_data;
create policy "Job seekers can delete their smart profile résumé"
    on public.profile_resume_data for delete to authenticated
    using (
        user_id = (select auth.uid())
        and (select public.is_job_seeker())
    );

revoke all on public.profile_resume_data from public, anon, authenticated;
grant select, insert, update, delete on public.profile_resume_data to authenticated;

drop policy if exists "Job seekers can upload their smart profile résumé"
    on storage.objects;
create policy "Job seekers can upload their smart profile résumé"
    on storage.objects for insert to authenticated
    with check (
        bucket_id = 'profile-resumes'
        and (storage.foldername(name))[1] = (select auth.uid())::text
        and (storage.foldername(name))[2] = 'profile'
        and (select public.is_job_seeker())
    );

drop policy if exists "Job seekers can view their smart profile résumé"
    on storage.objects;
create policy "Job seekers can view their smart profile résumé"
    on storage.objects for select to authenticated
    using (
        bucket_id = 'profile-resumes'
        and (storage.foldername(name))[1] = (select auth.uid())::text
        and (storage.foldername(name))[2] = 'profile'
        and (select public.is_job_seeker())
    );

drop policy if exists "Job seekers can update their smart profile résumé"
    on storage.objects;
create policy "Job seekers can update their smart profile résumé"
    on storage.objects for update to authenticated
    using (
        bucket_id = 'profile-resumes'
        and (storage.foldername(name))[1] = (select auth.uid())::text
        and (storage.foldername(name))[2] = 'profile'
        and (select public.is_job_seeker())
    )
    with check (
        bucket_id = 'profile-resumes'
        and (storage.foldername(name))[1] = (select auth.uid())::text
        and (storage.foldername(name))[2] = 'profile'
        and (select public.is_job_seeker())
    );

drop policy if exists "Job seekers can delete their smart profile résumé"
    on storage.objects;
create policy "Job seekers can delete their smart profile résumé"
    on storage.objects for delete to authenticated
    using (
        bucket_id = 'profile-resumes'
        and (storage.foldername(name))[1] = (select auth.uid())::text
        and (storage.foldername(name))[2] = 'profile'
        and (select public.is_job_seeker())
    );

create table if not exists public.alert_preferences (
    user_id uuid primary key references auth.users (id) on delete cascade,
    notify_well_aligned_jobs boolean not null default false,
    updated_at timestamptz not null default now()
);

alter table public.alert_preferences enable row level security;
drop policy if exists "Users can manage their alert preferences"
    on public.alert_preferences;
create policy "Users can manage their alert preferences"
    on public.alert_preferences for all to authenticated
    using ((select auth.uid()) = user_id)
    with check ((select auth.uid()) = user_id);

revoke all on public.alert_preferences from public, anon, authenticated;
grant select, insert, update, delete on public.alert_preferences to authenticated;

notify pgrst, 'reload schema';
