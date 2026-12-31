# 1-08 1부 확인 문제

1부에서 배운 것을 섞은 문제 아홉 개입니다. 아직 튜닝 문제가 아니라, **쿼리를 쓰고 계획을 읽을 수 있는지**를 봐요. 어느 장의 내용인지는 적지 않았습니다.

## 푸는 법

문제 1 ~ 7은 쿼리를 쓰는 문제입니다. 실습 폴더의 `work/`에 `b1.sql`처럼 저장한 뒤, 채점기로 답안과 맞춰 봅니다.

```console
docker compose exec mysql bash lab.sh check b1 work/b1.sql
```

```text
문제 b1 — 결과: 같음 (행 순서까지)
  내 쿼리 : 1행 · 1.09 ms · 읽은 행 1969
  답안    : 1행 · 0.80 ms · 읽은 행 1969
```

- "결과: 같음"이 나오면 맞았습니다. "순서만 다름"이면 `ORDER BY`를, "다름"이면 쿼리를 다시 봅니다.
- 이 부의 문제는 결과가 맞으면 됩니다. 읽은 행과 시간은 답안과 달라도 괜찮아요. 3부부터 이 숫자를 줄이는 연습을 합니다.
- 채점기가 무엇을 어떻게 재는지는 2부에서 자세히 봅니다.
- 결과 열의 이름은 채점에 쓰지 않습니다. 값과 순서만 봐요.

문제 8 · 9는 실행 계획을 예측하는 문제입니다. 쿼리 파일이 실습 폴더에 있어요.

## 문제

**문제 1.** 1998년에 들어온 비회원 주문은 몇 건인가요?

**문제 2.** 고객이 가장 많은 나라 세 곳의 이름과 고객 수를 보여 주세요. 고객 수가 같으면 나라 이름 순입니다.

**문제 3.** 건설(`BUILDING`) 업종 고객 중 주문이 한 건도 없는 고객은 몇 명인가요?

**문제 4.** 1997년 주문 금액 합계가 가장 컸던 달과 그 합계를 보여 주세요. 달은 `1997-01` 모양으로 씁니다.

**문제 5.** 고객 7번이 지금까지 산 부품의 브랜드는 몇 가지인가요?

**문제 6.** 1996년 3월 주문 중 금액이 가장 큰 세 건을 고객 이름과 함께 보여 주세요. 주문 키 · 주문일 · 금액 · 고객 이름 순이고, 비회원 주문도 넣습니다(이름은 비움). 금액이 같으면 주문 키 순입니다.

**문제 7.** 주문이 20건 이상인 고객은 몇 명인가요? 결과는 숫자 하나입니다.

**문제 8.** 아래 쿼리의 실행 계획에서 `type`, `key`, `Extra`를 예측해 보세요. 그다음 `lab.sh explain`으로 확인합니다.

```{.sql file="examples/lab/ch/1-08/08-plan.sql"}
-- 1-08 문제 8: 이 쿼리의 실행 계획을 예측해 보세요
SELECT o_orderkey, o_orderdate
  FROM orders
 WHERE o_custkey = 100
   AND o_orderdate >= '1997-01-01';
```

::: predict
`type` ______________ `key` ______________ `Extra` ______________
:::

**문제 9.** 아래 쿼리는 `o_orderdate`에 인덱스가 있는 열로 거릅니다. MySQL은 `idx_orders_date`를 쓸까요? 1997년 이후 주문이 전체 주문의 몇 %쯤일지도 함께 생각해 보세요. TPC-H의 주문일은 1992년 1월 1일부터 1998년 8월 2일까지 고르게 퍼져 있습니다.

```{.sql file="examples/lab/ch/1-08/09-plan.sql"}
-- 1-08 문제 9: 이 쿼리의 실행 계획을 예측해 보세요
SELECT o_orderkey, o_totalprice
  FROM orders
 WHERE o_orderdate >= '1997-01-01'
 ORDER BY o_totalprice DESC
 LIMIT 10;
```

::: predict
`idx_orders_date`를 쓸까: ______ `type` ______ `Extra` ______
:::

## 풀이 {.answers}

답안은 하나의 예입니다. 결과가 같으면 다르게 써도 맞아요.

### 풀이 1

