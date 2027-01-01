# 1-00 실습 환경 띄우기

이 장에서는 명령 세 줄로 연습용 MySQL과 데이터를 준비하고, DBeaver로 접속해 첫 쿼리를 돌립니다. 왜 이렇게 하는지는 2부에서 다시 봐요. 지금은 따라 치기만 하면 됩니다.

## 이 장에서 할 것

1. 도구 세 가지를 확인합니다.
2. 실습 폴더를 내려받습니다.
3. MySQL을 띄우고, 연습 데이터를 만들어 넣습니다.
4. DBeaver로 접속해 쿼리 두 개를 돌립니다.

## 1. 도구 확인

| 도구 | 하는 일 | 확인하는 법 |
| --- | --- | --- |
| Docker Desktop | MySQL을 내 PC에 설치하지 않고, 컨테이너라는 칸막이 안에서 돌립니다 | 실행한 뒤 터미널에서 `docker version` |
| VS Code | 실습 폴더를 열고, 그 안의 터미널에서 명령을 칩니다 | 실행되는지 |
| DBeaver (Community) | MySQL에 접속해 쿼리를 쓰고 결과를 표로 봅니다 | 실행되는지 |

**컨테이너**는 프로그램 하나와 그 프로그램이 쓰는 파일을 묶어 다른 것과 섞이지 않게 돌리는 칸막이입니다. 이 책의 MySQL은 컨테이너 안에서 돌아서, 다 쓰고 지우면 PC에 아무것도 남지 않아요. 컨테이너를 만드는 틀은 **이미지**라고 합니다. 프로그램과 필요한 파일을 한 꾸러미로 묶어 둔 것으로, 처음 한 번 인터넷에서 받아 두면 그 틀로 컨테이너를 찍어 냅니다.

디스크는 넉넉히 4GB쯤 비워 두세요. 처음 한 번 받는 이미지(MySQL 약 800MB, 데이터 생성기 약 180MB)와 연습 데이터(약 520MB), MySQL에 넣은 데이터(약 1.2GB)가 들어갑니다.

::: warning
Docker Desktop은 실행해 두어야 합니다. 꺼져 있으면 아래 명령이 "Docker에 연결할 수 없다"는 오류로 멈춰요. Docker Desktop을 Windows에 설치하는 화면과 설정은 검증하지 못했습니다. 설치 안내를 따르세요.
:::

## 2. 실습 폴더 내려받기

1. 브라우저로 책의 저장소(`https://github.com/amita-books/book-mysql-tuning-practice`)를 엽니다.
2. **Code** 단추 → **Download ZIP**으로 내려받고, 압축을 풉니다. 풀면 `book-mysql-tuning-practice-main` 폴더가 생겨요.
3. VS Code에서 **File → Open Folder**로 압축을 푼 폴더 안의 `examples/lab` 폴더를 엽니다.
4. **Terminal → New Terminal**로 터미널을 엽니다. 터미널은 지금 연 `lab` 폴더에서 시작해요.

이 책의 명령은 모두 이 `lab` 폴더에서 칩니다. Windows의 PowerShell에서도, macOS의 터미널에서도 글자가 같아요.

::: note
메뉴 이름은 VS Code와 GitHub의 영어 화면 기준입니다. Windows에서 직접 확인하지는 못했습니다.
:::

## 3. 띄우고, 만들고, 넣기

명령은 세 줄입니다(①②③). 한 줄씩 치고, 끝날 때까지 기다린 뒤 다음 줄로 갑니다.

**① MySQL 띄우기**

```console
docker compose up -d mysql
```

처음이면 MySQL 이미지를 받느라 몇 분 걸립니다. 끝에 이런 줄이 보이면 됩니다(앞뒤 줄은 PC마다 다를 수 있어요).

```text
 Container mtp-mysql Started
```

`docker compose`는 실습 폴더의 설정 파일(`compose.yaml`)에 적힌 컨테이너를 다루는 명령이고, `up`은 띄우기예요. `-d`는 컨테이너를 뒤에서 돌게 두고 터미널은 바로 돌려받으라는 뜻입니다. 그래서 명령이 끝나도 MySQL은 계속 떠 있어요.

MySQL은 뜬 뒤에도 처음 한 번 자기 준비를 하느라 30초쯤 더 걸려요. 다음 명령은 1분쯤 기다렸다가 칩니다.

**② 연습 데이터 만들기**

```console
docker compose run --rm gen
```

