-- ============================================================================
-- HIFI — Supabase Free Tier Schema (PostgreSQL + RLS)
-- Run this script once in: Supabase Dashboard -> SQL Editor -> New Query
-- ============================================================================

-- 1. Catalog version tracking (lightweight check before downloading full catalog)
create table if not exists public.catalog_metadata (
    id text primary key default 'main',
    version integer not null default 1,
    updated_at timestamptz not null default now()
);

insert into public.catalog_metadata (id, version)
values ('main', 1)
on conflict (id) do nothing;

-- 2. Procedures, Resources, and Opportunities
create table if not exists public.procedures (
    id text primary key,
    title text not null,
    subtitle text,
    category text not null check (category in ('legal_documents', 'university', 'transportation', 'everyday_life')),
    icon_name text not null default 'doc.text',
    content_kind text not null default 'procedure' check (content_kind in ('procedure', 'resource', 'opportunity')),
    short_description text not null,
    applicability text not null default 'allStudents' check (applicability in ('allStudents', 'nonEUOnly', 'euOnly', 'degreeSeekingOnly', 'optional')),
    estimated_completion_time text,
    default_due_offset_days integer,
    info_sections jsonb not null default '[]'::jsonb,
    relevant_place_ids text[] not null default '{}',
    related_procedure_ids text[] not null default '{}',
    prerequisite_procedure_ids text[] not null default '{}',
    produces_document_title text,
    produces_document_category text check (produces_document_category is null or produces_document_category in ('personal', 'university', 'transportation', 'certificates_and_receipts')),
    is_demonstration_content boolean not null default false,
    display_order integer not null default 100,
    is_published boolean not null default true,
    updated_at timestamptz not null default now()
);

-- 3. Ordered steps for each procedure (stable IDs preserve student progress!)
create table if not exists public.procedure_steps (
    id text primary key,
    procedure_id text not null references public.procedures(id) on delete cascade,
    step_order integer not null,
    title text not null,
    description text not null,
    instructions text[] not null default '{}',
    required_documents text[] not null default '{}',
    estimated_duration text,
    cost text,
    official_website_url text,
    official_website_label text,
    place_id text,
    location_hint text,
    deadline_hint text,
    dependency_step_ids text[] not null default '{}',
    updated_at timestamptz not null default now()
);

create index if not exists idx_procedure_steps_procedure_id
    on public.procedure_steps(procedure_id, step_order);

-- 4. Verified official sources linked to procedures
create table if not exists public.official_sources (
    id text primary key,
    procedure_id text not null references public.procedures(id) on delete cascade,
    title text not null,
    url text not null,
    note text
);

create index if not exists idx_official_sources_procedure_id
    on public.official_sources(procedure_id);

-- 5. Curated Naples points of interest (Map & Offline List)
create table if not exists public.places (
    id text primary key,
    name text not null,
    category text not null check (category in (
        'restaurantsAndCafes',
        'publicOffices',
        'entertainment',
        'transportation',
        'universities',
        'healthcare',
        'supermarketsAndEssentials',
        'accommodation'
    )),
    address text not null,
    short_description text not null,
    opening_hours text,
    latitude double precision not null,
    longitude double precision not null,
    related_procedure_id text references public.procedures(id) on delete set null,
    is_demonstration_content boolean not null default false,
    is_published boolean not null default true,
    updated_at timestamptz not null default now()
);

-- 6. Community posts (multi-user shared discussions)
create table if not exists public.community_posts (
    id text primary key,
    author_name text not null,
    author_avatar_symbol text not null default 'person.crop.circle.fill',
    category text not null default 'general' check (category in (
        'general', 'documents', 'university', 'transportation', 'housing', 'events', 'socialLife'
    )),
    title text not null,
    body_text text not null,
    helpful_count integer not null default 0,
    related_procedure_id text references public.procedures(id) on delete set null,
    is_hidden boolean not null default false,
    created_at timestamptz not null default now()
);

create index if not exists idx_community_posts_created_at
    on public.community_posts(created_at desc);

