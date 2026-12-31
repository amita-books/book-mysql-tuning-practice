# 4-05 4부 섞인 문제

3부와 4부의 패턴이 섞인 문제 네 개입니다. 힌트는 없어요. 4부에서 익힌 순서대로 풉니다.

1. **결과 행 수를 먼저 예측합니다.** 필요하면 짧은 `COUNT(*)` 쿼리로 구해 둡니다.
2. `check`로 결과가 같은지 봅니다. 틀렸으면 속도보다 결과를 먼저 고쳐요.
3. 결과가 맞으면 `explain`과 읽은 행을 보고, 고칠 만한지 판단합니다. **고칠 필요가 크지 않은 문제도 있습니다.**

```console
docker compose exec mysql bash lab.sh check m4a work/m4a.sql
```

## 문제 m4a

> 건축(`BUILDING`) 업종 고객 중 1997년 이후 주문이 없는 고객은 몇 명인가요? 다시 주문하도록 쿠폰을 보내려고 합니다.

건축 업종 고객은 15,018명입니다.

```{.sql file="examples/lab/before/m4a.sql"}
-- m4a 고치기 전 — 건축(BUILDING) 업종 고객 중 1997년 이후 주문이 없는 고객 수
SELECT COUNT(*) AS customers_n
  FROM customer
 WHERE c_mktsegment = 'BUILDING'
   AND c_custkey NOT IN (SELECT o_custkey FROM orders
                          WHERE o_orderdate >= '1997-01-01');
```

## 문제 m4b

> 1998년 6월 이후 주문에 `Brand#22` 부품을 넣은 적이 있는 공급자의 번호와 이름을 주세요.

공급자는 모두 5,000곳입니다.

```{.sql file="examples/lab/before/m4b.sql"}
-- m4b 고치기 전 — 1998년 6월 이후 주문에 Brand#22 부품을 넣은 공급자
SELECT DISTINCT s.s_suppkey, s.s_name
  FROM supplier s
  JOIN lineitem l ON l.l_suppkey  = s.s_suppkey
  JOIN orders   o ON o.o_orderkey = l.l_orderkey
  JOIN part     p ON p.p_partkey  = l.l_partkey
 WHERE p.p_brand = 'Brand#22'
   AND o.o_orderdate >= '1998-06-01'
 ORDER BY s.s_suppkey;
```

## 문제 m4c

> 나라 3 고객마다 1997년 주문 수를 주세요. 1997년에 주문이 없는 고객은 0으로요.

나라 3 고객은 3,049명입니다.

```{.sql file="examples/lab/before/m4c.sql"}
-- m4c 고치기 전 — 나라 3 고객마다 1997년 주문 수 (없으면 0)
SELECT c.c_custkey, COUNT(o.o_orderkey) AS orders_n
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 3
   AND o.o_orderdate >= '1997-01-01'
   AND o.o_orderdate <  '1998-01-01'
 GROUP BY c.c_custkey
 ORDER BY c.c_custkey;
```

## 문제 m4d

> 상담원이 주문번호 세 개(100, 200000, 2999975)를 메모장에서 붙여 넣었습니다. 그 주문을 보여 주세요.

```{.sql file="examples/lab/before/m4d.sql"}
-- m4d 고치기 전 — 상담원이 붙여 넣은 주문번호 세 개의 주문
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderno IN (100, 200000, 2999975)
 ORDER BY o_orderkey;
```

## 할 수 있다

- [ ] 결과가 틀린 쿼리를 행 수 예측으로 먼저 알아챌 수 있다.
- [ ] `LEFT JOIN`의 오른쪽 테이블 조건을 `WHERE`에 두면 무슨 일이 생기는지 설명할 수 있다.
- [ ] 고쳐도 별 차이가 없는 쿼리를 계획으로 알아보고, 그대로 둘지 정할 수 있다.

## 풀이 {.answers}

### 풀이 m4a — `NOT IN`과 비어 있는 값 (4-01 첫 요청)

```text
문제 m4a — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 1행 · 188.24 ms · 읽은 행 75000
  답안    : 1행 · 82.85 ms · 읽은 행 196589
```

흔한 쿼리의 답은 **0명**, 답안은 **5,449명**입니다. 1997년 이후 주문 중 5,380건이 비회원 주문이라, 서브쿼리 결과에 `NULL`이 들어갔어요. 4-01과 같은 일입니다. 서브쿼리에 날짜 조건이 붙어도 `NULL`은 남습니다.

```{.sql file="examples/lab/answers/m4a.sql"}
-- m4a 답안 — NOT EXISTS로 "없음"을 묻습니다
SELECT COUNT(*) AS customers_n
  FROM customer c
 WHERE c.c_mktsegment = 'BUILDING'
   AND NOT EXISTS (SELECT 1 FROM orders o
                    WHERE o.o_custkey = c.c_custkey
                      AND o.o_orderdate >= '1997-01-01');
```

답안의 읽은 행(196,589)이 흔한 쿼리(75,000, 덜 셈)보다 많지만, 흔한 쿼리는 결과가 틀렸으니 비교할 대상이 아닙니다.

### 풀이 m4b — 조인 + `DISTINCT` (4-02), 고칠 필요는 크지 않음