`run`은 컨테이너를 한 번 돌리고, `--rm`은 끝나면 그 컨테이너를 지우라는 뜻입니다. 데이터 생성기를 담은 컨테이너가 잠깐 떠서, `data/sf0.5/` 폴더에 테이블마다 파일을 만들고 사라집니다. 끝에 파일마다 줄 수가 나와요.

```text
    75000 data/sf0.5/customer.tbl
  2999671 data/sf0.5/lineitem.tbl
       25 data/sf0.5/nation.tbl
   750000 data/sf0.5/orders.tbl
   100000 data/sf0.5/part.tbl
   400000 data/sf0.5/partsupp.tbl
        5 data/sf0.5/region.tbl
     5000 data/sf0.5/supplier.tbl
  4329701 total
```

**③ MySQL에 넣기**

```console
docker compose exec mysql bash lab.sh load
```

`exec mysql`은 떠 있는 `mysql` 컨테이너 안에서 뒤의 명령을 돌리라는 뜻이고, `bash lab.sh load`는 실습 폴더에 든 명령 모음 파일(스크립트) `lab.sh`의 `load`(넣기)를 실행하라는 뜻이에요. 이 책의 실습 명령은 거의 다 `docker compose exec mysql bash lab.sh ...` 모양입니다. 자세히는 2-01에서 봐요.

::: predict
주문 75만 건, 주문 줄 300만 건을 넣습니다. 몇 초쯤 걸릴까요?

내 예측: ______________ 초
:::

다 넣으면 테이블마다 행 수가 나옵니다.

```text
[1/3] 테이블 만들기
[2/3] 데이터 넣기 (SF 0.5)
      43초
[3/3] 손보기 (03_fix.sql)
      74초
+--------------+---------+
| t            | n       |
+--------------+---------+
| region       |       5 |
| nation       |      25 |
| supplier     |    5000 |
| customer     |   75000 |
| part         |  100000 |
| partsupp     |  400000 |
| orders       |  750000 |
| lineitem     | 2999671 |
| legacy_stock |   60000 |
+--------------+---------+
```

초는 검증 환경에서 잰 값이라 PC마다 다릅니다. 행 수는 같아야 해요. 다르면 장 끝 "막힐 때"를 보세요. "손보기"에서 무엇을 바꿨는지는 2부에서 봅니다.

## 4. DBeaver로 접속하기

DBeaver에서 새 연결(**Database → New Database Connection**)을 만들고 **MySQL**을 고릅니다. 칸은 이렇게 채웁니다.

| 칸 | 값 |
| --- | --- |
| Server Host | `127.0.0.1` |
| Port | `3311` |
| Database | `tpch` |
| Username | `root` |
| Password | `practice` |

`127.0.0.1`은 "이 PC 자신"을 가리키는 주소예요. `3311`은 **포트**, 곧 한 PC 안에서 프로그램마다 따로 쓰는 문 번호로, 이 PC의 3311번 문이 컨테이너 안의 MySQL로 이어집니다(2-01). `tpch`는 연습 데이터가 든 데이터베이스 이름이고, `root`는 MySQL의 관리자 사용자 이름입니다.

- 처음 접속하면 DBeaver가 MySQL 드라이버(DBeaver가 MySQL과 말을 주고받게 해 주는 부품)를 내려받겠냐고 묻습니다. 받습니다.
- 접속할 때 `Public Key Retrieval is not allowed`라는 오류가 나면, 연결 설정의 **Driver properties**에서 `allowPublicKeyRetrieval`을 `true`로 바꿉니다. MySQL 8의 기본 로그인 방식과 드라이버 설정 사이에서 흔히 나는 오류예요.
- 비밀번호 `practice`는 이 연습 환경 전용입니다. 실제 서버의 비밀번호는 이렇게 쓰지 않아요.

::: note
DBeaver의 메뉴 이름과 화면, 위의 오류가 Windows에서 실제로 나는지는 검증하지 못했습니다. 접속 값(호스트 · 포트 · DB · 사용자 · 비밀번호)은 검증 환경에서 `mysql` 클라이언트로 확인했습니다.
:::

## 5. 첫 쿼리

DBeaver에서 SQL 편집기를 열고(**SQL Editor → New SQL script**), 아래 쿼리를 적은 뒤 실행합니다(쿼리에 커서를 두고 `Ctrl+Enter`).

```{.sql file="examples/lab/ch/1-00/01-count-orders.sql"}
-- 1-00 첫 쿼리: 주문이 모두 몇 건인가
SELECT COUNT(*) FROM orders;
```

