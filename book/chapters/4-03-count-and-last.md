# 4-03 고객마다 주문 수와 마지막 주문일

이 장은 모양이 다릅니다. 고친 쿼리 후보가 처음부터 네 개 주어지고, 내가 재 보고 하나를 고릅니다. 답이 하나가 아니에요. 고르는 기준을 세우는 것이 이 장의 연습입니다.

## 요구

> 나라 7 고객마다 주문 수와 마지막 주문일을 고객 번호 순으로 주세요. 주문이 없는 고객도 빼지 말고, 주문 수 0으로 보여 주세요.

나라 7 고객은 2,972명이고, 그중 972명은 주문이 없습니다. 결과는 2,972행이어야 해요.

## 흔한 쿼리

같은 `orders`를 보는 스칼라 서브쿼리(1-05) 두 개로 씁니다.

```{.sql file="examples/lab/before/08.sql"}
-- 08 고치기 전 — 나라 7 고객마다 주문 수와 마지막 주문일
SELECT c.c_custkey, c.c_name,
       (SELECT COUNT(*) FROM orders o
         WHERE o.o_custkey = c.c_custkey) AS orders_n,
       (SELECT MAX(o.o_orderdate) FROM orders o
         WHERE o.o_custkey = c.c_custkey) AS last_date
  FROM customer c
 WHERE c.c_nationkey = 7
 ORDER BY c.c_custkey;
```

고객마다 같은 고객의 주문을 두 번 찾아갑니다. 한 번에 둘 다 구하면 나을 것 같아요. 그렇게 고친 후보가 넷 있습니다.

## 후보 네 개

```{.sql file="examples/lab/ch/4-03/a-lateral.sql"}
-- 4-03 후보 ㄱ: 서브쿼리 둘을 LATERAL 하나로
SELECT c.c_custkey, c.c_name, x.orders_n, x.last_date
  FROM customer c,
       LATERAL (SELECT COUNT(*) AS orders_n, MAX(o.o_orderdate) AS last_date
                  FROM orders o
                 WHERE o.o_custkey = c.c_custkey) x
 WHERE c.c_nationkey = 7
 ORDER BY c.c_custkey;
```

```{.sql file="examples/lab/ch/4-03/b-count-star.sql"}
-- 4-03 후보 ㄴ: LEFT JOIN + GROUP BY, COUNT(*)로 셈
SELECT c.c_custkey, c.c_name,
       COUNT(*) AS orders_n, MAX(o.o_orderdate) AS last_date
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 7
 GROUP BY c.c_custkey, c.c_name
 ORDER BY c.c_custkey;
```

```{.sql file="examples/lab/ch/4-03/c-count-key.sql"}
-- 4-03 후보 ㄷ: LEFT JOIN + GROUP BY, 주문 키를 셈
SELECT c.c_custkey, c.c_name,
       COUNT(o.o_orderkey) AS orders_n, MAX(o.o_orderdate) AS last_date
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 7
 GROUP BY c.c_custkey, c.c_name
 ORDER BY c.c_custkey;
```

```{.sql file="examples/lab/ch/4-03/d-derived.sql"}
-- 4-03 후보 ㄹ: 주문을 고객마다 먼저 묶은 뒤 LEFT JOIN
SELECT c.c_custkey, c.c_name,
       COALESCE(x.orders_n, 0) AS orders_n, x.last_date
  FROM customer c
  LEFT JOIN (SELECT o_custkey, COUNT(*) AS orders_n,
                    MAX(o_orderdate) AS last_date
               FROM orders
              GROUP BY o_custkey) x ON x.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 7
 ORDER BY c.c_custkey;
```

## 예측

::: predict
1. 넷 중 결과가 틀리는 후보가 있을까요? 있다면 어느 고객에서 틀릴까요? ______
2. 가장 느린 후보는 어느 것일까요? 왜 그렇게 생각하나요? ______
:::

## 재 보고 표 채우기

흔한 쿼리와 후보 넷을 채점기에 넣고 표를 채웁니다. 시간은 두 번 이상 재서 범위로 적으세요.

```console
docker compose exec mysql bash lab.sh check 08 before/08.sql
docker compose exec mysql bash lab.sh check 08 ch/4-03/a-lateral.sql
docker compose exec mysql bash lab.sh check 08 ch/4-03/b-count-star.sql
docker compose exec mysql bash lab.sh check 08 ch/4-03/c-count-key.sql
docker compose exec mysql bash lab.sh check 08 ch/4-03/d-derived.sql
```

| 쿼리 | 결과 | 시간 | 읽은 행 |
| --- | --- | ---: | ---: |
| 흔한 쿼리 | | | |
| ㄱ `LATERAL` | | | |
| ㄴ `LEFT JOIN` + `COUNT(*)` | | | |
| ㄷ `LEFT JOIN` + `COUNT(o_orderkey)` | | | |
| ㄹ 먼저 묶고 `LEFT JOIN` | | | |

## 고르기

표를 보고 하나를 고릅니다. 고른 까닭을 한 줄로 적어 두세요. 힌트는 **풀이 1**, 검증 환경의 표와 이 책의 선택은 **풀이 2**에 있습니다.

## 할 수 있다

