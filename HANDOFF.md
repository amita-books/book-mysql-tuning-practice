# HANDOFF — 이어 받는 세션이 먼저 읽을 파일

새 세션은 이 파일 → `BRIEF.md` 순서로 읽고 이어 간다. 일이 한 묶음 끝날 때마다 이 파일을 고치고 커밋 · 푸시한다.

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
| 2026-12-31 | 구성안 질문 2 ~ 5의 답 반영(decisions.md, outline 2절 이야기 줄기 · 8절) | 끝. **질문 1(1부 · 2부 순서)은 답의 뜻을 확인 중** |

## 다음 할 일

1. **outline 8절 질문 1의 답을 받는다.** 답은 "앞에 둬"였고, 다리 부를 앞에 두라는 뜻인지 실습 준비를 앞에 두라는 뜻(지금 안)인지 확인하는 중이다. 다리 부가 앞이면 2부 예제를 독자가 직접 돌리지 못하는 문제(환경이 뒤에 옴)를 어떻게 풀지 함께 정한다. 답을 받으면 outline 1 · 2절과 decisions.md를 고치고 구성안 전체 승인을 받는다.
2. **본문은 구성안 승인 전까지 쓰지 않는다.**
3. 승인 뒤 (BRIEF 8절 4): 환경부터.
   - `book-template`을 가져와 빌드 도구를 놓는다(`book/build.py`, `docs/build-book.md`). 첫 책 `CLAUDE.md`처럼 이 책의 `CLAUDE.md`를 쓴다(7단 공통 구조는 빼고 outline의 리듬으로).
   - 노트 `lab/`을 `examples/lab/`(이름은 그때 정함)으로 옮기고 outline 5절대로 컨테이너용으로 바꾼다: `md5` → `md5sum`, `.gitattributes`, 데이터 생성 컨테이너, `work/` 폴더.
   - 맥에서 컨테이너 채점기로 노트 숫자가 다시 나오는지 확인한다.
4. 그다음 장을 하나씩. 한 장이 끝나면 멈추고 검토를 받는다.

## 이어 받을 때 알아 둘 것

- 재료 위치: 원본 노트는 `AmitaWhite/spring-boot-study`의 main `e47eb02`, `docs/notes/sql-tuning-practice/`. 첫 책은 `~/Study/98_학습자료/01_legacy-board-book`.
- 노트 사실 메모: 패턴 08 · 11은 반례가 있고, 06 · 09 · 10(날짜만 쓴 키셋)은 결과가 틀리는 쿼리가 나온다. 05는 칸을 다 비우면 결과가 틀린다. EXPLAIN ANALYZE는 노트에서 8번 쓴다(DBeaver에서 보는 법을 2-07에서 정해야 함).