첫 줄처럼 `--`(빼기 두 개와 빈칸)로 시작하는 줄은 **주석**입니다. 사람이 읽으라고 적은 설명이라 MySQL은 실행하지 않아요. 이 책의 쿼리 파일은 첫 줄에 주석으로 장과 내용을 적어 둡니다.

::: predict
결과는 몇일까요? 3절에서 본 숫자 중에 있어요.

내 예측: ______________
:::

`COUNT(*)`는 "행이 몇 개인지 세어라"라는 뜻입니다. 1-03에서 자세히 봐요. 하나 더 돌립니다.

```{.sql file="examples/lab/ch/1-00/02-first-orders.sql"}
-- 1-00 두 번째 쿼리: 주문 다섯 건만 보기
SELECT o_orderkey, o_custkey, o_orderdate, o_totalprice
  FROM orders
 LIMIT 5;
```

`LIMIT 5`는 결과에서 앞의 다섯 행만 보여 달라는 뜻이에요. 결과는 풀이 2에 있습니다.

이 책의 쿼리 파일은 모두 실습 폴더의 `ch/` 아래에 장 번호별로 있습니다. DBeaver에 직접 쳐도 되고, 터미널에서 파일로 돌려도 됩니다.

```console
docker compose exec mysql bash lab.sh file ch/1-00/01-count-orders.sql
```

## 6. 끄고 다시 켜기

| 하고 싶은 것 | 명령 |
| --- | --- |
| 끄기 (데이터는 남습니다) | `docker compose down` |
| 다시 켜기 | `docker compose up -d mysql` |

데이터는 Docker가 관리하는 저장 공간(볼륨)에 남아서, 다시 켜면 ②, ③을 하지 않아도 됩니다. 데이터까지 지우는 법은 2부에서 봐요.

## 막힐 때

| 증상 | 확인할 것 |
| --- | --- |
| `Cannot connect to the Docker daemon` 같은 오류 | Docker Desktop이 실행 중인가 |
| `port is already allocated` · `3311` 이 이미 쓰인다는 오류 | 다른 프로그램이 3311 포트를 쓰고 있다. 그 프로그램을 끄거나 2부의 포트 바꾸기를 본다 |
| ③에서 `데이터가 없습니다` | ②를 먼저 했는가, `lab` 폴더에서 쳤는가 |
| ③이 바로 오류로 끝남 | ①을 하고 1분이 지났는가. MySQL이 아직 준비 중일 수 있다 |
| 행 수가 3절 표와 다름 | ②를 다시 하고 ③을 다시 한다. ③은 테이블을 새로 만들고 넣는다 |

## 할 수 있다

- [ ] 실습 폴더에서 MySQL을 띄우고 끌 수 있다.
- [ ] DBeaver로 `127.0.0.1:3311`의 `tpch`에 접속할 수 있다.
- [ ] 쿼리를 DBeaver에서, 또 터미널에서 파일로 돌릴 수 있다.

## 풀이 {.answers}

### 풀이 1 — 넣는 데 걸린 시간

검증 환경에서는 넣기 43초, 손보기 74초로 모두 약 2분이었습니다. 데이터를 넣는 것보다, 넣은 뒤 열을 더하고 인덱스를 만드는 "손보기"가 더 오래 걸렸어요. 인덱스를 만들 때는 75만 행, 300만 행을 다시 다 읽어서 정렬하기 때문입니다. 인덱스는 1-06에서 배웁니다.

### 풀이 2 — 첫 쿼리 두 개의 결과

첫 쿼리:

| COUNT(*) |
| ---: |
| 750000 |

두 번째 쿼리:

| o_orderkey | o_custkey | o_orderdate | o_totalprice |
| ---: | ---: | --- | ---: |
| 1 | 18451 | 1996-01-02 | 193738.97 |
| 2 | 39001 | 1996-12-01 | 41419.39 |
| 3 | 61657 | 1993-10-14 | 208403.57 |
| 4 | 68389 | 1995-10-11 | 30234.04 |
| 5 | 22243 | 1994-07-30 | 149065.30 |

두 번째 결과는 내 화면과 순서가 다를 수도 있습니다. `LIMIT`만 쓰고 순서를 정하지 않으면, MySQL은 어느 다섯 행을 보여 줄지 약속하지 않아요. 순서를 정하는 법은 다음 장에서 봅니다.
