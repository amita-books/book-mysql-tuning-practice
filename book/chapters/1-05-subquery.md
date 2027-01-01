# 1-05 쿼리 안의 쿼리

쿼리 안에 괄호로 넣은 또 하나의 쿼리를 **서브쿼리**라고 합니다. "자동차 업종 고객 중, 1998년에 주문한 적이 **있는** 고객"처럼 조건 안에 또 다른 질문이 들어갈 때 써요. 서브쿼리는 넣는 자리에 따라 하는 일이 다릅니다. 이 장에서 네 자리를 차례로 봅니다.

| 자리 | 모양 | 돌려주는 것 |
| --- | --- | --- |
| `WHERE 열 = (…)` | 값 하나와 비교 | 값 하나 |
| `WHERE 열 IN (…)` · `EXISTS (…)` | 목록 안에 있는가, 맞는 행이 있는가 | 목록 · 있다/없다 |
| `SELECT 열, (…)` | 행마다 값 하나를 계산 | 값 하나 |
| `FROM (…) AS 이름` | 결과를 테이블처럼 씀 | 행 여럿 |

마지막에 두 결과를 이어 붙이는 `UNION`도 봅니다.

## 1. 값 하나를 돌려주는 서브쿼리

"아시아 지역의 나라"를 찾고 싶은데, 나라 테이블에는 지역 이름이 없고 지역 번호(`n_regionkey`)만 있습니다. 지역 번호를 서브쿼리로 찾아 씁니다.

```{.sql file="examples/lab/ch/1-05/01-scalar-in-where.sql"}
-- 1-05 아시아 지역의 나라: 지역 번호를 쿼리로 찾아 쓰기
SELECT n_nationkey, n_name
  FROM nation
 WHERE n_regionkey = (SELECT r_regionkey FROM region WHERE r_name = 'ASIA')
 ORDER BY n_nationkey;
```

| n_nationkey | n_name |
| ---: | --- |
| 8 | INDIA |
| 9 | INDONESIA |
| 12 | JAPAN |
| 18 | CHINA |
| 21 | VIETNAM |

괄호 안 쿼리가 먼저 `ASIA`의 지역 번호(2)를 돌려주고, 바깥 쿼리는 `n_regionkey = 2`로 돕니다. 이렇게 `=` 옆에 쓰는 서브쿼리는 **값 하나**를 돌려줘야 해요. 행이 둘 이상 나오면 오류가 납니다.

## 2. 목록 안에 있는가 — `IN`

`IN (…)`은 "괄호 안 목록에 있는가"를 묻습니다. 목록을 서브쿼리로 만들 수 있어요.

```{.sql file="examples/lab/ch/1-05/02-in-subquery.sql"}
-- 1-05 아시아 지역 나라의 고객은 몇 명인가
SELECT COUNT(*)
  FROM customer
 WHERE c_nationkey IN (SELECT n_nationkey
                         FROM nation
                        WHERE n_regionkey = 2);
```

| COUNT(*) |
| ---: |
| 15053 |

서브쿼리가 나라 번호 다섯 개(8, 9, 12, 18, 21)의 목록을 만들고, 고객의 나라 번호가 그 안에 있으면 남깁니다. 목록을 직접 쓴 `c_nationkey IN (8, 9, 12, 18, 21)`과 같은 뜻이에요.

## 3. 맞는 행이 있는가 — `EXISTS`

이번에는 "자동차 업종 고객 중 1998년에 주문한 적이 있는 고객"을 셉니다.

```{.sql file="examples/lab/ch/1-05/03-exists.sql"}
-- 1-05 자동차 업종 고객 중 1998년에 주문한 고객은 몇 명인가
SELECT COUNT(*)
  FROM customer c
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND EXISTS (SELECT 1
                 FROM orders o
                WHERE o.o_custkey = c.c_custkey
                  AND o.o_orderdate >= '1998-01-01');
```

| COUNT(*) |
| ---: |
| 6945 |

읽는 법이 앞의 둘과 다릅니다.

- 서브쿼리 안에 바깥 테이블의 열(`c.c_custkey`)이 들어 있어요. 그래서 이 서브쿼리는 한 번만 도는 것이 아니라, **바깥의 고객 행마다** "이 고객의 1998년 주문"을 찾는 질문이 됩니다. 이런 서브쿼리를 **상관 서브쿼리**라고 해요.
- `EXISTS (…)`는 서브쿼리가 행을 **하나라도** 돌려주면 참입니다. 몇 행인지, 무슨 값인지는 보지 않아요. 그래서 `SELECT 1`처럼 아무 값이나 씁니다.

