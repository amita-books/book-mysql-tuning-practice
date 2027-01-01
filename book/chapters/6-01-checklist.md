# 6-01 느린 쿼리를 받았을 때

3부부터 5부까지 서른 문제 가까이 풀었습니다. 이 장은 그것을 **보는 순서**로 묶어요. 실무에서 느린 쿼리를 받으면 장 이름이 붙어 있지 않으니, 무엇부터 볼지 정해 두면 덜 헤맵니다.

## 1. 보는 순서

| 순서 | 볼 것 | 이 책에서 |
| ---: | --- | --- |
| 1 | `SELECT VERSION();`(MySQL 버전을 돌려주는 함수)으로 버전을 봅니다. 8.0.14 미만이면 `LATERAL`, 8.0.18 미만이면 `EXPLAIN ANALYZE`를 쓸 수 없어요 | 4-01, 1-07 |
| 2 | 테이블 특성을 봅니다. 한 행이 무엇인지, `NULL`이 어디 있는지, 값이 몰렸는지, 인덱스와 문자셋은 무엇인지 | 2-02 |
| 3 | `explain`으로 계획을 보고, **경고**를 읽습니다. `possible_keys`에는 있는데 `key`가 비었으면 경고부터 | 3-02 |
| 4 | `analyze`로 실제 행 수와 반복 횟수(`loops`)를 봅니다. 짐작과 실제가 크게 다른 곳을 의심해요 | 1-07, 5-02 |
| 5 | `WHERE`에서 인덱스 열이 가공되거나 바뀌지 않는지 봅니다. 함수 · 계산 · 숨은 변환 · `IFNULL` | 3부 |
| 6 | **결과가 맞는지**부터 봅니다. `NULL`, 같은 값, 짝이 없는 행 | 4-01, 4-03, 4-05 |
| 7 | `LIMIT`이 있는데 읽는 행이 많으면 정렬과 페이지를 봅니다 | 4-04, 5-02 |
| 8 | 집계가 조인보다 먼저인지, 조건이 집계보다 먼저인지 봅니다 | 5-03 |
| 9 | 필요한 만큼만 읽는지 봅니다. 있는지만 물을 때, 쓰지 않는 열 | 5-01 |
| 10 | 고친 뒤 다시 재고, **결과가 같은지** 비교합니다. 채점기가 하는 일이에요 | 2-03 |
| 11 | 쿼리로 안 되면 인덱스를 제안합니다 | 이 장 2절 |

이 책에서 직접 본 것 가운데 꼭 기억할 것을 다시 모으면 이렇습니다.

- **결과가 틀린 고침보다 결과를 맞추는 일이 먼저입니다.** `NOT IN`의 0행(4-01), 같은 날의 주문(4-01), `LEFT JOIN`의 `COUNT(*)`(4-03), `WHERE`에 둔 오른쪽 조건(4-05), 비회원 주문 묶음(5-03)은 모두 오류 없이 틀렸어요.
- **같은 고침도 데이터와 계획에 따라 효과가 다릅니다.** 4-02의 `EXISTS`는 2배 빨랐지만 4-05 m4b에서는 거의 같았고, 5-01에서 맞는 행이 없으면 `EXISTS`가 조금 느렸어요. 고친 뒤에는 늘 다시 잽니다.
- **순서를 고정하는 힌트는 조건이 바뀌면 크게 느려질 수 있습니다.** 5-02의 `STRAIGHT_JOIN`은 고객이 한 명이 되자 0.68 ms가 2715.22 ms가 됐어요.
- **읽은 행이 일을 다 세지 못할 때가 있습니다.** 파생 테이블 · `LATERAL` 안쪽은 덜 세어지고(2-03), 테이블 본체에 다녀오는 일은 따로 세어지지 않아요(5-04 m5b). 시간과 `analyze`를 함께 봅니다.

## 2. 인덱스 제안하기

쿼리를 고쳐서 안 되는 경우가 있습니다. 조건 열에 인덱스가 아예 없을 때예요. 5-01 첫 기능의 요구를 "건수까지 꼭 필요하다"로 바꿔 봅니다. 이제 `EXISTS`로 멈출 수 없어요.

