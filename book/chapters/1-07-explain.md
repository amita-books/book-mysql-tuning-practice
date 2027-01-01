# 1-07 실행 계획 읽기

앞 장에서 쿼리를 재 보면 "읽은 행"이 나왔습니다. 그런데 **왜** 그만큼 읽었는지는 숫자만으로는 모릅니다. MySQL이 쿼리를 어떻게 실행하기로 했는지, 곧 **실행 계획**을 보면 알 수 있어요. 실행 계획을 고르는 MySQL 안의 부분을 **옵티마이저**라고 합니다. 3부부터는 느린 쿼리를 받으면 늘 실행 계획부터 봅니다.

## 이 장에서 할 것

1. `EXPLAIN`으로 실행 계획을 봅니다.
2. `type` 칸으로 "어떻게 찾았나"를 읽습니다.
3. `rows` 칸의 추정치와 실제 행 수를 비교합니다.
4. `Extra` 칸에서 정렬 · 임시 테이블 · 테이블 본체에 다녀오는지를 읽습니다.
5. 조인의 계획을 읽습니다.
6. `EXPLAIN ANALYZE`로 실제로 돌려 본 계획을 봅니다.

## 1. `EXPLAIN` 보는 법

쿼리 앞에 `EXPLAIN`을 붙이면, 쿼리를 돌리지 않고 계획만 보여 줍니다. DBeaver에서는 `EXPLAIN SELECT …`를 그대로 적어 실행하면 결과 그리드에 표로 나와요. 터미널에서는 쿼리 파일로 볼 수 있습니다.

```console
docker compose exec mysql bash lab.sh explain ch/1-07/01-const.sql
```

```{.sql file="examples/lab/ch/1-07/01-const.sql"}
-- 1-07 기본 키로 한 건
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderkey = 1234567;
```

| table | type | possible_keys | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| orders | const | PRIMARY | PRIMARY | const | 1 | 100.00 | NULL |

실제 결과에는 칸이 12개 있습니다. 이 책에서는 자주 보는 8칸만 싣고, 나머지 넷은 필요할 때만 실어요. `id`는 쿼리 안의 `SELECT` 덩어리마다 붙는 번호(서브쿼리나 `UNION`의 갈래가 있으면 1, 2, …), `select_type`은 그 덩어리의 종류(`SIMPLE`은 서브쿼리 없는 보통 `SELECT`, 나머지 값은 나올 때 풉니다), `partitions`는 이 책에서 늘 비어 있는 칸, `key_len`은 인덱스의 앞 몇 바이트를 썼는지(4-04)입니다.

| 칸 | 뜻 |
| --- | --- |
| `table` | 어느 테이블을 읽나. 별칭을 썼으면 별칭 |
| `type` | **어떻게 찾나.** 2절 |
| `possible_keys` | 쓸 수 있는 인덱스 후보 |
| `key` | 실제로 고른 인덱스. `NULL`이면 인덱스를 쓰지 않음 |
| `ref` | 인덱스에서 찾을 값이 어디서 오나. `const`는 쿼리에 직접 적은 값(상수) |
| `rows` | **읽을 것으로 짐작한** 행 수. 실제가 아니라 추정치(3절) |
| `filtered` | 읽은 행 중 조건을 통과할 것으로 짐작한 비율(%) |
| `Extra` | 덧붙이는 말. 4절 |

## 2. `type` — 어떻게 찾나

`type`은 위에서 아래로 갈수록 많이 읽습니다.

| type | 뜻 | 이 데이터의 예 |
| --- | --- | --- |
| `const` | 기본 키나 유일 키로 딱 한 행 | `o_orderkey = 1234567` |
| `eq_ref` | 조인에서, 앞 테이블의 행마다 기본 키로 한 행씩 | 5절 |
| `ref` | 같은 값이 여럿일 수 있는 인덱스로, 그 값의 행들 | `o_custkey = 7` |
| `range` | 인덱스에서 범위로 | 1996년 3월 |
| `index` | **인덱스 전체**를 처음부터 끝까지 | 3부에서 나옵니다 |
| `ALL` | **테이블 전체**를 처음부터 끝까지 | `o_clerk = …` |

앞 장의 쿼리들로 확인합니다.

```{.sql file="examples/lab/ch/1-07/02-all.sql"}
-- 1-07 인덱스가 없는 열
SELECT COUNT(*)
  FROM orders
 WHERE o_clerk = 'Clerk#000000123';
```

| table | type | possible_keys | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| orders | ALL | NULL | NULL | NULL | 743102 | 10.00 | Using where |