같은 질문을 `IN`으로도 쓸 수 있습니다.

```{.sql file="examples/lab/ch/1-05/04-in-same.sql"}
-- 1-05 같은 질문을 IN 으로
SELECT COUNT(*)
  FROM customer c
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND c.c_custkey IN (SELECT o.o_custkey
                         FROM orders o
                        WHERE o.o_orderdate >= '1998-01-01');
```

| COUNT(*) |
| ---: |
| 6945 |

결과는 같습니다. 그럼 둘 중 무엇을 써야 할까요? 이 데이터에서는 어느 쪽이 빠를까요? 이것은 MySQL이 서브쿼리를 **어떻게 실행하느냐**에 달려 있고, 그걸 보는 도구가 1-07의 실행 계획입니다. 4부와 5부에서 `IN`과 `EXISTS`, 그리고 조인을 서로 바꿔 쓰며 재 봐요.

::: note
`EXISTS` 앞에 `NOT`을 붙이면 "맞는 행이 **없는가**"가 됩니다.
:::

## 4. 행마다 값 하나 — `SELECT` 안의 서브쿼리

`SELECT` 목록에 서브쿼리를 넣으면, 결과의 행마다 값 하나를 계산해 열로 붙입니다.

```{.sql file="examples/lab/ch/1-05/05-scalar-in-select.sql"}
-- 1-05 고객 1 ~ 6번의 주문 수를 SELECT 안의 쿼리로
SELECT c.c_custkey,
       (SELECT COUNT(*) FROM orders o WHERE o.o_custkey = c.c_custkey)
         AS orders_n
  FROM customer c
 WHERE c.c_custkey <= 6
 ORDER BY c.c_custkey;
```

::: predict
앞 장 4절에서 `LEFT JOIN` + `COUNT(*)`로 세었을 때, 주문 없는 고객 3번과 6번은 1로 나왔습니다. 이번 쿼리에서 3번과 6번의 `orders_n`은 얼마일까요?

3번 ______ 6번 ______
:::

풀이 1에 있어요. 이런 서브쿼리를 **스칼라 서브쿼리**(값 하나를 돌려주는 서브쿼리)라고 부릅니다. 4부에서 이것을 조인으로 바꾸면 빨라지는지 재 봅니다.

## 5. 결과를 테이블처럼 — `FROM` 안의 서브쿼리

`FROM` 자리에 서브쿼리를 넣으면, 그 결과를 테이블처럼 쓸 수 있습니다. 이것을 **파생 테이블**(derived table)이라고 하고, 반드시 이름을 붙여야 해요. 괄호 뒤에 `AS 이름`으로 붙이는데, `AS`는 빼도 됩니다. 4부부터는 `) x`처럼 이름만 짧게 붙이기도 해요.

"집계한 결과를 다시 집계"할 때 씁니다. 고객별 주문 수를 먼저 세고, 그 숫자들의 가장 작은 값 · 평균 · 가장 큰 값을 구합니다.

```{.sql file="examples/lab/ch/1-05/06-derived-stats.sql"}
-- 1-05 주문이 있는 고객 한 명은 주문을 몇 건쯤 하나
SELECT MIN(n), AVG(n), MAX(n)
  FROM (SELECT o_custkey, COUNT(*) AS n
          FROM orders
         WHERE o_custkey IS NOT NULL
         GROUP BY o_custkey) AS per_customer;
```

| MIN(n) | AVG(n) | MAX(n) |
| ---: | ---: | ---: |
| 1 | 14.5571 | 41 |

주문이 있는 고객만 보면 평균 약 14.6건입니다. 1-01에서 "평균 10건"이라고 했던 것은 주문 없는 고객까지 넣은 숫자였어요.

또 하나, 월별로 집계한 결과에서 조건에 맞는 달만 고릅니다.

```{.sql file="examples/lab/ch/1-05/07-derived-monthly.sql"}
-- 1-05 1996년 월별 주문 수에서 9,600건이 넘는 달
SELECT ym, orders_n
  FROM (SELECT DATE_FORMAT(o_orderdate, '%Y-%m') AS ym, COUNT(*) AS orders_n
          FROM orders
         WHERE o_orderdate >= '1996-01-01' AND o_orderdate < '1997-01-01'
         GROUP BY ym) AS monthly
 WHERE orders_n > 9600
 ORDER BY ym;
```