```{.sql file="examples/lab/answers/b1.sql"}
-- b1 — 1부 확인 문제 1
-- 요구: 1998년에 들어온 비회원 주문은 몇 건인가요?
SELECT COUNT(*) AS guest_orders
  FROM orders
 WHERE o_custkey IS NULL
   AND o_orderdate >= '1998-01-01' AND o_orderdate < '1999-01-01';
```

**1,969건.** 비어 있는 값은 `IS NULL`로 찾습니다(`= NULL`로 쓰면 0). 읽은 행이 결과와 같은 1,969인 것은, 복합 인덱스 `idx_orders_cust_date`에 비어 있는 고객 번호도 들어 있어서 "`NULL`인 고객의 1998년" 자리로 바로 갔기 때문이에요. 인덱스는 `NULL`도 하나의 값처럼 줄 세워 둡니다.

### 풀이 2

```{.sql file="examples/lab/answers/b2.sql"}
-- b2 — 1부 확인 문제 2
-- 요구: 고객이 가장 많은 나라 세 곳의 이름과 고객 수를 보여 주세요.
--       고객 수가 같으면 나라 이름 순입니다.
SELECT n.n_name, COUNT(*) AS customers_n
  FROM customer c
  JOIN nation n ON n.n_nationkey = c.c_nationkey
 GROUP BY n.n_name
 ORDER BY customers_n DESC, n.n_name
 LIMIT 3;
```

| n_name | customers_n |
| --- | ---: |
| CHINA | 3088 |
| INDONESIA | 3085 |
| CANADA | 3049 |

나라 이름은 `nation`에 있으니 조인합니다. 묶고(`GROUP BY`), 개수 순으로 놓고(`ORDER BY … DESC`), 앞의 셋을 고릅니다(`LIMIT 3`). 같은 수일 때의 순서까지 정해야 결과가 하나로 정해져요.

### 풀이 3

```{.sql file="examples/lab/answers/b3.sql"}
-- b3 — 1부 확인 문제 3
-- 요구: 건설(BUILDING) 업종 고객 중 주문이 한 건도 없는 고객은 몇 명인가요?
SELECT COUNT(*) AS no_order_customers
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_mktsegment = 'BUILDING'
   AND o.o_orderkey IS NULL;
```

**4,922명.** `LEFT JOIN`으로 이은 뒤 오른쪽 기본 키가 `NULL`인 행, 곧 짝이 없는 고객을 셉니다. `NOT EXISTS`로 써도 같은 결과가 나와요.

### 풀이 4

```{.sql file="examples/lab/answers/b4.sql"}
-- b4 — 1부 확인 문제 4
-- 요구: 1997년 주문 금액 합계가 가장 컸던 달과 그 합계를 보여 주세요.
SELECT DATE_FORMAT(o_orderdate, '%Y-%m') AS ym, SUM(o_totalprice) AS amount
  FROM orders
 WHERE o_orderdate >= '1997-01-01' AND o_orderdate < '1998-01-01'
 GROUP BY ym
 ORDER BY amount DESC
 LIMIT 1;
```

| ym | amount |
| --- | ---: |
| 1997-07 | 1423604779.46 |

**1997년 7월.** 날짜를 `DATE_FORMAT`으로 달 글자로 바꿔 묶었습니다. 걸러 내는 조건(`WHERE`)은 날짜 열을 그대로 둔 범위로 썼어요. 묶는 것과 거르는 것을 따로 생각하면 됩니다.

### 풀이 5

```{.sql file="examples/lab/answers/b5.sql"}
-- b5 — 1부 확인 문제 5
-- 요구: 고객 7번이 지금까지 산 부품의 브랜드는 몇 가지인가요?
SELECT COUNT(DISTINCT p.p_brand) AS brands_n
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
  JOIN part p ON p.p_partkey = l.l_partkey
 WHERE o.o_custkey = 7;
```

**25가지.** 고객 → 주문 → 주문 줄 → 부품으로 이은 뒤, 겹치지 않는 브랜드를 셉니다. `COUNT(*)`로 세면 브랜드 수가 아니라 주문 줄 수가 나와요.

### 풀이 6

```{.sql file="examples/lab/answers/b6.sql"}
-- b6 — 1부 확인 문제 6
-- 요구: 1996년 3월 주문 중 금액이 가장 큰 세 건을 고객 이름과 함께 보여 주세요.
--       주문 키 · 주문일 · 금액 · 고객 이름.
--       비회원 주문도 넣습니다(이름은 비움).
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_name
  FROM orders o
  LEFT JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderdate >= '1996-03-01' AND o.o_orderdate < '1996-04-01'
 ORDER BY o.o_totalprice DESC, o.o_orderkey
 LIMIT 3;
```