`type: ALL`, `possible_keys: NULL`. 쓸 수 있는 인덱스가 없어 전체를 읽습니다. `Using where`는 읽은 행마다 `WHERE` 조건으로 거른다는 뜻이에요.

```{.sql file="examples/lab/ch/1-07/03-ref.sql"}
-- 1-07 같은 값이 여럿일 수 있는 인덱스로 찾기
SELECT o_orderkey, o_orderdate
  FROM orders
 WHERE o_custkey = 7;
```

| table | type | possible_keys | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| orders | ref | idx_orders_cust_date | idx_orders_cust_date | const | 19 | 100.00 | Using index |

복합 인덱스 `(o_custkey, o_orderdate)`의 왼쪽 열로 찾았습니다. `Using index`는 4절에서 봐요.

::: predict
1-06 4절의 쿼리(1996년 3월 주문 수)와 5절의 쿼리(같은 범위의 금액 합계)를 떠올려 보세요. 두 쿼리의 `type`과 `key`는 같을까요? `Extra`는요?

`type` · `key`: ______________ `Extra`: ______________
:::

풀이 1에서 두 계획을 나란히 봅니다.

## 3. `rows` — 짐작한 행 수

`rows`는 MySQL이 **통계**로 짐작한 숫자입니다. 통계는 MySQL이 테이블의 일부를 표본으로 읽어 모아 둔 것이라, 실제와 다를 수 있어요.

- `o_clerk` 쿼리의 `rows`는 743,102였습니다. 실제 행 수는 750,000이에요.
- 고객 7번의 `rows` 19는 실제 19건과 같았습니다.

1-06 7절의 P 상태 쿼리를 봅니다.

```{.sql file="examples/lab/ch/1-07/09-status-p.sql"}
-- 1-07 P 상태 주문의 금액 합계 (1-06 7절과 같은 쿼리)
SELECT COUNT(*), SUM(o_totalprice)
  FROM orders
 WHERE o_orderstatus = 'P';
```

| table | type | possible_keys | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| orders | ref | idx_orders_status_date | idx_orders_status_date | const | 36784 | 100.00 | Using index condition |

짐작은 36,784, 실제는 19,336입니다. 두 배쯤 많게 짐작했어요. MySQL은 이런 짐작으로 "인덱스를 쓸까, 전체를 읽을까"를 정합니다. 짐작이 빗나가면 앞 장 7절의 F 상태처럼 느린 쪽을 고르기도 해요.

::: note
`rows` 같은 추정치는 데이터를 새로 넣거나 통계를 다시 모으면(`ANALYZE TABLE`) 조금씩 바뀝니다. 이 책의 추정치와 내 화면의 숫자가 조금 다를 수 있어요. 실제 행 수(`COUNT(*)` 결과, 읽은 행)는 같아야 합니다.
:::

## 4. `Extra` — 덧붙이는 말

`Extra`에는 계획의 중요한 단서가 많이 나옵니다. 이 책에서 자주 보는 것만 모았어요.

| Extra | 뜻 | 좋은가 |
| --- | --- | --- |
| `Using where` | 읽은 행을 `WHERE`로 거른다 | 그 자체로는 보통 |
| `Using index` | **인덱스만 읽고 끝냈다.** 테이블 본체에 가지 않음 | 좋다 |
| `Using index condition` | 인덱스에서 조건을 먼저 확인한 뒤, 맞는 항목만 테이블 본체에 간다 | 보통 |
| `Using filesort` | 결과를 **따로 정렬**했다 | 행이 많으면 무겁다 |
| `Using temporary` | 중간 결과를 담을 **임시 테이블**을 만들었다 | 행이 많으면 무겁다 |

`Using index`가 보이면 앞 장 5절의 "테이블 본체에 다녀오기"가 없다는 뜻입니다. 고객 7번 쿼리는 `o_orderkey`와 `o_orderdate`만 필요했는데, 둘 다 인덱스 항목에 있어서(주문일은 인덱스의 열, 주문 키는 붙어 있는 기본 키) 본체에 갈 필요가 없었어요.

정렬과 임시 테이블을 봅니다.

```{.sql file="examples/lab/ch/1-07/07-filesort.sql"}
-- 1-07 금액이 가장 큰 주문 다섯 건
SELECT o_orderkey, o_totalprice
  FROM orders
 ORDER BY o_totalprice DESC
 LIMIT 5;
```

| table | type | possible_keys | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| orders | ALL | NULL | NULL | NULL | 743102 | 100.00 | Using filesort |

```text
ch/1-07/07-filesort.sql — 결과 5행 · 241.79 ms · 읽은 행 750005
```

