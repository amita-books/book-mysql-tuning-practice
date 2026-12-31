# 9-01 실습 명령 모음

모든 명령은 실습 폴더 `examples/lab`에서 칩니다. Windows의 PowerShell, macOS의 터미널 모두 같아요.

## 띄우기 · 만들기 · 넣기 (처음 한 번)

| 하는 일 | 명령 | 이 책에서 |
| --- | --- | --- |
| MySQL 띄우기(포트 3311) | `docker compose up -d mysql` | 1-00 |
| TPC-H 데이터 만들기(SF 0.5) | `docker compose run --rm gen` | 1-00, 2-02 |
| 넣기 + 손보기 + 행 수 | `docker compose exec mysql bash lab.sh load` | 1-00, 2-02 |

## 돌리기 · 재기 · 채점

아래 표의 `lab.sh …`는 모두 `docker compose exec mysql bash lab.sh …`의 줄임입니다.

| 하는 일 | 명령 | 이 책에서 |
| --- | --- | --- |
| 명령 목록 | `lab.sh` | 2-01 |
| 테이블별 행 수 | `lab.sh counts` | 1-00 |
| SQL 한 줄 | `lab.sh q "SELECT …"` | 2-01 |
| 파일 하나 실행 | `lab.sh file ch/3-01/01-….sql` | 1-00 |
| 실행 계획과 경고 | `lab.sh explain 파일.sql` | 1-07, 3-02 |
| 실제로 돌리며 계획 보기 | `lab.sh analyze 파일.sql` | 1-07 |
| 결과 행 수 · 시간 · 읽은 행 | `lab.sh measure 파일.sql` | 1-06, 2-03 |
| 답안과 맞춰 보기 | `lab.sh check 번호 work/파일.sql` | 2-03 |

`check`의 번호는 `answers/` 아래 파일 이름입니다. 패턴 문제는 `01` ~ `15`, 섞인 문제는 `m3a` · `m5c` · `e4`처럼 씁니다.

## 끄기 · 지우기

| 하는 일 | 명령 | 데이터 |
| --- | --- | --- |
| 끄기 | `docker compose down` | 남음 |
| 다시 켜기 | `docker compose up -d mysql` | 그대로 |
| 데이터까지 지우기 | `docker compose down -v` | **지워짐.** 다시 쓰려면 `load`부터 |
| 만든 데이터 파일 지우기 | `data/` 폴더를 지움 | 다시 쓰려면 `gen`부터 |
| 이미지까지 지우기 | `docker image rm mysql:8.0.46` 등 | 다시 받음(약 800MB) |

## 실습 DB를 바꾸는 파일

대부분의 파일은 읽기만 합니다. 아래 파일은 DB를 바꾸니, 끝나면 되돌리세요.

| 파일 | 바꾸는 것 | 되돌리기 |
| --- | --- | --- |
| `ch/6-01/02-invisible.sql` | `orders`에 보이지 않는 인덱스를 더함 | `ch/6-01/03-drop.sql` |

데이터가 이상해졌다고 느끼면 `lab.sh load`로 다시 넣습니다. 테이블을 새로 만들고 넣으니 처음 상태로 돌아가요.
