# 5-03 1998년 큰손 10명, 월별 집계에서 한 달만

연말 보고서 두 장을 만듭니다. 둘 다 집계하는 쿼리이고, 둘 다 결과는 맞아요. 다른 것은 **무엇을 언제 하느냐**입니다. 첫 보고서는 집계와 조인의 순서, 둘째 보고서는 조건과 집계의 순서를 봅니다.

::: note
**읽은 행을 덜 세는 경우.** 이 장의 답안은 모두 파생 테이블을 씁니다. 2-03에서 본 대로 채점기는 파생 테이블 **안에서** 읽은 행을 다 세지 못해서, 답안의 읽은 행이 30이나 1처럼 아주 작게 나와요. 이 장에서는 그런 숫자에 "덜 셈"을 붙이고, 실제로 읽은 양은 `lab.sh analyze`의 `rows=`로 봅니다. 시간은 덜 세지 않으니 시간을 함께 봐요.
:::

## 첫 보고서: 1998년 큰손 10명

### 요구

> 1998년 주문 금액 합계가 가장 큰 고객 10명을 주세요. 고객 번호 · 이름 · 주소 · 전화번호와 주문 수 · 금액 합계를 함께요. 합계가 같으면 고객 번호 순입니다.

1998년 주문은 67,234건이고, 그중 회원 주문을 한 고객은 35,141명입니다.

### 1. 먼저 써 보기

`work/my13.sql`에 씁니다.

### 2. 흔한 쿼리 {.newpage}

```{.sql file="examples/lab/before/13.sql"}
-- 13 고치기 전 — 1998년 주문 금액 합계 상위 10명 (고객 정보 포함)
SELECT c.c_custkey, c.c_name, c.c_address, c.c_phone,
       COUNT(*) AS orders_n, SUM(o.o_totalprice) AS amount
  FROM customer c
  JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE o.o_orderdate >= '1998-01-01'
 GROUP BY c.c_custkey, c.c_name, c.c_address, c.c_phone
 ORDER BY amount DESC, c.c_custkey
 LIMIT 10;
```

### 3. 예측

::: predict
1. 고객 정보(이름 · 주소 · 전화번호)는 몇 명 것이 필요한가요? 흔한 쿼리는 몇 번 고객을 찾아갈까요? ______
2. 묶음(`GROUP BY`)은 몇 개 만들어질까요? ______
:::

### 4. 돌려 보고 고치기

```console
docker compose exec mysql bash lab.sh check 13 before/13.sql
docker compose exec mysql bash lab.sh analyze before/13.sql
docker compose exec mysql bash lab.sh check 13 work/my13.sql
```

결과와 답안은 **풀이 1**, **풀이 2**에 있습니다.

### 더 해 보기: 잇고 나서 더하면

1-04 풀이 3에서 주문과 주문 줄을 이은 뒤 금액을 더했더니 다섯 배로 불었습니다. 그때 고치는 법은 5부에서 다룬다고 했어요. 1996년 3월의 주문 수 · 금액 합계 · 주문 줄 수를 한 번에 구합니다.

```{.sql file="examples/lab/ch/5-03/01-join-then-sum.sql"}
-- 5-03 1996년 3월: 주문 수 · 금액 합계 · 주문 줄 수 (잇고 나서 집계)
SELECT COUNT(DISTINCT o.o_orderkey) AS orders_n,
       SUM(o.o_totalprice)          AS total,
       COUNT(*)                     AS lines_n
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
 WHERE o.o_orderdate >= '1996-03-01'
   AND o.o_orderdate <  '1996-04-01';
```

주문 수는 `DISTINCT`로 맞췄지만, 금액 합계는 어떨까요? 첫 보고서의 답안처럼 "먼저 묶고 잇는" 쿼리로 고쳐 보세요. 답은 **풀이 3**에 있습니다.

## 사이: 조건은 집계보다 먼저일까, 나중일까

첫 보고서는 집계를 조인보다 **먼저** 해서 일을 줄였습니다. 그렇다면 조건은 어떨까요? 조건으로 행을 거르는 일과 묶는 일 중 무엇이 먼저여야 할까요?

## 둘째 보고서: 월별 집계에서 한 달만

### 요구

> 월별 주문 수 · 금액 합계를 구하는 쿼리가 이미 있습니다. 다른 보고서에서도 쓰는 쿼리라 그 모양은 그대로 두고 싶어요. 이번 보고서에는 1996년 3월 한 줄만 필요합니다.

1-05 5절에서 월별 집계를 파생 테이블로 두고 바깥에서 고르는 모양을 봤습니다. 그 모양 그대로예요.

### 1. 먼저 써 보기

`work/my14.sql`에 씁니다.

### 2. 흔한 쿼리 {.newpage}