금액에는 인덱스가 없으니 75만 행을 다 읽고, 금액 순으로 정렬해 앞의 다섯을 고릅니다. 결과는 5행인데 일은 75만 행만큼 했어요.

```{.sql file="examples/lab/ch/1-07/08-temporary.sql"}
-- 1-07 담당자별 주문 수
SELECT o_clerk, COUNT(*)
  FROM orders
 GROUP BY o_clerk;
```

| table | type | possible_keys | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| orders | ALL | NULL | NULL | NULL | 743102 | 100.00 | Using temporary |

```text
ch/1-07/08-temporary.sql — 결과 1000행 · 333.77 ms · 읽은 행 750000
```

담당자는 1,000명이에요. MySQL은 담당자마다 칸이 있는 임시 테이블을 만들고, 75만 행을 읽으며 칸마다 개수를 올립니다.

## 5. 조인의 계획

조인하는 쿼리는 계획이 여러 줄입니다. **위의 줄부터** 읽어요. 위의 테이블을 먼저 읽고, 그 행마다 아래 테이블에서 짝을 찾습니다.

```{.sql file="examples/lab/ch/1-07/06-join.sql"}
-- 1-07 하루치 주문과 고객 이름
SELECT o.o_orderkey, c.c_name
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderdate = '1998-08-01';
```

| table | type | possible_keys | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | --- | ---: | ---: | --- |
| o | ref | idx_orders_cust_date, idx_orders_date | idx_orders_date | const | 321 | 100.00 | Using where |
| c | eq_ref | PRIMARY | PRIMARY | tpch.o.o_custkey | 1 | 100.00 | NULL |

1. 먼저 `o`(주문)를 날짜 인덱스로 찾습니다. 그날 주문 321건쯤.
2. 그 주문마다 `c`(고객)를 기본 키로 한 행씩 찾습니다(`eq_ref`). 찾을 값은 `ref` 칸의 `tpch.o.o_custkey`, 곧 앞에서 읽은 주문의 고객 번호예요.

```text
ch/1-07/06-join.sql — 결과 309행 · 1.85 ms · 읽은 행 630
```

::: predict
읽은 행 630은 어떻게 나온 숫자일까요? 결과가 309행인 것도 함께 생각해 보세요. 1-04의 비회원 주문이 실마리예요.

내 생각: ______________________________________________
:::

풀이 2에 있습니다. 이렇게 앞 테이블의 행마다 뒤 테이블을 찾는 방식을 **중첩 루프 조인**(nested loop join)이라고 해요. 어느 테이블을 앞에 두느냐(조인 순서)에 따라 읽는 양이 크게 달라질 수 있고, 이것이 5부의 한 장의 주제입니다.

## 6. `EXPLAIN ANALYZE` — 실제로 돌려 본 계획

`EXPLAIN`은 짐작만 보여 줍니다. `EXPLAIN ANALYZE`는 쿼리를 **실제로 돌리면서** 단계마다 실제 행 수와 시간을 재요. 결과가 나무 모양의 긴 글이라, 이 책에서는 터미널에서 봅니다.

```console
docker compose exec mysql bash lab.sh analyze ch/1-07/09-status-p.sql
```

```text
-> Aggregate: count(0), sum(orders.o_totalprice)
     (cost=13147 rows=1) (actual time=37.1..37.1 rows=1 loops=1)
    -> Index lookup on orders using idx_orders_status_date
         (o_orderstatus='P'), with index condition: ...
         (cost=9468 rows=36784)
         (actual time=3.73..35.6 rows=19336 loops=1)
```

실제 출력은 단계마다 한 줄인데, 종이 폭에 맞춰 줄을 나누고 조건 일부를 `...`로 줄였습니다.

| 읽을 곳 | 뜻 |
| --- | --- |
| `->` 와 들여쓰기 | 단계. **안쪽(더 들여 쓴 것)이 먼저** 돌고, 그 결과를 바깥이 받는다 |
| `cost=9468` | 옵티마이저가 계산한 비용 짐작. 단위가 없는 점수라, 계획끼리 견줄 때만 쓴다 |
| `rows=36784` (앞쪽 괄호) | 짐작한 행 수 (`EXPLAIN`의 `rows`) |
| `actual time=3.73..35.6` | 첫 행이 나오기까지 · 마지막 행까지 걸린 ms |
| `rows=19336` (뒤쪽 괄호) | **실제** 행 수 |
| `loops=1` | 이 단계를 몇 번 돌았나 |

