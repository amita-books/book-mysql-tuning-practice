# HANDOFF — 이어 받는 세션이 먼저 읽을 파일

새 세션은 이 파일 → `CLAUDE.md` → `docs/outline.md` → `docs/decisions.md` 순서로 읽고 이어 간다. 책이 무엇이고 사용자가 무엇을 정했는지는 `BRIEF.md`에 있다.

## 지금 위치

- 로컬 폴더: `~/Study/98_학습자료/02_mysql-tuning-book`.
- 원격: https://github.com/amita-books/book-mysql-tuning-practice (public).
- 브랜치: `main`. 바로 커밋하고 묶음마다 푸시한다.
- 원고: 0 ~ 6부와 부록 9-00 ~ 9-04가 모두 있다. 사용자가 PDF를 읽고 수정을 지시하면 고친다.
- 실습 컨테이너: `mtp-mysql`. 데이터는 볼륨 `mtp_mtp-data`에 들어 있다(compose 프로젝트 이름이 `mtp`로 고정). 다시 띄우기만 하면 된다.

  ```text
  cd examples/lab && docker compose up -d mysql
  ```

  행 수 확인값: orders 750,000 · lineitem 2,999,671 · legacy_stock 60,000.

## 다음에 고칠 때 순서

1. 고친 장은 `CLAUDE.md`의 "장을 마치기 전" 단계를 거친다.
2. 서식만 바꿨으면 전체 `python3 book/build.py --strict`로 PDF를 만들어 쪽을 눈으로 본다. 쪽 그림은 Ghostscript로 그린다.

   ```text
   gs -q -dNOPAUSE -dBATCH -sDEVICE=png16m -r60 -dFirstPage=N -dLastPage=N -sOutputFile=pN.png book/build/book.pdf
   ```

3. `docs/decisions.md`의 "사용자 검토 반영"에 한 일과 이유를 적는다. 규칙이나 위치가 바뀌었으면 이 파일 · `CLAUDE.md` · `BRIEF.md`도 고친다.
4. 커밋 · 푸시.

## 릴리즈

- https://github.com/amita-books/book-mysql-tuning-practice/releases. 최신은 v1.1(230쪽)이다.
- 다음 릴리즈는 사용자가 말할 때 올린다. 전체 PDF를 엄격 빌드한 뒤 `mysql-tuning-practice-book-vX.Y.pdf`로 이름을 바꿔 올리고, 노트에 바뀐 점과 전체 쪽수를 적는다.

## 알아 둘 것

- 재료 위치: 원본 노트는 `AmitaWhite/spring-boot-study`의 main `e47eb02`, `docs/notes/sql-tuning-practice/`. 첫 책은 `~/Study/98_학습자료/01_legacy-board-book`.
- 독자 평가 보고서는 `reader-eval/`(git 제외)에 있다. 다음 평가 메모 방식은 `reader-eval/NEXT.md`.
- 폴더를 옮길 때는 `examples/lab`에서 `docker compose down` → 옮기기 → 새 위치에서 `docker compose up -d mysql`. 컨테이너가 폴더를 `/lab`으로 붙여 쓰기 때문이다.
