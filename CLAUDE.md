# MySQL 튜닝 연습 — 학습서 제작 지침

새 세션은 `HANDOFF.md` → 이 파일 → `docs/outline.md` → `docs/decisions.md` 순서로 읽는다. 처음 정한 것과 그 이유는 `BRIEF.md`에 있다.

## 독자
- 실제 초보 한 명. SQL 기본 개념을 알고, 한 테이블에 `WHERE` 조건 한두 개로 `SELECT` 하는 정도를 쓸 수 있다.
- 조인 · 집계 · 서브쿼리 · 인덱스 · `EXPLAIN`은 모른다고 본다. 1부(다리)에서 가르친다.
- 실습 환경: Windows + VS Code + DBeaver + Docker Desktop.
- 책을 다 만든 뒤 "책과 허용 지식만으로 따라갈 수 있나"로 평가한다. **정의하지 않은 용어를 쓰지 않는다.** 처음 쓰는 용어는 그 자리에서 풀고 용어집에 더한다.

## 최종 결과물
- A4 흑백 인쇄용 PDF. 원고는 `book/chapters/`의 Markdown, 장마다 파일 하나.
- 원고의 SQL은 `examples/`의 실제 파일이고, 실습 컨테이너에서 돌려 결과를 얻는다.

## 구성과 리듬
- 부 · 장 목록과 장마다의 모양은 `docs/outline.md`가 정본이다. `book-template`의 7단 공통 구조는 따르지 않는다.
- 패턴 장 제목은 요구로 쓴다. 패턴 이름은 장 끝 풀이에서 밝힌다.
- 힌트: 3부 모두, 4부 하나, 5부 없음.
- 노트에서 접어 둔 것(결과 · 힌트 · 답안 · 더 해 보기의 답)은 장 끝 "풀이"로 옮기고 번호를 붙인다(outline 4절).

## 파일 이름
| 파일 | 내용 |
| --- | --- |
| `0-01-guide.md` | 이 책을 읽는 법 |
| `N-00-part.md` | N부 표지 (`# N부 제목 {.volume}` + `::: volume-intro`) |
| `N-MM-주제.md` | N부 MM장. 1부만 1-00(띄우기)부터 |
| `9-0N-이름.md` | 부록 |

예제: `examples/lab/`(실습 환경 · 채점기 · 패턴의 before/answers), 장의 SQL은 `examples/lab/ch/<장 번호>/` (예: `examples/lab/ch/1-04/02-left-join.sql`).

## 문체
- "~요"와 "~입니다"를 섞는다.
- 쓰지 않는 낱말: 드려요, 조용히, 소리 없이, 함정, 진짜, 무대, 범인, 주인공, 강조로만 쓰는 핵심 · 정확히 · 사실, 검토자 이름표.
- 개인 맥락 없이: "실제 · 운영 DB · 실무". 원고에 개인 경로(`/Users/...`)를 쓰지 않는다.
- 명사 "잠금"은 쓰지 않는다. 동사는 "락을 걸다 · 잠그다".

## 숫자와 검증
- 숫자와 출력은 추측하지 않고 실습 컨테이너에서 돌려 얻는다. 노트의 숫자를 옮길 때도 다시 돌려 본다.
- 숫자는 검증 환경(macOS 15 · Intel Core i5 · OrbStack의 MySQL 8.0.46 · TPC-H SF 0.5)에서 잰 값이고 PC마다 다르다고 밝힌다. 노트는 Apple Silicon 맥에서 쟀으므로 시간은 노트와 다르다. 읽은 행을 먼저 보게 하되 시간도 함께 싣는다(1-06: 인덱스로 36만 행 읽기가 75만 행 전체 읽기보다 세 배 느렸다).
- Windows에서 직접 보지 못한 화면 · 메뉴는 "검증하지 못했다"고 쓴다.
- 노트(spring-boot-study)의 사실이 틀린 것을 찾으면 그 레포는 고치지 않고 사용자에게 알린다(HANDOFF에 적는다).
- 포트 8080은 쓰지 않는다. 실습은 3311.

## 인쇄
- 코드 한 줄 80칸(한글 2칸). 코드 위에 파일 경로(`{.sql file="examples/..."}`), 내용은 파일과 글자까지 같게. 파일이 아닌 출력은 `text` · `console`.
- 색에 기대지 않는다. 결과 표는 Markdown 표로 싣는다.
- 규칙과 상자 종류는 `book/README.md`, 빌드 도구 설치는 `docs/build-book.md`.
- 여백은 `print.css` 끝의 "여백 넓히기" 블록이 템플릿 값을 덮어쓴다(사용자 검토, 촘촘하다는 지적). 간격을 바꿀 때는 그 블록에서 고친다.
- 차례에는 부와 장만 싣는다(`build.py` `--toc-depth=1`). 부 표지 제목은 `N부 …` 또는 `부록`으로 시작해야 차례에서 굵게 나온다.

## 실습 명령 (examples/lab 에서)
```text
docker compose up -d mysql
docker compose run --rm gen
docker compose exec mysql bash lab.sh load
docker compose exec mysql bash lab.sh q "SELECT ..."
docker compose exec mysql bash lab.sh file ch/1-04/02-left-join.sql
docker compose exec mysql bash lab.sh check 01 work/my01.sql
docker compose down        # 데이터는 볼륨에 남는다
```

## 장을 마치기 전
1. 장의 SQL 파일을 컨테이너에서 돌려 원고의 결과와 같은지 본다.
2. `python3 book/build.py --strict --html-only book/chapters/<장>.md` 통과.
3. 금지 낱말 검사: `grep -nE '드려요|조용히|소리 없이|함정|진짜|무대|범인|주인공|핵심|정확히|잠금' book/chapters/*.md`.
4. 용어집(`9-03-glossary.md`)에 새 용어를 더한다.
5. `HANDOFF.md`의 진행 상황을 고치고 커밋 · 푸시한다.

## 작업 방식
- 커밋은 `main`에 바로, 묶음마다 푸시한다(사용자 지시, 2026-12-31).
- 판단이 필요한 일은 사용자가 "묻지 말고 판단"하라고 했다(2026-12-31). 정하고 `docs/decisions.md`에 이유와 함께 적는다. 레포 삭제 · 강제 푸시 · 외부 공지 · Releases 올리기처럼 되돌리기 어려운 일은 하지 않고 남긴다.
- 무엇을 내려받으면 `docs/decisions.md`의 "내려받은 것"에 무엇을 왜 받았는지 적는다.