| ym | orders_n |
| --- | ---: |
| 1996-01 | 9689 |
| 1996-07 | 9638 |
| 1996-08 | 9963 |
| 1996-10 | 9671 |
| 1996-12 | 9638 |

`DATE_FORMAT(날짜, '%Y-%m')`은 날짜를 `1996-03` 같은 글자로 바꾸는 함수입니다. `%Y`는 네 자리 연도, `%m`은 두 자리 달이에요.

바깥의 `WHERE orders_n > 9600`은 집계 결과로 거르니, 앞 장의 `HAVING`으로도 쓸 수 있습니다. 파생 테이블로 쓰면 "월별 집계"라는 덩어리를 그대로 두고 바깥에서 고르는 모양이 돼요. 5부에 "월별 집계는 다른 화면에서도 쓰니 그대로 두고 싶다"는 요구가 나옵니다.

## 6. 결과 이어 붙이기 — `UNION`

`UNION`은 서브쿼리는 아니지만, 쿼리 두 개를 하나로 묶는다는 점에서 함께 봅니다. 두 `SELECT`의 결과를 위아래로 이어 붙여요. 열의 개수와 순서가 같아야 합니다.

```{.sql file="examples/lab/ch/1-05/08-union-all.sql"}
-- 1-05 두 결과를 이어 붙이기: UNION ALL
SELECT c_custkey FROM customer WHERE c_custkey <= 3
UNION ALL
SELECT c_custkey FROM customer WHERE c_custkey >= 2 AND c_custkey <= 4;
```

```{.sql file="examples/lab/ch/1-05/09-union.sql"}
-- 1-05 두 결과를 이어 붙이고 겹치는 행은 하나로: UNION
SELECT c_custkey FROM customer WHERE c_custkey <= 3
UNION
SELECT c_custkey FROM customer WHERE c_custkey >= 2 AND c_custkey <= 4;
```

::: predict
위의 쿼리는 1 · 2 · 3, 아래쪽 `SELECT`는 2 · 3 · 4를 돌려줍니다. 두 쿼리의 결과는 각각 몇 행일까요?

`UNION ALL` ______ 행, `UNION` ______ 행
:::

풀이 2에 있습니다.

## 할 수 있다

- [ ] `=` 옆의 서브쿼리는 값 하나를 돌려줘야 한다는 것을 안다.
- [ ] `IN (서브쿼리)`와 `EXISTS (서브쿼리)`로 같은 질문을 쓸 수 있다.
- [ ] 상관 서브쿼리가 바깥 행마다 도는 질문이라는 것을 설명할 수 있다.
- [ ] 파생 테이블로 집계한 결과를 다시 집계하거나 거를 수 있다.
- [ ] `UNION ALL`과 `UNION`의 차이를 말할 수 있다.

## 풀이 {.answers}

### 풀이 1 — 스칼라 서브쿼리의 주문 수

| c_custkey | orders_n |
| ---: | ---: |
| 1 | 8 |
| 2 | 12 |
| 3 | 0 |
| 4 | 16 |
| 5 | 10 |
| 6 | 0 |

3번과 6번 모두 **0**입니다. 서브쿼리 `SELECT COUNT(*) FROM orders WHERE o_custkey = 3`은 맞는 행이 없는 테이블에서 행을 세니 0이에요. `LEFT JOIN`처럼 `NULL`로 채운 행이 생기지 않습니다.

같은 "고객마다 주문 수"라도 쓰는 법에 따라 주문 없는 고객의 숫자가 달라질 수 있어요. 고쳐 쓸 때는 이런 가장자리의 행(주문 없는 고객, 비회원 주문)에서 결과가 같은지 꼭 확인합니다.

### 풀이 2 — `UNION ALL`과 `UNION`

`UNION ALL`은 **6행**(1, 2, 3, 2, 3, 4), `UNION`은 **4행**(1, 2, 3, 4)입니다.

- `UNION ALL`은 그대로 이어 붙입니다.
- `UNION`은 이어 붙인 뒤 똑같은 행을 하나만 남깁니다. 앞 장의 `DISTINCT`처럼 결과를 모아 비교하는 일이 더 들어요.

겹칠 일이 없거나 겹쳐도 되면 `UNION ALL`을 씁니다. 겹치는 행을 없애야 할 때만 `UNION`을 써요. 3부에 `OR` 조건을 `UNION`으로 나누는 장이 있는데, 거기서 둘 중 무엇을 고를지가 결과를 바꿉니다.

검증 환경에서는 두 결과가 1부터 차례로 나왔지만, `ORDER BY`가 없으니 순서는 약속되지 않습니다(1-01).
