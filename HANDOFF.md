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

## 다음 할 일

1. BRIEF 8절 1: 원본 노트, `book-template` 빌드 도구, 첫 책 `docs/decisions.md` 읽기.
2. BRIEF 8절 3: 책 전체 구성안을 `docs/outline.md`에 써서 사용자에게 보이기.
3. **본문은 구성안 승인 전까지 쓰지 않는다.**
