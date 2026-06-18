-- 0001_init_schema.sql
-- Schema khởi tạo cho Leave No Trace (CampSach)
-- Áp dụng cho cả local (Supabase CLI + Docker) và production — không sửa tay qua dashboard,
-- mọi thay đổi sau này phải là migration file mới (xem docs/adr/0001-local-first-supabase-cli-docker.md).
--
-- Quy tắc xuyên suốt: bảng nào cho phép người dùng đóng góp nội dung thì có cột
-- trạng thái pending/approved, và RLS chỉ cho phép đọc public nội dung đã approved.
-- (xem AGENTS.md, mục "Quyết định kiến trúc đã chốt")

-- ============================================================
-- 1. EXTENSIONS
-- ============================================================
create extension if not exists "uuid-ossp";

-- ============================================================
-- 2. USERS (mở rộng từ auth.users của Supabase)
-- ============================================================
create table if not exists public.users (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  avatar_url text,
  bio text,
  is_moderator boolean not null default false,
  contribution_count integer not null default 0,
  created_at timestamptz not null default now()
);

alter table public.users enable row level security;

-- Ai cũng đọc được hồ sơ public (username, avatar, bio) — không lộ dữ liệu nhạy cảm vì
-- bảng này không chứa email/thông tin auth.
create policy "users_select_public" on public.users
  for select using (true);

-- Chỉ chính chủ được sửa hồ sơ của mình.
create policy "users_update_own" on public.users
  for update using (auth.uid() = id);

-- Chỉ chính chủ được tạo hồ sơ của mình (thường chạy ngay sau khi đăng ký).
create policy "users_insert_own" on public.users
  for insert with check (auth.uid() = id);

-- ============================================================
-- 3. LOCATIONS
-- ============================================================
create table if not exists public.locations (
  id uuid primary key default uuid_generate_v4(),
  name text not null,
  slug text unique not null,
  region text not null,
  terrain_type text,
  coordinates point,
  difficulty smallint check (difficulty between 1 and 5),
  amenities text[] default '{}',
  description text,
  env_status text default 'unknown', -- 'good' | 'needs_attention' | 'unknown'
  status text not null default 'pending', -- 'pending' | 'approved' | 'rejected'
  created_by uuid references public.users(id) on delete set null,
  approved_by uuid references public.users(id) on delete set null,
  approved_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.locations enable row level security;

-- Public chỉ thấy địa điểm đã approved. Người tạo thấy được cả bài của chính mình
-- dù còn pending (để họ biết trạng thái đóng góp của mình).
create policy "locations_select_approved_or_own" on public.locations
  for select using (
    status = 'approved'
    or created_by = auth.uid()
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

-- Người dùng đã đăng nhập được tạo địa điểm mới, luôn bắt đầu ở pending.
create policy "locations_insert_authenticated" on public.locations
  for insert with check (
    auth.uid() is not null
    and created_by = auth.uid()
    and status = 'pending'
  );

-- Người tạo được sửa địa điểm của mình khi còn pending; moderator sửa được mọi trạng thái
-- (kể cả việc approve).
create policy "locations_update_own_pending_or_moderator" on public.locations
  for update using (
    (created_by = auth.uid() and status = 'pending')
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

-- ============================================================
-- 4. REVIEWS
-- ============================================================
create table if not exists public.reviews (
  id uuid primary key default uuid_generate_v4(),
  location_id uuid not null references public.locations(id) on delete cascade,
  user_id uuid not null references public.users(id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  content text,
  photos text[] default '{}',
  env_report text,
  status text not null default 'pending', -- 'pending' | 'approved' | 'rejected'
  created_at timestamptz not null default now()
);

alter table public.reviews enable row level security;

create policy "reviews_select_approved_or_own" on public.reviews
  for select using (
    status = 'approved'
    or user_id = auth.uid()
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

create policy "reviews_insert_authenticated" on public.reviews
  for insert with check (
    auth.uid() is not null
    and user_id = auth.uid()
    and status = 'pending'
  );

create policy "reviews_update_own_pending_or_moderator" on public.reviews
  for update using (
    (user_id = auth.uid() and status = 'pending')
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

-- ============================================================
-- 5. ARTICLES (kiến thức)
-- ============================================================
create table if not exists public.articles (
  id uuid primary key default uuid_generate_v4(),
  title text not null,
  slug text unique not null,
  category text not null, -- 'nguoi-moi' | 'ky-nang' | 'an-toan' | 'moi-truong'
  content text not null,
  author_id uuid references public.users(id) on delete set null,
  published_at timestamptz,
  created_at timestamptz not null default now()
);

alter table public.articles enable row level security;

-- Public chỉ đọc bài đã published. Tác giả thấy được bài nháp của chính mình.
create policy "articles_select_published_or_own" on public.articles
  for select using (
    published_at is not null
    or author_id = auth.uid()
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

-- Giai đoạn MVP: chỉ moderator (= founder) được viết bài, vì content do founder tự viết
-- (đúng mục 4.3 proposal). Mở rộng cho contributor ở Phase 2/3 bằng migration mới.
create policy "articles_insert_moderator_only" on public.articles
  for insert with check (
    exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

create policy "articles_update_own_or_moderator" on public.articles
  for update using (
    author_id = auth.uid()
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

-- ============================================================
-- 6. CAMP_CLEAN_POSTS (Leave No Trace Before/After)
-- ============================================================
create table if not exists public.camp_clean_posts (
  id uuid primary key default uuid_generate_v4(),
  location_id uuid references public.locations(id) on delete set null,
  user_id uuid not null references public.users(id) on delete cascade,
  before_photo text not null,
  after_photo text not null,
  note text,
  status text not null default 'pending',
  date date not null default current_date,
  created_at timestamptz not null default now()
);

alter table public.camp_clean_posts enable row level security;

create policy "clean_posts_select_approved_or_own" on public.camp_clean_posts
  for select using (
    status = 'approved'
    or user_id = auth.uid()
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

create policy "clean_posts_insert_authenticated" on public.camp_clean_posts
  for insert with check (
    auth.uid() is not null
    and user_id = auth.uid()
    and status = 'pending'
  );

create policy "clean_posts_update_own_pending_or_moderator" on public.camp_clean_posts
  for update using (
    (user_id = auth.uid() and status = 'pending')
    or exists (select 1 from public.users u where u.id = auth.uid() and u.is_moderator)
  );

-- ============================================================
-- 7. INDEXES cơ bản (SEO/listing cần filter nhanh theo region, status)
-- ============================================================
create index if not exists idx_locations_status on public.locations(status);
create index if not exists idx_locations_region on public.locations(region);
create index if not exists idx_reviews_location on public.reviews(location_id);
create index if not exists idx_articles_published on public.articles(published_at);
create index if not exists idx_clean_posts_status on public.camp_clean_posts(status);
