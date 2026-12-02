create table public.wishlists (
  profile_id uuid primary key references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.wishlists enable row level security;

create table public.wishlist_gifts (
  id uuid primary key default gen_random_uuid(),
  wishlist_profile_id uuid not null references public.wishlists(profile_id) on delete cascade,
  name text not null,
  description text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint wishlist_gift_name_valid check (
    char_length(name) between 1 and 50 and btrim(name) <> ''
  ),
  constraint wishlist_gift_description_length check (
    description is null or char_length(description) <= 500
  )
);
create index wishlist_gifts_profile_created_idx
  on public.wishlist_gifts (wishlist_profile_id, created_at, id);
alter table public.wishlist_gifts enable row level security;

create table public.wishlist_links (
  id uuid primary key default gen_random_uuid(),
  gift_id uuid not null references public.wishlist_gifts(id) on delete cascade,
  position smallint not null check (position between 0 and 9),
  url text not null check (
    char_length(url) between 1 and 2048
    and url ~* '^https?://[^[:space:]]+$'
  ),
  unique (gift_id, position),
  unique (gift_id, url)
);
alter table public.wishlist_links enable row level security;

create function public.enforce_wishlist_gift_limit()
returns trigger
language plpgsql
as $$
declare
  gift_count integer;
begin
  perform 1
  from public.wishlists
  where profile_id = new.wishlist_profile_id
  for update;

  select count(*) into gift_count
  from public.wishlist_gifts
  where wishlist_profile_id = new.wishlist_profile_id;

  if gift_count >= 50 then
    raise exception 'A wishlist can contain at most 50 gifts'
      using errcode = 'check_violation', constraint = 'wishlist_gifts_limit';
  end if;

  return new;
end;
$$;

create trigger wishlist_gifts_limit_before_insert
before insert on public.wishlist_gifts
for each row execute function public.enforce_wishlist_gift_limit();