| o_orderkey | o_orderdate | o_totalprice | c_name |
| ---: | --- | ---: | --- |
| 2667847 | 1996-03-20 | 455439.35 | Customer#000013817 |
| 2399424 | 1996-03-14 | 439354.71 | Customer#000002363 |
| 1038183 | 1996-03-14 | 419100.43 | Customer#000000974 |

비회원 주문을 넣으라고 했으니 `orders LEFT JOIN customer`입니다. 이번 세 건에는 비회원 주문이 없어서 `JOIN`으로 써도 결과가 같게 나와요. 그래도 요구가 "넣는다"이면 `LEFT JOIN`이 맞습니다. 데이터가 바뀌면 결과가 달라질 수 있으니까요.

### 풀이 7

```{.sql file="examples/lab/answers/b7.sql"}
-- b7 — 1부 확인 문제 7
-- 요구: 주문이 20건 이상인 고객은 몇 명인가요?
SELECT COUNT(*) AS customers_n
  FROM (SELECT o_custkey
          FROM orders
         WHERE o_custkey IS NOT NULL
         GROUP BY o_custkey
        HAVING COUNT(*) >= 20) AS many;
```

**11,985명.** 고객별로 묶어 `HAVING`으로 고른 뒤, 그 결과를 파생 테이블로 받아 한 번 더 셉니다. "집계한 결과를 다시 집계"하는 모양이에요.

### 풀이 8

| table | type | possible_keys | key | rows | Extra |
| --- | --- | --- | --- | ---: | --- |
| orders | range | idx_orders_cust_date, idx_orders_date | idx_orders_cust_date | 6 | Using where; Using index |

- `type: range`, `key: idx_orders_cust_date`. 고객 번호(왼쪽 열)는 같음, 주문일(오른쪽 열)은 범위라서, 복합 인덱스 안에서 "고객 100번의 1997-01-01 자리"부터 읽습니다.
- `Using index`: 필요한 열(`o_orderkey`, `o_orderdate`)이 모두 인덱스 항목에 있어서 테이블 본체에 가지 않아요.

`lab.sh measure`로 재면 결과 6행, 읽은 행 6이었습니다.

### 풀이 9

| table | type | possible_keys | key | rows | filtered | Extra |
| --- | --- | --- | --- | ---: | ---: | --- |
| orders | ALL | idx_orders_date | NULL | 743102 | 48.22 | Using where; Using filesort |

**쓰지 않습니다.** `possible_keys`에는 `idx_orders_date`가 있지만 `key`는 `NULL`, `type`은 `ALL`이에요.

1997년 1월 1일부터 1998년 8월 2일까지는 전체 기간(약 6년 7개월)의 4분의 1쯤입니다. 그런데 `filtered`가 48.22%예요. MySQL은 조건에 맞는 행이 절반쯤이라고 짐작했고, 그만큼을 인덱스로 하나씩 본체에 다녀오느니 전체를 읽는 편이 낫다고 판단했습니다. 1-06 7절에서 본 그 판단이에요. 금액에는 인덱스가 없으니 `Using filesort`로 따로 정렬합니다.

`lab.sh measure`로 재면 결과 10행, 읽은 행 750,010이었습니다(전체 75만 행 + 결과 10행).

실제로 세어 보면 1997년 이후 주문은 180,685건, 전체의 24.1%였습니다. MySQL의 짐작(48%)은 두 배 빗나갔어요. 짐작이 빗나가도 이번에는 전체 읽기가 나쁜 선택은 아닐 수 있습니다. 4분의 1이면 1-06 7절의 F 상태(절반)보다는 적고 P 상태(2.6%)보다는 훨씬 많아요. 어느 쪽이 빠른지는 재 봐야 압니다. `FROM orders FORCE INDEX (idx_orders_date)`처럼 그 인덱스를 쓰라는 힌트를 붙여 재면, 검증 환경에서는 읽은 행 180,695 · 340 ms로, 전체 읽기(750,010 · 217 ms)보다 느렸습니다. 이번에는 MySQL의 선택이 맞았어요.