-- 7. Community replies
create table if not exists public.community_replies (
    id text primary key,
    post_id text not null references public.community_posts(id) on delete cascade,
    author_name text not null,
    author_avatar_symbol text not null default 'person.crop.circle',
    body_text text not null,
    is_hidden boolean not null default false,
    created_at timestamptz not null default now()
);

create index if not exists idx_community_replies_post_id
    on public.community_replies(post_id, created_at asc);

-- 8. Content moderation reports (App Store Guideline 1.2)
create table if not exists public.community_reports (
    id uuid primary key default gen_random_uuid(),
    post_id text references public.community_posts(id) on delete cascade,
    reply_id text references public.community_replies(id) on delete cascade,
    reason text not null,
    reporter_note text,
    created_at timestamptz not null default now()
);

-- 9. Safe RPC to increment/decrement helpful count without allowing arbitrary post edits
create or replace function public.adjust_post_helpful(target_post_id text, delta integer)
returns integer
language plpgsql
security definer
as $$
declare
    new_count integer;
begin
    update public.community_posts
    set helpful_count = greatest(0, helpful_count + greatest(-1, least(1, delta)))
    where id = target_post_id and is_hidden = false
    returning helpful_count into new_count;

    return coalesce(new_count, 0);
end;
$$;

-- 10. Auto-bump catalog version whenever an editor modifies procedures, steps, or places
create or replace function public.bump_catalog_version()
returns trigger
language plpgsql
as $$
begin
    update public.catalog_metadata
    set version = version + 1,
        updated_at = now()
    where id = 'main';
    return null;
end;
$$;

drop trigger if exists trg_bump_catalog_procedures on public.procedures;
create trigger trg_bump_catalog_procedures
    after insert or update or delete on public.procedures
    for each statement execute function public.bump_catalog_version();

drop trigger if exists trg_bump_catalog_steps on public.procedure_steps;
create trigger trg_bump_catalog_steps
    after insert or update or delete on public.procedure_steps
    for each statement execute function public.bump_catalog_version();

drop trigger if exists trg_bump_catalog_places on public.places;
create trigger trg_bump_catalog_places
    after insert or update or delete on public.places
    for each statement execute function public.bump_catalog_version();

-- ============================================================================
-- Row Level Security (RLS)
-- ============================================================================

alter table public.catalog_metadata enable row level security;
alter table public.procedures enable row level security;
alter table public.procedure_steps enable row level security;
alter table public.official_sources enable row level security;
alter table public.places enable row level security;
alter table public.community_posts enable row level security;
alter table public.community_replies enable row level security;
alter table public.community_reports enable row level security;

-- Editorial tables: public read-only (edits done via Supabase Dashboard / admin role)
create policy "Public read catalog metadata"
    on public.catalog_metadata for select using (true);

create policy "Public read published procedures"
    on public.procedures for select using (is_published = true);

create policy "Public read procedure steps"
    on public.procedure_steps for select using (true);

create policy "Public read official sources"
    on public.official_sources for select using (true);

create policy "Public read published places"
    on public.places for select using (is_published = true);

-- Community: public read of non-hidden items + insert for students
-- NOTE: Before public App Store release, switch insert policies to require
-- auth.role() = 'authenticated' with Sign in with Apple enabled in Supabase Auth.
create policy "Public read visible community posts"
    on public.community_posts for select using (is_hidden = false);

create policy "Insert community posts"
    on public.community_posts for insert
    with check (char_length(trim(title)) > 0 and char_length(trim(body_text)) > 0);

create policy "Public read visible community replies"
    on public.community_replies for select using (is_hidden = false);

create policy "Insert community replies"
    on public.community_replies for insert
    with check (char_length(trim(body_text)) > 0);

create policy "Submit moderation reports"
    on public.community_reports for insert
    with check (char_length(trim(reason)) > 0);

grant execute on function public.adjust_post_helpful(text, integer) to anon, authenticated;

-- Ensure service_role has full privileges on editorial tables
grant select, insert, update, delete on public.procedure_steps to service_role;
grant select, update on public.catalog_metadata to service_role;
grant select on public.procedures, public.official_sources, public.places to service_role;