- [ ] `LEFT JOIN` 뒤의 `COUNT(*)`가 짝이 없는 행을 1로 센다는 것을 알고, 오른쪽 테이블의 열을 세도록 고칠 수 있다.
- [ ] 같은 테이블을 보는 스칼라 서브쿼리 여럿을 `LATERAL` 하나로 합칠 수 있다.
- [ ] 필요한 고객보다 훨씬 많은 행을 먼저 묶는 쿼리를 `analyze`로 알아볼 수 있다.
- [ ] 후보 여럿을 결과 → 읽은 행 → 시간 순으로 비교해 고를 수 있다.

## 풀이 {.answers}

### 풀이 1 — 힌트

결과가 틀린 후보는 하나예요. 주문이 없는 고객 93번의 행을 각 후보에서 보세요. `LEFT JOIN`은 짝이 없는 고객에게 오른쪽 열이 모두 `NULL`인 행 하나를 붙입니다(1-04). 그 행을 `COUNT(*)`로 세면 몇이 될까요?

느린 후보를 찾을 때는 이렇게 물어보세요. "이 쿼리는 나라 7 고객의 주문만 읽나, 아니면 모든 고객의 주문을 읽나?"

### 풀이 2 — 검증 환경의 표와 선택

| 쿼리 | 결과 | 시간(두 번 잼) | 읽은 행 |
| --- | --- | ---: | ---: |
| 흔한 쿼리 | 같음 | 52.67 ~ 52.95 ms | 133,246 |
| ㄱ `LATERAL` | 같음 | 39.99 ~ 40.56 ms | 77,972 (덜 셈) |
| ㄴ `LEFT JOIN` + `COUNT(*)` | **다름** | 59.47 ~ 60.15 ms | 107,095 |
| ㄷ `LEFT JOIN` + `COUNT(o_orderkey)` | 같음 | 59.90 ~ 60.27 ms | 107,095 |
| ㄹ 먼저 묶고 `LEFT JOIN` | 같음 | 253.01 ~ 254.48 ms | 77,000 (덜 셈) |

**ㄴ은 틀립니다.** 주문이 없는 고객 93번이 흔한 쿼리에서는 0, ㄴ에서는 **1**이에요.

| c_custkey | 흔한 쿼리 orders_n | ㄴ orders_n | last_date |
| ---: | ---: | ---: | --- |
| 93 | 0 | 1 | NULL |
| 129 | 0 | 1 | NULL |

`LEFT JOIN`이 고객 93번에게 붙인 `NULL` 행도 행이라 `COUNT(*)`가 1로 셉니다. `COUNT(o.o_orderkey)`는 비어 있지 않은 값만 세니(1-02) 0이 돼요. ㄷ이 그렇게 고친 것입니다. 1-04 풀이 2와 1-05 풀이 1에서 미리 본 일이 여기서 실제로 틀린 결과가 됐어요. 주문이 없는 고객 972명이 모두 1로 나옵니다.

**ㄹ은 맞지만 가장 느립니다.** `analyze`로 보면 안쪽 파생 테이블이 주문 **750,000건을 모두** 읽어 고객 49,999묶음을 만든 뒤(`Materialize`), 그중 나라 7 고객 2,972명 것만 썼어요. 나라 7 조건이 파생 테이블 안에 들어가지 못했기 때문입니다. 읽은 행 77,000은 그 안쪽을 세지 않은 "덜 셈"이에요.

**ㄱ과 ㄷ이 남습니다.** ㄱ이 조금 빨라요. ㄱ의 읽은 행도 `LATERAL` 안쪽을 세지 않은 덜 셈이고, `analyze`로 보면 고객마다 주문 9.8건씩을 읽어 ㄷ과 실제로 읽는 양은 비슷합니다. 이 책은 ㄱ을 답안으로 둡니다(`answers/08.sql`). 고객마다 무엇을 구하는지가 한 덩어리로 읽히고, 결과에 열이 더 필요해도 `LATERAL` 안에만 더하면 되기 때문이에요. ㄷ을 골랐어도 좋습니다. `COUNT`가 무엇을 세는지만 맞으면요.

**흔한 쿼리와도 크게 다르지 않았습니다.** 53 ms가 40 ms가 됐을 뿐이에요. 서브쿼리 둘이 모두 `idx_orders_cust_date`만 읽고 끝나서(인덱스에 `o_custkey`와 `o_orderdate`가 다 있음), 두 번 찾아가도 비싸지 않았습니다. 이 요구라면 흔한 쿼리를 그대로 둬도 됩니다. 서브쿼리가 인덱스에 없는 열을 읽거나, 셋 넷으로 늘면 그때 합칠 만해요.

이 장에서 고른 기준을 적으면 이렇습니다.

1. **결과가 같은가.** ㄴ이 여기서 빠졌습니다. 주문이 없는 고객 같은 가장자리 행을 꼭 봅니다.
2. **필요한 만큼만 읽는가.** ㄹ이 여기서 빠졌습니다. "덜 셈"인 숫자는 `analyze`로 확인합니다.
3. **시간 차이가 고칠 만큼인가.** 남은 후보끼리, 그리고 흔한 쿼리와 비교합니다.
