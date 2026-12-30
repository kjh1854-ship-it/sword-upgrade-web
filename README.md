# 검 강화하기 업그레이드 — 웹 버전

GitHub Pages에서 바로 실행되는 독립 웹 버전입니다. 검 이미지 51종(lv-0 ~ lv-50)이 함께 들어 있어 서버 없이 브라우저에서 동작합니다.

## 웹 주소

https://kjh1854-ship-it.github.io/sword-upgrade-web/

- 게임 진행 상황(골드·강화 단계·설정·닉네임)은 접속한 브라우저의 `localStorage`에만 저장됩니다. 사람마다 자기 브라우저에 따로 저장됩니다.
- 랭킹은 `config.js`에 Supabase 무료 프로젝트의 주소와 anon key를 넣으면 실시간 통합 랭킹으로 켜집니다.
- 아직 비어 있으면 네트워크 요청 없이 `실시간 통합 랭킹 DB 연결 전입니다 (config.js 설정 필요)` 배너와 함께 내 브라우저 기록이 1위로 표시됩니다.

## 실시간 통합 랭킹 연결 (Supabase 무료 · 3단계)

1. https://supabase.com 에서 새 프로젝트를 무료로 만듭니다.
2. 프로젝트의 **SQL Editor** 를 열고 이 저장소의 `supabase-ranking.sql` 내용을 붙여넣어 실행합니다. (`sword_rankings` 테이블, 5종 랭킹 인덱스, RLS 공개 SELECT/INSERT/UPDATE 정책이 만들어집니다.)
3. 프로젝트의 **Project Settings > API** 에서 Project URL과 `anon` public key를 복사해 `config.js`의 `supabaseUrl`, `supabaseAnonKey`에 붙여넣은 뒤 이 저장소에 커밋(push)합니다.

```js
window.SWORD_RANKING_CONFIG = {
  supabaseUrl: "https://xxxxxxxx.supabase.co",
  supabaseAnonKey: "eyJhbGciOi...",
  table: "sword_rankings"
};
```

- `anon` key는 브라우저에 공개되는 키입니다. 테이블 보호는 `supabase-ranking.sql`의 RLS 정책(읽기·내 기록 쓰기·갱신만 허용, 삭제 불가)과 CHECK 제약이 맡습니다.
- 랭킹 5종: 최고강화(`best_lv`) · 보유골드(`gold`) · 누적판매(`total_sell`) · 총시도(`tries`) · 성공수(`ok_count`), 각 TOP 100.

## 파일 구성

| 파일 | 설명 |
| --- | --- |
| `index.html` | 게임 본체 (단일 파일, 외부 폰트·라이브러리 없음) |
| `config.js` | 랭킹 DB 설정 (기본값은 비어 있음) |
| `supabase-ranking.sql` | Supabase 랭킹 테이블·인덱스·RLS·CHECK 제약 SQL |
| `lv-0.jpg` ~ `lv-50.jpg` | 검 51종 이미지 |
| `.nojekyll` | GitHub Pages의 Jekyll 처리 비활성화 |

## GitHub Pages 활성화 (관리용)

```bash
gh api -X POST repos/kjh1854-ship-it/sword-upgrade-web/pages \
  -f "build_type=legacy" -F "source[branch]=main" -F "source[path]=/"
```
