# 2-01 실습 환경의 구성

1-00에서는 명령 세 줄을 따라 쳤습니다. 이 장에서는 그 명령이 무엇을 했는지, 설정마다 왜 그렇게 두었는지 봅니다. 막혔을 때 어디를 보면 되는지 알게 되는 것이 목표예요.

## 1. 실습 폴더

```tree
examples/lab/
├── compose.yaml   컨테이너 둘의 설정 (MySQL, 데이터 생성기)
├── my.cnf         MySQL 설정
├── lab.sh         넣기 · 실행 · 재기 · 계획 보기
├── check.sh       채점기 (lab.sh check 가 부른다)
├── sql/           01 테이블 만들기 · 02 넣기 · 03 손보기
├── ch/            장마다의 쿼리 (ch/1-04/02-join-count.sql …)
├── before/        3부부터: 고치기 전 쿼리
├── answers/       답안 (먼저 풀고 나서 여세요)
├── work/          내 쿼리를 두는 곳
└── data/          생성기가 만든 파일 (저장소에는 없음)
```

## 2. 컨테이너 둘

`compose.yaml`에는 컨테이너가 두 개 적혀 있습니다.

| 이름 | 이미지 | 하는 일 | 언제 뜨나 |
| --- | --- | --- | --- |
| `mysql` | `mysql:8.0.46` | 연습용 MySQL. 컨테이너 이름은 `mtp-mysql` | `docker compose up -d mysql`부터 `down`까지 |
| `gen` | `uv` 공식 이미지 | TPC-H 생성기(`tpchgen-cli` 4.0.0)를 받아 돌림 | `docker compose run --rm gen` 할 때만. 끝나면 지워짐(`--rm`) |

두 컨테이너 모두 실습 폴더 전체를 컨테이너 안의 `/lab`에 연결해 둡니다. 그래서 생성기가 만든 파일이 내 PC의 `data/`에 생기고, 내가 `work/`에 저장한 쿼리를 MySQL 컨테이너 안의 채점기가 읽을 수 있어요.

`lab.sh`와 `check.sh`는 bash 스크립트이고, **MySQL 컨테이너 안에서** 돕니다. 명령이 늘 `docker compose exec mysql bash lab.sh …`로 시작하는 이유예요. `exec mysql`은 "떠 있는 `mysql` 컨테이너 안에서 실행하라"는 뜻입니다. 덕분에 Windows에 bash나 MySQL 클라이언트를 설치하지 않아도 돼요.

::: note
MySQL 버전을 `8.0.46`으로 못 박은 것은 이 책의 숫자를 그 버전에서 쟀기 때문입니다. 버전이 바뀌면 MySQL이 고르는 실행 계획이 달라질 수 있어요.
:::

## 3. 설정과 그 이유

`compose.yaml`과 `my.cnf`의 설정 중 숫자에 영향을 주는 것들입니다.

| 설정 | 값 | 이유 |
| --- | --- | --- |
| 포트 | `3311:3306` | 내 PC의 3311번으로 접속하면 컨테이너 안의 MySQL(3306번)로 이어집니다. 3306은 PC에 MySQL이 따로 설치되어 있으면 겹칠 수 있어 피했어요 |
| `innodb_buffer_pool_size` | 1G | MySQL이 데이터를 올려 두는 메모리의 크기. 연습 데이터와 인덱스가 다 들어가서, 시간을 "메모리에 다 올라간 상태"로 잽니다 |
| `mem_limit` | 1800m | 컨테이너가 PC의 메모리를 다 쓰지 않게 상한을 둡니다 |
| `performance_schema` | ON | 문장마다 시간과 읽은 행을 기록합니다. 채점기가 이 기록을 읽어요 |
| `local_infile` | ON | `load`가 파일을 테이블에 넣을 때 씁니다 |
| `skip-log-bin`, `innodb_flush_log_at_trx_commit = 2` | | 넣는 속도를 위한 것. **연습 전용이고 운영 DB에서는 이렇게 두지 않습니다** |
| `character-set-server` | `utf8mb4` | 글자를 저장하는 방식(문자셋). 다음 장에서 이 값이 다른 테이블이 나옵니다 |

MySQL 컨테이너는 메모리를 1.8GB까지 씁니다. Docker Desktop이 컨테이너에 줄 수 있는 메모리가 그보다 적으면 MySQL이 뜨지 않거나 도중에 멈출 수 있어요. 그럴 때는 Docker Desktop 설정에서 메모리를 늘립니다. 그 화면과, 메모리가 모자랄 때 실제로 어떤 증상이 나는지는 검증하지 못했습니다.

## 4. 끄기 · 다시 켜기 · 지우기

| 하고 싶은 것 | 명령 | 데이터 |
| --- | --- | --- |
| 끄기 | `docker compose down` | 남음 |
| 다시 켜기 | `docker compose up -d mysql` | 그대로 |
| 데이터까지 지우기 | `docker compose down -v` | **지워짐.** 다시 쓰려면 1-00의 ③(`load`)부터 |
| 생성 파일 지우기 | `data/` 폴더를 지움 | 다시 쓰려면 1-00의 ②부터 |
| 이미지까지 지우기 | `docker image rm mysql:8.0.46` 등 | 다시 받음(약 800MB) |

`-v`는 볼륨(1-00)까지 지우라는 뜻입니다. 한 번 지우면 되돌릴 수 없으니, 책을 다 볼 때까지는 `down`만 쓰세요.

## 5. 포트를 바꾸려면

3311 포트를 다른 프로그램이 쓰고 있으면 `compose.yaml`의 이 줄을 고칩니다.

```text
      - "3311:3306"
```

앞의 숫자만 바꿉니다(예: `"3312:3306"`). 그다음 `docker compose down`, `docker compose up -d mysql`로 다시 띄우고, DBeaver의 포트도 같은 숫자로 바꿔요. `lab.sh`와 채점기는 컨테이너 **안에서** MySQL에 접속하니 고칠 것이 없습니다.

## 6. 쿼리를 돌리는 세 가지 길

| 길 | 쓰는 때 |
| --- | --- |
| DBeaver에서 쿼리를 쓰고 실행 | 결과를 표로 보며 이것저것 해 볼 때 |
| `lab.sh file 파일` · `lab.sh q "SQL"` | 책의 쿼리 파일을 그대로 돌릴 때 |
| `lab.sh measure` · `explain` · `analyze` · `check` | 재고, 계획을 보고, 채점할 때 |

`lab.sh`를 인자 없이 부르면 명령 목록이 나옵니다.

```console
docker compose exec mysql bash lab.sh
```

## 할 수 있다

- [ ] 실습 환경의 컨테이너 두 개가 각각 무엇을 하는지 말할 수 있다.
- [ ] `lab.sh`가 왜 `docker compose exec mysql`로 시작하는지 안다.
- [ ] 끄기와 데이터까지 지우기를 구분해 쓸 수 있다.
- [ ] 포트가 겹칠 때 고칠 곳을 안다.