짐작(36,784)과 실제(19,336)를 한 줄에서 비교할 수 있어요. 조인이면 안쪽 테이블의 `loops`가 앞 테이블의 행 수만큼 커집니다. 5절의 조인에서는 고객 단계가 `loops=309`였어요.

::: warning
`EXPLAIN ANALYZE`는 쿼리를 정말로 돌립니다. 오래 걸리는 쿼리는 그만큼 기다려야 하고, 데이터를 바꾸는 문장(`UPDATE` 등)에는 쓰지 않습니다.
:::

DBeaver에서 `EXPLAIN ANALYZE`를 실행하면 결과가 한 칸에 긴 글로 들어갑니다. 그 칸을 열어 볼 수 있을 것으로 보이지만, 화면은 검증하지 못했어요. 이 책은 터미널 명령을 기준으로 합니다.

## 할 수 있다

- [ ] `EXPLAIN`으로 계획을 보고 `type` · `key` · `rows` · `Extra`를 읽을 수 있다.
- [ ] `type`의 `const` · `eq_ref` · `ref` · `range` · `index` · `ALL`을 읽는 양의 순서로 늘어놓을 수 있다.
- [ ] `rows`가 짐작이라는 것을 알고, 실제 행 수와 비교할 수 있다.
- [ ] `Extra`의 `Using index` · `Using filesort` · `Using temporary`가 뜻하는 것을 안다.
- [ ] 조인 계획을 위에서부터 읽을 수 있다.
- [ ] `EXPLAIN ANALYZE`에서 짐작과 실제 행 수를 비교할 수 있다.

## 풀이 {.answers}

### 풀이 1 — 세기만 할 때와 더할 때

```{.sql file="examples/lab/ch/1-07/05-index-only.sql"}
-- 1-07 범위로 찾고 세기만
SELECT COUNT(*)
  FROM orders
 WHERE o_orderdate >= '1996-03-01' AND o_orderdate < '1996-04-01';
```

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| orders | range | idx_orders_date | 9510 | Using where; Using index |

```{.sql file="examples/lab/ch/1-07/04-range.sql"}
-- 1-07 범위로 찾고 금액을 더하기
SELECT SUM(o_totalprice)
  FROM orders
 WHERE o_orderdate >= '1996-03-01' AND o_orderdate < '1996-04-01';
```

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| orders | range | idx_orders_date | 9510 | Using index condition |

`type`(`range`)과 `key`(`idx_orders_date`)는 같습니다. 다른 것은 `Extra`예요. 세기만 하는 쪽은 `Using index`, 곧 인덱스만 읽고 끝났고, 금액을 더하는 쪽에는 `Using index`가 없습니다. 테이블 본체에 다녀왔다는 뜻이에요. 앞 장에서 잰 시간 차이(2.27 ms 대 22.28 ms)가 계획에는 이렇게 드러납니다.

세기만 하는 쪽의 `possible_keys`에는 인덱스 후보가 세 개(`idx_orders_cust_date`, `idx_orders_date`, `idx_orders_status_date`) 나왔어요. 셋 모두 `o_orderdate`를 담고 있어서, 인덱스만 읽고 끝낼 수 있는 후보이기 때문입니다. 그중 범위로 찾을 수 있는 `idx_orders_date`를 골랐어요.

### 풀이 2 — 조인의 읽은 행 630

주문 321행 + 고객 309행 = 630입니다.

- 날짜 인덱스로 1998-08-01 주문 **321건**을 읽었습니다.
- 그중 12건은 비회원 주문이라 고객 번호가 `NULL`이에요. 짝을 찾을 수 없으니 고객을 찾으러 가지 않았습니다. 그래서 고객은 **309번** 찾았고, 결과도 309행입니다.

`EXPLAIN ANALYZE`로 보면 이 과정이 그대로 나옵니다(줄을 나누고 줄였습니다).

```text
-> Nested loop inner join (... rows=321)
     (actual time=0.174..2.11 rows=309 loops=1)
    -> Filter: (o.o_custkey is not null) (...)
         (actual time=0.148..0.829 rows=309 loops=1)
        -> Index lookup on o using idx_orders_date
             (o_orderdate=DATE'1998-08-01') (...)
             (actual time=0.139..0.79 rows=321 loops=1)
    -> Single-row index lookup on c using PRIMARY
         (c_custkey=o.o_custkey) (...)
         (actual time=0.00395..0.00397 rows=1 loops=309)
```

`Filter: (o.o_custkey is not null)`는 쿼리에 적지 않은 조건이에요. `JOIN`은 짝이 없는 행을 버리니(1-04), MySQL이 고객 번호가 비어 있는 주문을 미리 걸러 낸 것입니다.
