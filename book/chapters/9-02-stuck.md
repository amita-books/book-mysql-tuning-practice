# 9-02 막힐 때

증상 → 확인할 것 → 흔한 원인 순서로 적었습니다. 오류 문장은 검증 환경에서 직접 낸 것이고, Windows에서만 나는 증상은 그 줄에 "검증하지 못함"이라고 적었어요.

## 띄우기 · 넣기

| 증상 | 확인할 것 | 흔한 원인 |
| --- | --- | --- |
| `Cannot connect to the Docker daemon` 같은 오류 | Docker Desktop이 실행 중인가 | Docker Desktop을 켜지 않았음 (검증하지 못함) |
| `no configuration file provided: not found` | 지금 폴더가 `examples/lab`인가 | 다른 폴더에서 `docker compose`를 쳤음 |
| `port is already allocated` · 3311이 이미 쓰인다는 오류 | 다른 프로그램이 3311을 쓰는가 | 그 프로그램을 끄거나, 2-01 5절대로 포트를 바꿈 |
| `load`에서 `데이터가 없습니다. 먼저: docker compose run --rm gen` | `data/sf0.5/`에 `.tbl` 파일이 있는가 | `gen`을 하지 않았거나 다른 폴더에서 했음 |
| `load`가 바로 오류로 끝남 | `up` 하고 1분이 지났는가 | MySQL이 아직 준비 중 |
| 행 수가 1-00 표와 다름 | `gen`을 다시 하고 `load`를 다시 한다 | 데이터 파일이 덜 만들어졌음 |

## 돌리기 · 채점

| 증상 | 확인할 것 | 흔한 원인 |
| --- | --- | --- |
| `파일이 없습니다: work/…` (`check`) | 파일 이름과 폴더 | `work/` 아래에 저장하지 않았음, 이름 오타 |
| `No such file or directory` (`file` · `explain` 등) | 경로가 `examples/lab` 기준인가 | `ch/3-01/…`처럼 실습 폴더 기준으로 써야 함 |
| `답안이 없습니다: answers/…` | 문제 번호 | `check 1`이 아니라 `check 01`, 섞인 문제는 `m3a`처럼 |
| `ERROR 1064 … near '…'` | `near` 뒤의 글자 | 오타, 빠진 쉼표, 따옴표 짝 |
| `check`가 "다름"인데 숫자는 같아 보임 | 열 수 · 열 순서 · 정렬 | 요구에 없는 열을 더 냈거나, `ORDER BY`를 빠뜨렸음 |
| 내 숫자가 책과 많이 다름 | 같은 쿼리를 두세 번 재 본다 | 첫 실행은 디스크에서 읽어 느림. PC마다 시간은 다르고, 읽은 행은 같아야 함 |
| `EXPLAIN`의 `rows`가 책과 조금 다름 | 통계를 다시 모았는가 | `ANALYZE TABLE`이나 인덱스 추가 뒤 추정치가 움직임(6-01). 결과와 읽은 행이 같으면 괜찮음 |
| 뒤의 장 계획이 책과 다름 | `SHOW INDEX FROM orders` | 6-01의 실험 인덱스를 지우지 않았음 → `ch/6-01/03-drop.sql` |

## 줄 끝(CRLF)

Windows 편집기는 줄 끝을 CRLF(`\r\n`)로 저장하기도 합니다.

- **쿼리 파일(`.sql`)**: `lab.sh`가 읽을 때 `\r`을 떼어 내니 그대로 돌아요. 검증 환경에서 CRLF로 저장한 파일을 `measure` · `check`로 돌려 확인했습니다.
- **스크립트(`.sh`)**: 레포의 `.gitattributes`가 `.sh` · `.sql`을 LF로 받게 해 둡니다. 그래도 `lab.sh`를 편집기에서 열어 CRLF로 다시 저장하면 컨테이너 안의 bash가 `$'\r': command not found` 같은 오류를 낼 수 있어요(검증하지 못함). VS Code 오른쪽 아래의 `CRLF`를 눌러 `LF`로 바꿔 저장합니다.

## DBeaver

DBeaver 화면은 검증하지 못했습니다. 접속 값은 1-00 4절에 있어요.

| 증상 | 확인할 것 |
| --- | --- |
| `Public Key Retrieval is not allowed` | 연결 설정 Driver properties의 `allowPublicKeyRetrieval`을 `true`로 |
| 접속이 거부됨 | 포트 `3311`, 호스트 `127.0.0.1`, MySQL이 떠 있는가(`docker compose ps`) |
| 테이블이 안 보임 | Database 칸이 `tpch`인가 |
| `EXPLAIN ANALYZE` 결과가 한 칸에 길게 나옴 | 터미널의 `lab.sh analyze`로 본다(1-07) |
