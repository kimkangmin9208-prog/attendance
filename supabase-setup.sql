-- 출근 기록표 — 공유 저장소(Supabase) 준비 SQL
-- Supabase 대시보드 > SQL Editor 에 그대로 붙여 넣고 RUN 하면 됩니다.
-- 앱은 표 하나만 씁니다: attendance_kv

create table if not exists public.attendance_kv (
  key        text primary key,
  value      text,
  updated_at timestamptz not null default now()
);

-- 브라우저(anon 키)가 표를 읽고 쓸 수 있도록 표 권한을 먼저 부여합니다.
-- (이 줄이 없으면 앱에서 "permission denied for table attendance_kv" 가 납니다.)
grant select, insert, update, delete on table public.attendance_kv to anon;

-- 브라우저(anon 키)에서 읽고 쓰기 위한 권한 정책
alter table public.attendance_kv enable row level security;

drop policy if exists attendance_kv_read on public.attendance_kv;
create policy attendance_kv_read on public.attendance_kv
  for select to anon using (true);

drop policy if exists attendance_kv_insert on public.attendance_kv;
create policy attendance_kv_insert on public.attendance_kv
  for insert to anon with check (true);

drop policy if exists attendance_kv_update on public.attendance_kv;
create policy attendance_kv_update on public.attendance_kv
  for update to anon using (true) with check (true);

drop policy if exists attendance_kv_delete on public.attendance_kv;
create policy attendance_kv_delete on public.attendance_kv
  for delete to anon using (true);

-- 실시간(postgres_changes) 알림 켜기
--   * 두 번째 줄은 이미 등록되어 있으면 "already member of publication" 오류가 납니다.
--     그때는 그 줄만 빼고 실행하면 됩니다.
alter table public.attendance_kv replica identity full;
alter publication supabase_realtime add table public.attendance_kv;