```{.sql file="examples/lab/before/14.sql"}
-- 14 고치기 전 — 월별 집계 뷰에서 1996년 3월만 꺼내기
SELECT ym, orders_n, amount
  FROM (SELECT DATE_FORMAT(o_orderdate, '%Y-%m') AS ym,
               COUNT(*) AS orders_n, SUM(o_totalprice) AS amount
          FROM orders
         GROUP BY ym) t
 WHERE ym = '1996-03';
```

### 3. 예측

::: predict
1996년 3월 주문은 9,510건입니다. 이 쿼리는 몇 행을 읽을까요? ______
:::

### 4. 돌려 보고 고치기

```console
docker compose exec mysql bash lab.sh check 14 before/14.sql
docker compose exec mysql bash lab.sh check 14 work/my14.sql
```

결과와 답안은 **풀이 4**에 있습니다.

## 할 수 있다

- [ ] 조인한 뒤 묶는 쿼리를, 먼저 묶어 줄인 뒤 잇는 쿼리로 바꿀 수 있다.
- [ ] 조인으로 1 쪽 값이 반복되어 합계가 부푸는 것을 알아보고 고칠 수 있다.
- [ ] 묶은 결과에 거는 조건을 묶기 전의 날짜 범위로 바꿔 안쪽에 넣을 수 있다.
- [ ] 파생 테이블이 있는 쿼리의 읽은 행이 덜 세어진다는 것을 알고 `analyze`로 확인할 수 있다.

## 풀이 {.answers}

### 풀이 1 — 첫 보고서: 흔한 쿼리에서 일어난 일

```text
문제 13 — 결과: 같음 (행 순서까지)
  내 쿼리 : 10행 · 547.49 ms · 읽은 행 132509
  답안    : 10행 · 184.97 ms · 읽은 행 30
```

답안의 읽은 행 30은 덜 셈입니다.

`analyze`의 줄을 아래에서부터 읽으면 이렇습니다.

| 단계 | 행 수 |
| --- | ---: |
| 날짜 인덱스로 1998년 주문 읽기 | 67,234 |
| 회원 주문마다 고객 찾아가기 | 65,265번 |
| 고객(번호 · 이름 · 주소 · 전화)으로 묶기 | 35,141묶음 |
| 금액 순 정렬 후 위의 10개 | 10 |

MySQL은 힌트 없이도 날짜 인덱스(`idx_orders_date`)를 골랐습니다. 3부의 문제는 없어요. 문제는 필요한 것은 고객 10명의 정보인데, 6만 5천 번 고객을 찾아가고 그 긴 열들(주소 · 전화)을 묶음 열쇠로 삼아 3만 5천 개 묶음을 만든 데 있습니다. 묶기 단계에서만 270 ms쯤 걸렸어요.

### 풀이 2 — 첫 보고서: 답안

```{.sql file="examples/lab/answers/13.sql"}
-- 13 답안 — orders 만 먼저 집계해 10명을 고른 뒤 고객 정보를 붙입니다
SELECT c.c_custkey, c.c_name, c.c_address, c.c_phone, t.orders_n, t.amount
  FROM (SELECT o_custkey, COUNT(*) AS orders_n, SUM(o_totalprice) AS amount
          FROM orders
         WHERE o_orderdate >= '1998-01-01' AND o_custkey IS NOT NULL
         GROUP BY o_custkey
         ORDER BY amount DESC, o_custkey
         LIMIT 10) t
  JOIN customer c ON c.c_custkey = t.o_custkey
 ORDER BY t.amount DESC, c.c_custkey;
```

| | 시간(두 번 잼) | 고객 찾아가기 | 묶음 열쇠 |
| --- | ---: | ---: | --- |
| 고치기 전 | 543.07 ~ 547.49 ms | 65,265번 | 고객 열 넷 |
| 고친 후 | 170.44 ~ 184.97 ms | 10번 | `o_custkey` 하나 |

**이 패턴의 이름: 먼저 묶어 줄이고 나서 잇기.**

안쪽 파생 테이블이 `orders`만으로 고객 번호마다 묶고, 금액 순으로 10개만 남깁니다. 바깥은 그 10명에게만 고객 정보를 붙여요. 주문 67,234건을 읽는 일은 그대로지만, 고객을 찾아가는 일이 6만 5천 번에서 10번으로 줄었습니다.

`o_custkey IS NOT NULL`은 비회원 주문을 한 묶음으로 세지 않으려고 넣었습니다(1-03 3절). 흔한 쿼리는 고객과 이으면서 비회원 주문이 저절로 빠졌지만, 먼저 묶으면 `NULL` 묶음이 생겨요. 1998년 비회원 주문을 모두 더한 그 묶음의 합계는 285,994,553.60으로, 1등 고객 6307번(1,693,028.07)보다 훨씬 커서 맨 위에 옵니다.

바깥에도 `ORDER BY`를 다시 씁니다. 안쪽의 순서는 조인을 거치면 약속되지 않으니까요(1-01 5절).