```{.sql file="examples/lab/ch/6-01/01-exact-count.sql"}
-- 6-01 정확한 건수가 꼭 필요한 경우 (5-01 첫 기능을 바꾼 요구)
SELECT COUNT(*)
  FROM orders
 WHERE o_clerk = 'Clerk#000000123'
   AND o_orderdate >= '1997-01-01';
```

검증 환경에서 291.73 ~ 293.47 ms, 읽은 행 750,000이었습니다(`type: ALL`). `o_clerk`에 인덱스가 없으니 다 읽을 수밖에 없어요.

운영 DB의 인덱스는 대개 개발자가 직접 만들지 않습니다. DB를 맡은 사람(DBA)이 바로 판단할 수 있게 **숫자**를 들고 갑니다.

### 제안서 틀

| 항목 | 쓸 내용 | 예시 |
| --- | --- | --- |
| 대상 SQL | 이 SQL을 부르는 곳과 실제 SQL | 담당자 화면의 건수 조회 |
| 호출 빈도 | 하루 몇 번, 또는 통계(3절) | 담당자 화면을 열 때마다 1번(가정) |
| 지금 계획 | `explain` · `analyze` 결과 | `type: ALL`, 75만 행, 약 292 ms |
| 읽는 행 / 돌려주는 행 | 읽은 행 대 결과 | 750,000 / 조건에 맞는 187행 |
| 제안 인덱스 | 만드는 문장과 열 순서의 이유 | `(o_clerk, o_orderdate)` — 같음 조건 열이 앞, 범위 조건 열이 뒤(4절) |
| 기대 효과 | 실제로 잰 근거(아래) | 인덱스만 읽음, 약 0.5 ms, 읽은 행 187 |
| 비용 | 크기, 쓰기 부담, 기존 인덱스와 겹치는지 | 약 23.6MB(기본 키 120.6MB), 주문을 넣을 때마다 인덱스 하나를 더 고침 |

### 만들지 않고 효과를 재는 법: 보이지 않는 인덱스

MySQL 8의 **보이지 않는 인덱스**(`INVISIBLE`)는 만들어 두어도 옵티마이저가 쓰지 않습니다. 내 세션에서만 보이게 켜고 재면, 다른 쿼리에 영향을 주지 않고 효과를 볼 수 있어요. **세션**은 MySQL에 한 번 접속해서 끊을 때까지를 말합니다. `SET SESSION`으로 바꾼 설정은 그 접속에만 들고, 접속이 끝나면 사라져요. 운영 DB에서 해 볼 일은 아니고, 검증 DB나 이 책 같은 실습 DB에서 합니다.

::: warning
아래 파일은 실습 DB의 `orders`에 인덱스를 더합니다. 끝나면 꼭 `03-drop.sql`로 지우세요. 지우지 않으면 뒤의 문제들 계획이 이 책과 달라질 수 있습니다.
:::

```{.sql file="examples/lab/ch/6-01/02-invisible.sql"}
-- 6-01 보이지 않는 인덱스로 효과 재기 (실습 DB에서만 하세요)
-- 1. 보이지 않게 만듭니다
ALTER TABLE orders
  ADD INDEX idx_orders_clerk_date (o_clerk, o_orderdate) INVISIBLE;
-- 2. 그냥 보면 쓰지 않습니다
EXPLAIN SELECT COUNT(*) FROM orders
 WHERE o_clerk = 'Clerk#000000123' AND o_orderdate >= '1997-01-01';
-- 3. 내 세션에서만 보이게 켜고 다시 봅니다
SET SESSION optimizer_switch = 'use_invisible_indexes=on';
EXPLAIN SELECT COUNT(*) FROM orders
 WHERE o_clerk = 'Clerk#000000123' AND o_orderdate >= '1997-01-01';
-- 4. 인덱스 크기(페이지 수 × 16KB)
SELECT index_name, ROUND(stat_value * 16 / 1024, 1) AS size_mb
  FROM mysql.innodb_index_stats
 WHERE database_name = 'tpch' AND table_name = 'orders'
   AND stat_name = 'size'
 ORDER BY index_name;
```

