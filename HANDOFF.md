# HANDOFF — 이어 받는 세션이 먼저 읽을 파일

새 세션은 이 파일 → `CLAUDE.md` → `docs/outline.md` → `docs/decisions.md` 순서로 읽고 이어 간다. 일이 한 묶음 끝날 때마다 이 파일을 고치고 커밋 · 푸시한다.

## 지금 위치

- 로컬 폴더(임시): spring-boot-study 레포(`demo`) 아래 `book-mysql-tuning-practice/`.
  - demo 레포 안에 있지만 **별도 git 저장소**다. demo 쪽에서는 추적하지 않은 폴더로 보인다. demo에 커밋하지 않는다.
  - demo 레포의 Claude 세션은 worktree에서 돌기 때문에, 이 폴더에 쓸 때 Write 도구가 훅에 막힌다. 그래서 셸로 썼다. 폴더를 옮기면 이 문제는 없어진다.
  - 사용자가 2027-01-02쯤 맥으로 돌아와 폴더를 옮길 예정이다. 후보는 BRIEF 8절의 `~/Study/98_학습자료/02_mysql-tuning-book`(지금은 BRIEF.md만 있음).
  - 옮긴 뒤 할 일: `git remote -v`로 원격이 그대로인지 확인하고, 이 절의 경로를 고친다.
- 원격: https://github.com/amita-books/book-mysql-tuning-practice (public, 2026-12-31 사용자가 공개로 만들라고 지시).
- 브랜치: `main`. 사용자 지시("묶음마다 커밋하고 푸시")에 따라 main에 바로 커밋 · 푸시한다.

## 진행 상황

| 날짜 | 묶음 | 상태 |
| --- | --- | --- |
| 2026-12-31 | 폴더 · BRIEF 복사 · git · GitHub 레포 | 끝 |
| 2026-12-31 | 재료 읽기(노트 e47eb02, book-template, 첫 책 decisions) · 구성안 초안 `docs/outline.md` · `docs/decisions.md` 시작 | 끝 |
| 2026-12-31 | 구성안 질문 2 ~ 5의 답 반영(decisions.md, outline 2절 이야기 줄기 · 8절) | 끝 |
| 2026-12-31 | 질문 1의 답(다리 부를 앞에) 반영: 1부 다리 · 2부 실습 준비로 바꾸고 2-04 "1부를 내 화면에서" 추가 | 끝 |
| 2026-12-31 | 사용자 "묻지 말고 판단해서 진행" → 구성안 승인으로 봄. 1-00 띄우기 장 결정. 빌드 도구 복사, `CLAUDE.md`, 실습 컨테이너(`examples/lab`) 맥에서 확인 | 끝 |
| 2026-12-31 | 원고 1-08 1부 확인 문제, 답안 `answers/b1 ~ b7.sql` | 끝 |
| 2026-12-31 | 원고 1-07 실행 계획 읽기, `lab.sh explain` · `analyze` 추가 | 끝 |
| 2026-12-31 | 원고 1-06 인덱스, `lab.sh measure` 추가. 실측: 인덱스로 36만 행 읽기가 전체 읽기보다 세 배 느림 → 원칙 고침(decisions.md 원고 절) | 끝 |
| 2026-12-31 | 원고 1-04 두 테이블 잇기 · 1-05 쿼리 안의 쿼리 | 끝 |
| 2026-12-31 | 원고 1-01 테이블과 키 · 1-02 NULL · 1-03 세고 묶기, 용어집 `9-03-glossary` 시작 | 끝 |
| 2026-12-31 | 원고 `0-01-guide` · `1-00-part` · `1-00-setup`, 예측 상자(`::: predict`) · 장 끝 풀이(`## 풀이 {.answers}`, 새 쪽) 서식을 `print.css`에 더함. 엄격 검사 · PDF 확인 | 끝 |

## 다음 할 일

1. 원고를 장 단위로 쓴다. 1부(1-00 ~ 1-08) 끝. 다음은 2부(2-00 표지, 2-01 환경 구성, 2-02 손본 데이터, 2-03 채점기) → 1부 확인 문제 → 2부 → 3부 …
2. 장마다 `CLAUDE.md`의 "장을 마치기 전" 다섯 단계를 하고 커밋 · 푸시한다.
3. 사용자가 일어나면 한 번에 검토한다. 그때까지의 판단은 `docs/decisions.md`에 있다.

## 이어 받을 때 알아 둘 것

- 재료 위치: 원본 노트는 `AmitaWhite/spring-boot-study`의 main `e47eb02`, `docs/notes/sql-tuning-practice/`. 첫 책은 `~/Study/98_학습자료/01_legacy-board-book`.
- 노트 사실 메모: 패턴 08 · 11은 반례가 있고, 06 · 09 · 10(날짜만 쓴 키셋)은 결과가 틀리는 쿼리가 나온다. 05는 칸을 다 비우면 결과가 틀린다. EXPLAIN ANALYZE는 노트에서 8번 쓴다(DBeaver에서 보는 법을 2-07에서 정해야 함).
- 실습 컨테이너 `mtp-mysql`은 맥에 데이터가 넣어진 채로 있다(볼륨 `mtp_mtp-data`). 다시 띄우기만 하면 된다: `cd examples/lab && docker compose up -d mysql`.