```text
문제 m4b — 결과: 같음 (행 순서까지)
  내 쿼리 : 2107행 · 218.25 ms · 읽은 행 182872
  답안    : 2107행 · 194.96 ms · 읽은 행 184006
```

(다시 재니 흔한 쿼리 197.51 ms, 답안 193.83 ms였습니다.)

결과는 맞고, `EXISTS`로 고쳐도 시간 차이가 거의 없습니다.

```{.sql file="examples/lab/answers/m4b.sql"}
-- m4b 답안 — "넣은 적이 있는가"를 EXISTS로 묻습니다
SELECT s.s_suppkey, s.s_name
  FROM supplier s
 WHERE EXISTS (SELECT 1
                 FROM lineitem l
                 JOIN orders   o ON o.o_orderkey = l.l_orderkey
                 JOIN part     p ON p.p_partkey  = l.l_partkey
                WHERE l.l_suppkey = s.s_suppkey
                  AND p.p_brand = 'Brand#22'
                  AND o.o_orderdate >= '1998-06-01')
 ORDER BY s.s_suppkey;
```

4-02와 무엇이 다를까요? 흔한 쿼리의 계획에서 테이블 순서를 보면 알 수 있습니다.

| 순서 | table | type | key |
| ---: | --- | --- | --- |
| 1 | o | range | idx_orders_date |
| 2 | l | ref | PRIMARY |
| 3 | p | eq_ref | PRIMARY |
| 4 | s | eq_ref | PRIMARY |

공급자 `s`를 맨 마지막에 찾아갑니다. 브랜드로 거른 **뒤에** 찾아가니, 4-02에서 고객을 너무 일찍 찾아가던 낭비가 여기에는 없어요. 답안도 같은 순서로 `o` → `l` → `p`를 읽어 목록을 만들고(`MATERIALIZED`) 공급자를 찾습니다. 하는 일이 거의 같으니 시간도 같습니다.

`EXISTS`가 뜻을 더 잘 드러내니 새로 쓴다면 답안 모양이 좋습니다. 그렇다고 이미 잘 돌고 있는 흔한 쿼리를 급히 바꿀 까닭은 없어요.

### 풀이 m4c — `LEFT JOIN`인데 `WHERE`에 오른쪽 조건 (4-03)

```text
문제 m4c — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 1712행 · 34.91 ms · 읽은 행 104861
  답안    : 3049행 · 36.01 ms · 읽은 행 104861
```

나라 3 고객은 3,049명인데 1,712행만 나왔습니다. 빠진 1,337명은 1997년에 주문이 없는 고객이에요(고객 27, 186, 233 …).

`LEFT JOIN`은 짝이 없는 고객에게 `o`의 열이 모두 `NULL`인 행을 붙입니다. 그런데 `WHERE`의 `o.o_orderdate >= '1997-01-01'`은 그 행에서 `NULL >= …`, 곧 모름이라 행이 빠져요. 1997년이 아닌 주문만 있는 고객은 붙은 행이 모두 날짜 조건에 맞지 않아 빠집니다. **`WHERE`에 오른쪽 테이블 조건을 두면 `LEFT JOIN`이 보통 조인처럼 됩니다.** 4-03에서 본 `COUNT(*)` 문제는 `COUNT(o.o_orderkey)`로 피했는데도 결과가 틀렸어요.

```{.sql file="examples/lab/answers/m4c.sql"}
-- m4c 답안 — 오른쪽 테이블의 조건은 ON에 둡니다
SELECT c.c_custkey, COUNT(o.o_orderkey) AS orders_n
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
                    AND o.o_orderdate >= '1997-01-01'
                    AND o.o_orderdate <  '1998-01-01'
 WHERE c.c_nationkey = 3
 GROUP BY c.c_custkey
 ORDER BY c.c_custkey;
```

`ON`에 둔 조건은 "어떤 주문을 짝으로 붙일까"를 정하고, `WHERE`에 둔 조건은 "붙인 뒤 어떤 행을 남길까"를 정합니다. 1997년 주문만 짝으로 붙이고, 짝이 없으면 `NULL` 행을 붙인 채로 남겨 0으로 세요. 시간은 거의 같습니다. 이 문제도 결과를 고치는 문제예요.

### 풀이 m4d — 숫자로 쓴 목록 (3-02 아침)

```text
문제 m4d — 결과: 같음 (행 순서까지)
  내 쿼리 : 3행 · 226.35 ms · 읽은 행 750000
  답안    : 3행 · 0.24 ms · 읽은 행 6
```

```text
경고 1739: Cannot use range access on index 'uk_orders_no' due to type
  or collation conversion on field 'o_orderno'
```

`IN` 목록의 값이 숫자라 3-02 아침과 같은 경고가 나옵니다. `IN (a, b, c)`는 `= a OR = b OR = c`라서, 하나라도 열의 타입과 다르면 같은 일이 생겨요.

```{.sql file="examples/lab/answers/m4d.sql"}
-- m4d 답안 — 목록의 값도 열의 타입과 모양에 맞춥니다
SELECT o_orderkey, o_orderno, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderno IN ('0000000100', '0000200000', '0002999975')
 ORDER BY o_orderkey;
```

메모장에서 붙여 넣은 번호는 앞의 0이 없는 경우가 많습니다. 따옴표만 붙여 `'100'`으로 쓰면 3-02에서 본 대로 0건이에요. 10자리로 채워서 넘깁니다.