```console
docker compose exec mysql bash lab.sh file ch/6-01/02-invisible.sql
docker compose exec mysql bash lab.sh file ch/6-01/04-measure-on.sql
docker compose exec mysql bash lab.sh file ch/6-01/03-drop.sql
```

`lab.sh`는 부를 때마다 MySQL에 새로 접속하고, 끝나면 끊습니다. 그래서 02에서 `SET SESSION`으로 켠 설정은 02가 끝나면 사라지고, 04까지 남지 않아요(검증 환경에서 `lab.sh q`를 두 번 불러 확인했습니다). 04는 첫 줄에서 다시 켜고 잽니다.

```{.sql file="examples/lab/ch/6-01/04-measure-on.sql"}
-- 6-01 보이지 않는 인덱스를 내 세션에서 켜고 재기
SET SESSION optimizer_switch = 'use_invisible_indexes=on';
SELECT COUNT(*)
  FROM orders
 WHERE o_clerk = 'Clerk#000000123'
   AND o_orderdate >= '1997-01-01';
-- 방금 SELECT가 읽은 행과 걸린 시간
SELECT ROWS_EXAMINED, ROUND(TIMER_WAIT / 1e9, 2) AS ms
  FROM performance_schema.events_statements_history
 WHERE THREAD_ID = PS_CURRENT_THREAD_ID()
   AND SQL_TEXT LIKE 'SELECT COUNT(*)%'
 ORDER BY EVENT_ID DESC
 LIMIT 1;
```

`performance_schema`는 MySQL이 문장마다 걸린 시간 · 읽은 행 같은 실행 기록을 모아 두는 곳이에요(2-03). `PS_CURRENT_THREAD_ID()`는 지금 내 접속의 번호를 돌려주는 함수라, 내 세션이 방금 돌린 문장만 고를 수 있습니다. 시간(`TIMER_WAIT`)은 피코초(1조분의 1초) 단위라 `1e9`(10억)로 나눠 ms로 바꿔요.

검증 환경의 결과입니다.

| | `type` | `key` | `rows` | Extra |
| --- | --- | --- | ---: | --- |
| 2. 그냥 볼 때 | ALL | NULL | 743102 | Using where |
| 3. 세션에서 켰을 때 | range | idx_orders_clerk_date | 187 | Using where; Using index |

`04-measure-on.sql`은 이렇게 세션에서 인덱스를 켠 채 건수 쿼리를 돌리고, 읽은 행과 시간을 `performance_schema`에서 꺼냅니다. 네 번 돌려 읽은 행 187 · 0.48 ~ 0.60 ms였어요. 인덱스 크기는 23.6MB로(InnoDB는 데이터를 16KB짜리 **페이지**에 나눠 담아서, 크기를 페이지 수 × 16KB로 셉니다. 4-04의 화면 페이지와는 다른 뜻이에요), 기본 키(테이블 본체) 120.6MB의 5분의 1쯤입니다.

효과가 확인되면 DBA가 `ALTER TABLE orders ALTER INDEX idx_orders_clerk_date VISIBLE;`로 모두에게 보이게 합니다. 이 책에서는 재고 나서 `03-drop.sql`로 지웠고, 지운 뒤 3부 첫 문제의 계획과 추정 행 수(743,102)가 그대로인 것을 확인했어요.

## 3. 근거 모으기: 어떤 쿼리가 얼마나 도는지

권한이 있으면 `performance_schema`의 다이제스트 요약으로 "얼마나 자주 · 얼마나 오래 · 얼마나 읽는지"를 한 번에 볼 수 있습니다. 다이제스트는 값만 다르고 모양이 같은 SQL을 하나로 묶은 통계예요.

```{.sql file="examples/lab/ch/6-01/05-digest.sql"}
-- 6-01 같은 모양의 SQL을 묶은 통계 (performance_schema 다이제스트)
SELECT LEFT(DIGEST_TEXT, 34)                     AS sql_start,
       COUNT_STAR                                AS calls,
       ROUND(AVG_TIMER_WAIT / 1e9, 1)            AS avg_ms,
       ROUND(SUM_ROWS_EXAMINED / COUNT_STAR)     AS examined,
       ROUND(SUM_ROWS_SENT / COUNT_STAR)         AS sent
  FROM performance_schema.events_statements_summary_by_digest
 WHERE SCHEMA_NAME = 'tpch'
   AND DIGEST_TEXT LIKE 'SELECT COUNT ( * ) > ? AS `has_row`%'
 ORDER BY SUM_TIMER_WAIT DESC
 LIMIT 3;
```

