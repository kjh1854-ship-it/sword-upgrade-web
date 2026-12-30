-- ============================================================
-- 검 강화하기 업그레이드 (웹 버전) — 실시간 통합 랭킹 테이블
-- Supabase 프로젝트 > SQL Editor 에서 이 파일 전체를 붙여넣고 실행하세요.
-- 간단한 공개 게임용 데모 설정입니다: 누구나 랭킹을 읽고, 자기 기록을
-- 넣고(insert) 갱신(update)할 수 있으며, 삭제는 허용하지 않습니다.
-- ============================================================

create table if not exists public.sword_rankings (
  player_id   text primary key,
  nick        text not null,
  best_lv     int  not null default 0,
  cur_lv      int  not null default 0,
  gold        bigint not null default 0,
  total_sell  bigint not null default 0,
  tries       int  not null default 0,
  ok_count    int  not null default 0,
  brk_count   int  not null default 0,
  rebirth     int  not null default 0,
  updated_at  timestamptz not null default now(),

  constraint sword_rankings_player_id_len   check (char_length(player_id) between 8 and 64),
  constraint sword_rankings_nick_len        check (char_length(nick) between 1 and 16),
  constraint sword_rankings_best_lv_range   check (best_lv between 0 and 50),
  constraint sword_rankings_cur_lv_range    check (cur_lv between 0 and 50),
  constraint sword_rankings_gold_range      check (gold between 0 and 1000000000000000),
  constraint sword_rankings_total_sell_range check (total_sell between 0 and 1000000000000000),
  constraint sword_rankings_tries_range     check (tries between 0 and 2000000000),
  constraint sword_rankings_ok_count_range  check (ok_count between 0 and 2000000000),
  constraint sword_rankings_brk_count_range check (brk_count between 0 and 2000000000),
  constraint sword_rankings_rebirth_range   check (rebirth between 0 and 1000000)
);

-- 5종 랭킹(최고강화·보유골드·누적판매·총시도·성공수) TOP 100 정렬용 인덱스
create index if not exists sword_rankings_best_lv_idx    on public.sword_rankings (best_lv desc, tries desc);
create index if not exists sword_rankings_gold_idx       on public.sword_rankings (gold desc, best_lv desc);
create index if not exists sword_rankings_total_sell_idx on public.sword_rankings (total_sell desc, best_lv desc);
create index if not exists sword_rankings_tries_idx      on public.sword_rankings (tries desc, best_lv desc);
create index if not exists sword_rankings_ok_count_idx   on public.sword_rankings (ok_count desc, best_lv desc);

-- updated_at 자동 갱신 트리거
create or replace function public.sword_rankings_touch_updated_at()
returns trigger
language plpgsql
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists trg_sword_rankings_touch on public.sword_rankings;
create trigger trg_sword_rankings_touch
before insert or update on public.sword_rankings
for each row execute function public.sword_rankings_touch_updated_at();

-- RLS 활성화 + 공개 SELECT / INSERT / UPDATE 정책 (삭제 정책 없음)
alter table public.sword_rankings enable row level security;

drop policy if exists "sword_rankings_public_select" on public.sword_rankings;
create policy "sword_rankings_public_select"
  on public.sword_rankings for select
  to anon, authenticated
  using (true);

drop policy if exists "sword_rankings_public_insert" on public.sword_rankings;
create policy "sword_rankings_public_insert"
  on public.sword_rankings for insert
  to anon, authenticated
  with check (true);

drop policy if exists "sword_rankings_public_update" on public.sword_rankings;
create policy "sword_rankings_public_update"
  on public.sword_rankings for update
  to anon, authenticated
  using (true)
  with check (true);

-- Data API(PostgREST) 역할에 테이블 권한 부여.
-- 2026-05-30 이후 생성된 Supabase 프로젝트는 public 스키마의 새 테이블에
-- anon/authenticated 권한을 자동 부여하지 않으므로 GRANT를 따로 실행해야 한다.
-- (삭제 권한은 주지 않는다 — DELETE 정책도 없음)
grant select, insert, update on table public.sword_rankings to anon, authenticated;