### 풀이 3 — 더 해 보기의 답

| 쿼리 | orders_n | total | lines_n | 시간(두 번 잼) |
| --- | ---: | ---: | ---: | ---: |
| 잇고 나서 집계 | 9,510 | **6,889,298,084.80** | 37,811 | 58.56 ~ 67.33 ms |
| 줄 수를 먼저 셈 | 9,510 | 1,380,049,273.93 | 37,811 | 54.32 ~ 54.40 ms |

`DISTINCT`는 주문 수만 고쳤습니다. 금액 합계는 1-04처럼 다섯 배로 불었어요. `SUM(DISTINCT o.o_totalprice)`로 고치려 해도 안 됩니다. 금액이 같은 서로 다른 주문이 있으면 그것까지 하나로 합쳐 버리니까요.

```{.sql file="examples/lab/ch/5-03/02-sum-then-join.sql"}
-- 5-03 1996년 3월: 주문 수 · 금액 합계 · 주문 줄 수 (줄 수를 주문마다 먼저 셈)
SELECT COUNT(*)            AS orders_n,
       SUM(o.o_totalprice) AS total,
       SUM(x.lines_n)      AS lines_n
  FROM orders o,
       LATERAL (SELECT COUNT(*) AS lines_n
                  FROM lineitem l
                 WHERE l.l_orderkey = o.o_orderkey) x
 WHERE o.o_orderdate >= '1996-03-01'
   AND o.o_orderdate <  '1996-04-01';
```

주문 줄을 주문마다 먼저 세어 주문 한 행에 한 값으로 줄였습니다(4-03의 `LATERAL`). 이제 주문은 한 번씩만 나오니 금액을 그대로 더해도 됩니다. 이 문제는 시간보다 결과를 고친 문제예요.

### 풀이 4 — 둘째 보고서: 결과와 답안

```text
문제 14 — 결과: 같음 (행 순서까지)
  내 쿼리 : 1행 · 257.39 ms · 읽은 행 750001
  답안    : 1행 · 22.01 ms · 읽은 행 1
```

흔한 쿼리는 주문 75만 건을 모두 월별로 묶은 다음(80개 달) 그중 한 달만 골랐습니다. 9,510건이면 되는데 75만 건을 읽었어요. 바깥의 `ym = '1996-03'`은 `DATE_FORMAT`으로 만든 값에 건 조건이라, 안쪽의 날짜 인덱스로 이어지지 않습니다. 3-01과 같은 일이 한 겹 감싸여 일어난 거예요.

```{.sql file="examples/lab/answers/14.sql"}
-- 14 답안 — 가공된 열(ym)에 건 조건은 밀려 들어가도 함수입니다
-- 가공하지 않은 날짜 범위를 안쪽에 직접 씁니다
SELECT ym, orders_n, amount
  FROM (SELECT DATE_FORMAT(o_orderdate, '%Y-%m') AS ym,
               COUNT(*) AS orders_n, SUM(o_totalprice) AS amount
          FROM orders
         WHERE o_orderdate >= '1996-03-01' AND o_orderdate < '1996-04-01'
         GROUP BY ym) t;
```

첫 줄 주석의 "밀려 들어가도"는 MySQL이 바깥 조건을 안쪽 서브쿼리로 옮겨 넣는 경우를 말합니다. 옮겨 넣더라도 `DATE_FORMAT`으로 만든 값에 건 조건이라 날짜 인덱스를 쓸 수 없다는 뜻이에요. 이번 쿼리에서 옮겨 넣었는지는 확인하지 못했습니다.

`analyze`로 보면 안쪽이 날짜 인덱스로 9,510행을 읽고 한 묶음을 만들었습니다. 바깥의 읽은 행 1은 덜 셈이에요.

**이 패턴의 이름: 조건은 묶기 전에, 가공하지 않은 열로.**

사이에서 물었던 것의 답입니다. 조건이 **묶은 결과**(합계가 얼마 넘는 달)를 보는 것이면 묶은 뒤에 걸 수밖에 없어요(1-03의 `HAVING`). 하지만 이번처럼 조건이 **묶기 전의 행**(1996년 3월의 주문)으로 바꿔 쓸 수 있는 것이면, 먼저 걸어서 묶을 행을 줄입니다.

**주의할 것.** 요구는 "월별 집계의 모양은 그대로"였습니다. 답안도 무엇을 어떻게 묶는지(`SELECT`와 `GROUP BY`)는 그대로 두고 조건 한 줄만 안쪽에 넣었어요. 이 쿼리를 `CREATE VIEW`로 만든 **뷰**(쿼리에 이름을 붙여 테이블처럼 쓰게 저장해 둔 것)로 두고 있다면 안쪽에 조건을 넣을 수 없으니 다른 방법이 필요합니다. 이 책은 뷰로 만들어 재 보지는 않았어요.