`COUNT_STAR`는 돌린 횟수, `SUM_ROWS_EXAMINED` · `SUM_ROWS_SENT`는 읽은 행 · 돌려준 행의 합입니다. `DIGEST_TEXT`에서는 값 자리가 `?`로 바뀌어 있고, 백틱(`` ` ``)은 이름을 감싸는 표시예요.

이 책을 쓰면서 5-01과 5-04를 여러 번 채점한 뒤의 결과입니다. `calls`는 돌린 횟수라 내 화면과 다를 거예요.

```text
+------------------------------------+-------+--------+----------+------+
| sql_start                          | calls | avg_ms | examined | sent |
+------------------------------------+-------+--------+----------+------+
| SELECT COUNT ( * ) > ? AS `has_row |    28 |  289.6 |   750000 |    1 |
| SELECT COUNT ( * ) > ? AS `has_row |    14 |   45.1 |    51819 |    1 |
+------------------------------------+-------+--------+----------+------+
```

첫 줄은 5-01의 담당자 쿼리, 둘째 줄은 5-04 m5a의 공급자 쿼리입니다. 1행을 돌려주려고 평균 75만 행을 읽는다는 것이 한 줄에 보여요. 조회 권한이 없으면 DBA에게 "이 SQL의 다이제스트 통계를 볼 수 있을까요"라고 묻는 데서 시작합니다.

## 4. 열 두 개 이상으로 만든 인덱스의 열 순서

- **같음(`=`) 조건 열을 앞에, 범위 조건(`>` · `<` · `BETWEEN` · `LIKE 'abc%'`) 열을 뒤에** 둡니다. 범위 조건 뒤의 열은 범위를 좁히는 데 쓰이지 못해요. 5-01 둘째 기능에서 `(o_custkey, o_orderdate)`에 `o_custkey BETWEEN 1 AND 15000`을 걸자, 주문일 조건은 좁히는 데 쓰이지 못하고 146,009항목을 훑으며 걸렀습니다(결과는 35,082행).
- **정렬까지 인덱스로 처리하려면 같음 조건 다음에 정렬 열**을 둡니다. `WHERE o_orderstatus = 'P' ORDER BY o_orderdate`에는 `(o_orderstatus, o_orderdate)`가 맞아요. 5-04 m5b의 `idx_orders_status_date`가 이 모양이라 정렬이 없었습니다.
- **자주 읽는 열을 뒤에 더 붙이면 커버링**이 됩니다(5-01). 대신 인덱스가 커지고 쓰기 비용이 늘어요.
- **기존 인덱스와 앞부분이 같으면 합칠 수 있는지** 봅니다. `(a)`가 있는데 `(a, b)`를 만들면 `(a)`는 대개 필요 없어져요. 새 인덱스 대신 기존 인덱스 뒤에 열을 붙이자고 제안할 수도 있습니다.
- **값 종류가 적다고 무조건 나쁜 것은 아닙니다.** 주문 상태는 값이 셋뿐이지만 `P`(2.6%)를 찾을 때는 인덱스가 제 몫을 해요(1-06 7절). 어떤 값으로 찾는지가 중요합니다.

## 할 수 있다

- [ ] 느린 쿼리를 받으면 버전 → 테이블 특성 → 계획 · 경고 → 결과 → 패턴 순서로 볼 수 있다.
- [ ] 고친 뒤 결과가 같은지와 계획 · 시간을 다시 확인할 수 있다.
- [ ] 숫자(빈도 · 지금 시간 · 읽는 행 대 돌려주는 행 · 기대 효과 · 비용)로 인덱스 제안서를 쓸 수 있다.
- [ ] 보이지 않는 인덱스로 다른 쿼리에 영향 없이 효과를 잴 수 있다.
- [ ] 열 두 개 이상으로 만든 인덱스의 열 순서를 같음 · 범위 · 정렬 · 커버링 기준으로 정할 수 있다.
