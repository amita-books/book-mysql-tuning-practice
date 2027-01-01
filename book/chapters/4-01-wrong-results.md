# 4-01 틀린 줄 모르는 쿼리

이 장에서는 쿠폰을 보내려는 마케팅 요청 두 건을 받습니다. 두 쿼리 모두 오류 없이 돌고, 결과도 그럴듯해 보여요. 그런데 둘 다 틀립니다. 이 장의 예측 질문은 "몇 ms?"가 아니라 **"몇 행?"**입니다.

## 첫 요청: 한 번도 주문하지 않은 고객

### 요구

> 자동차(`AUTOMOBILE`) 업종 고객 중 주문을 한 번도 하지 않은 고객에게 첫 주문 쿠폰을 보내려고 합니다. 고객 번호와 이름을 주세요.

쓸 수 있는 것: `orders(o_custkey, o_orderdate)`에 `idx_orders_cust_date`가 있습니다. 2-02에서 본 대로 `o_custkey`가 비어 있는 비회원 주문이 있어요.

### 1. 먼저 써 보기

`work/my06.sql`에 씁니다.

### 2. 흔한 쿼리 {.newpage}

"주문한 고객 목록에 없는 고객"을 그대로 옮기면 `NOT IN`이 됩니다.

```{.sql file="examples/lab/before/06.sql"}
-- 06 고치기 전 — 자동차(AUTOMOBILE) 업종 고객 중 주문이 한 번도 없는 고객
SELECT c_custkey, c_name
  FROM customer
 WHERE c_mktsegment = 'AUTOMOBILE'
   AND c_custkey NOT IN (SELECT o_custkey FROM orders)
 ORDER BY c_custkey;
```

### 3. 예측

자동차 업종 고객은 14,881명이고, 그중 주문이 있는 고객은 9,906명입니다.

::: predict
이 쿼리는 몇 행을 돌려줄까요? ______
:::

### 4. 돌려 보고 문제 찾기

```console
docker compose exec mysql bash lab.sh check 06 before/06.sql
```

결과는 **풀이 1**에 있습니다. 숫자가 예측과 다르면 왜 그런지 생각해 보고, 막히면 **풀이 2**(힌트)를 봅니다.

### 5. 고쳐 보기

```console
docker compose exec mysql bash lab.sh check 06 work/my06.sql
```

답안은 **풀이 3**에 있습니다.

## 사이: 0명을 믿었을까

예측을 적어 두지 않고 첫 요청의 쿼리를 돌렸다면 어땠을까요? "자동차 업종 고객은 다 한 번씩은 샀구나" 하고 0명이라고 답했을지도 모릅니다. 오류도 경고도 없었으니까요.

그래서 두 번째 요청은 행 수 예측부터 시작합니다.

## 둘째 요청: 고객마다 마지막 주문 한 건

### 요구

> 나라 7 고객마다 가장 최근 주문을 한 건씩 주세요. 같은 날 주문이 여럿이면 주문 키가 큰 것으로요. 그 주문 금액에 맞춰 쿠폰 금액을 정하려고 합니다.

쓸 수 있는 것: `idx_orders_cust_date`(고객, 주문일).

### 1. 먼저 예측하기

쿼리를 쓰기 전에 결과의 행 수를 정합니다.

```console
docker compose exec mysql bash lab.sh file ch/4-01/00-has-orders.sql
```

나라 7 고객 중 주문이 있는 고객은 2,000명입니다. "고객마다 한 건"이니 답은 **2,000행**이어야 해요. 이 숫자를 적어 두고 `work/my09.sql`에 씁니다.

### 2. 흔한 쿼리 {.newpage}

"그 고객의 가장 늦은 주문일과 같은 날의 주문"을 찾습니다.

```{.sql file="examples/lab/before/09.sql"}
-- 09 고치기 전 — 나라 7 고객마다 마지막 주문 1건 (같은 날이면 주문 키가 큰 것)
SELECT c.c_custkey, o.o_orderkey, o.o_orderdate, o.o_totalprice
  FROM customer c
  JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_nationkey = 7
   AND o.o_orderdate = (SELECT MAX(o2.o_orderdate) FROM orders o2
                         WHERE o2.o_custkey = c.c_custkey)
 ORDER BY c.c_custkey;
```

### 3. 예측

::: predict
이 쿼리는 2,000행을 돌려줄까요? ______
:::

### 4. 돌려 보고 문제 찾기

```console
docker compose exec mysql bash lab.sh check 09 before/09.sql
```

결과는 **풀이 4**에 있습니다. 막히면 **풀이 5**(힌트)를 봅니다.

### 5. 고쳐 보기

```console
docker compose exec mysql bash lab.sh check 09 work/my09.sql
```

답안은 **풀이 6**에 있습니다.

## 저녁: 두 요청을 나란히

| | 첫 요청(06) | 둘째 요청(09) |
| --- | --- | --- |
| 틀린 결과 | 0행(답 4,975행) | 2,006행(답 2,000행) |
| 틀린 곳 | 비어 있는 `o_custkey` | 같은 날의 주문 두 건 |
| 오류 · 경고 | 없음 | 없음 |

두 쿼리 모두 2부에서 본 데이터의 가장자리에서 틀렸습니다. 비어 있는 값과 같은 값이에요. 쿼리를 고칠 때는 대개 몇 행을 손으로 확인하는데, 그 몇 행이 가장자리가 아니면 틀린 것이 보이지 않습니다. 그래서 전체 행 수를 먼저 예측하고, 채점기가 결과를 먼저 봅니다.

## 할 수 있다

- [ ] 서브쿼리에 `NULL`이 하나라도 있으면 `NOT IN`이 0행이 된다는 것을 설명할 수 있다.
- [ ] "없는 것 찾기"를 `NOT EXISTS`로 쓸 수 있다.
- [ ] "그룹마다 한 건" 쿼리를 쓰기 전에 결과 행 수를 먼저 구할 수 있다.
- [ ] 같은 값이 여럿일 때의 순서를 `ORDER BY`에 끝까지 적을 수 있다.
- [ ] `LATERAL`과 `LIMIT 1`로 그룹마다 한 건을 고를 수 있다.

## 풀이 {.answers}

### 풀이 1 — 첫 요청: 돌려 본 결과

```text
문제 06 — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 0행 · 213.98 ms · 읽은 행 75000
  답안    : 4975행 · 73.24 ms · 읽은 행 84906
```

**0행입니다.** 14,881 − 9,906 = 4,975명이 나와야 하는데 한 명도 나오지 않았어요.

### 풀이 2 — 첫 요청: 힌트

`SELECT o_custkey FROM orders`의 결과에는 비회원 주문의 `NULL`이 22,172개 들어 있습니다. 고객 5번이 이 목록에 없다고 하려면, 목록의 모든 값과 "같지 않다"가 참이어야 해요. `5 <> NULL`은 무엇일까요? 1-02 풀이 2의 표에서 `AND`의 줄을 보세요.

### 풀이 3 — 첫 요청: 답안

```{.sql file="examples/lab/answers/06.sql"}
-- 06 답안 — NOT EXISTS 는 서브쿼리 쪽 NULL 에 흔들리지 않습니다
SELECT c.c_custkey, c.c_name
  FROM customer c
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND NOT EXISTS (SELECT 1 FROM orders o WHERE o.o_custkey = c.c_custkey)
 ORDER BY c.c_custkey;
```

**이 패턴의 이름: 없는 것은 `NOT IN` 대신 `NOT EXISTS`로 찾기.**

**왜 틀렸나.** `c_custkey NOT IN (목록)`은 "목록의 값 하나하나와 같지 않다"를 모두 `AND`로 이은 것과 같습니다. 목록에 `NULL`이 있으면 그 자리는 `5 <> NULL`, 곧 모름이 돼요. 다른 값과 모두 달라 참이 이어져도 `참 AND 모름`은 모름이고, `WHERE`는 참인 행만 남깁니다. 그래서 **목록에 `NULL`이 하나만 있어도 모든 고객이 빠집니다.** 1-02의 표 그대로예요.

`NOT EXISTS`는 "이 고객의 주문이 한 건이라도 있는가"를 고객마다 묻습니다. `o.o_custkey = c.c_custkey`는 비회원 주문에서 모름이라 그 주문을 짝으로 치지 않을 뿐, 결과 전체를 흔들지 않아요.

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| c | index | PRIMARY | 73897 | Using where |
| o | ref | idx_orders_cust_date | 15 | Using where; Not exists; Using index |

`Not exists`는 짝을 하나 찾으면 그 고객은 더 찾지 않는다는 표시입니다. 읽은 행 84,906은 고객 75,000명과, 주문이 있는 고객 9,906명마다 첫 주문 하나씩을 더한 수예요. 시간도 214 ms에서 73 ms로 줄었지만, 이 문제에서 중요한 것은 결과입니다.

다른 답도 두 가지 재 봤습니다. 둘 다 결과는 맞아요.

```{.sql file="examples/lab/ch/4-01/01-not-in-not-null.sql"}
-- 4-01 NOT IN을 쓰되 서브쿼리에서 비어 있는 값을 뺀 경우
SELECT c_custkey, c_name
  FROM customer
 WHERE c_mktsegment = 'AUTOMOBILE'
   AND c_custkey NOT IN (SELECT o_custkey FROM orders
                          WHERE o_custkey IS NOT NULL)
 ORDER BY c_custkey;
```

```{.sql file="examples/lab/ch/4-01/02-left-join-null.sql"}
-- 4-01 LEFT JOIN으로 짝이 없는 고객을 찾는 경우 (1-04)
SELECT c.c_custkey, c.c_name
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_mktsegment = 'AUTOMOBILE'
   AND o.o_orderkey IS NULL
 ORDER BY c.c_custkey;
```

| 쿼리 | 결과 | 시간 | 읽은 행 |
| --- | ---: | ---: | ---: |
| `NOT EXISTS`(답안) | 4,975행 | 72.51 ms | 84,906 |
| `NOT IN` + `IS NOT NULL` | 4,975행 | 231.31 ms | 75,000 (덜 셈) |
| `LEFT JOIN` + `IS NULL` | 4,975행 | 73.17 ms | 84,906 |

`NOT IN`에 `IS NOT NULL`을 붙이면 결과는 맞지만, 서브쿼리 결과 전체(주문 72만여 건의 고객 번호)를 먼저 만들어 두고 비교해서 시간이 세 배 걸렸습니다. 읽은 행 75,000은 그 서브쿼리 안을 세지 않은 수라 "덜 셈"이에요(2-03). `LEFT JOIN`은 MySQL이 `NOT EXISTS`와 같은 계획(`Not exists`)으로 돌렸습니다. 이 책은 뜻이 바로 읽히는 `NOT EXISTS`를 답안으로 둡니다.

**주의할 것.** `NOT IN (1, 2, NULL)`처럼 목록을 직접 적어도 같은 일이 생깁니다. 지금 `NULL`이 없는 열이라도, 나중에 비어 있는 값이 들어오면 그날부터 틀립니다.

### 풀이 4 — 둘째 요청: 돌려 본 결과

```text
문제 09 — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 2006행 · 73.90 ms · 읽은 행 164477
  답안    : 2000행 · 75.68 ms · 읽은 행 77000
```

**2,006행입니다.** 고객은 2,000명인데 6행이 더 나왔어요.

### 풀이 5 — 둘째 요청: 힌트

고객이 마지막 주문일에 주문을 두 건 했다면, `o.o_orderdate = MAX(…)`에 맞는 주문은 몇 건일까요? 그리고 요구에 있던 "같은 날이면 주문 키가 큰 것"은 쿼리의 어디에 있나요?

### 풀이 6 — 둘째 요청: 답안

마지막 주문일에 주문이 두 건인 고객이 6명 있었습니다.

```{.sql file="examples/lab/ch/4-01/05-ties.sql"}
-- 4-01 나라 7 고객 중 마지막 주문일에 주문이 두 건 이상인 고객
SELECT o.o_custkey, o.o_orderdate, COUNT(*) AS orders_n
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_nationkey = 7
   AND o.o_orderdate = (SELECT MAX(o2.o_orderdate) FROM orders o2
                         WHERE o2.o_custkey = o.o_custkey)
 GROUP BY o.o_custkey, o.o_orderdate
HAVING COUNT(*) > 1
 ORDER BY o.o_custkey;
```

| o_custkey | o_orderdate | orders_n |
| ---: | --- | ---: |
| 18082 | 1998-01-26 | 2 |
| 23953 | 1998-06-03 | 2 |
| 32545 | 1997-10-19 | 2 |
| 34693 | 1998-07-10 | 2 |
| 48662 | 1998-03-20 | 2 |
| 57371 | 1996-12-03 | 2 |

고객 18082는 1998-01-26에 주문 878052(132,278.55)와 1926660(48,295.73)을 했어요. 흔한 쿼리는 둘 다 냈고, 쿠폰 금액을 정하는 쪽에서는 어느 금액을 쓸지 모르게 됩니다. 요구의 "같은 날이면 주문 키가 큰 것"이 쿼리에 없었던 거예요.

```{.sql file="examples/lab/answers/09.sql"}
-- 09 답안 — 고객마다 인덱스를 거꾸로 1건만 읽습니다 (LATERAL + LIMIT 1)
-- o_custkey DESC는 MySQL이 인덱스 순서를 알아보게 하려고 넣었습니다 (4-01)
SELECT c.c_custkey, x.o_orderkey, x.o_orderdate, x.o_totalprice
  FROM customer c,
       LATERAL (SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice
                  FROM orders o
                 WHERE o.o_custkey = c.c_custkey
                 ORDER BY o.o_custkey DESC, o.o_orderdate DESC,
                          o.o_orderkey DESC
                 LIMIT 1) x
 WHERE c.c_nationkey = 7
 ORDER BY c.c_custkey;
```

**이 패턴의 이름: 그룹마다 한 건은 순서를 끝까지 정하고 `LIMIT 1`.**

**`LATERAL`이 처음 나왔습니다.** `FROM` 안의 서브쿼리(파생 테이블, 1-05)는 보통 바깥 테이블의 열을 볼 수 없어요. 앞에 `LATERAL`을 붙이면 왼쪽에 있는 테이블(`c`)의 행마다 서브쿼리를 한 번씩 돌리고, 그 안에서 `c.c_custkey`를 쓸 수 있습니다. 상관 서브쿼리(1-05)를 `FROM`에 둔 것이라고 보면 됩니다. MySQL 8.0.14부터 쓸 수 있어요.

**`FROM customer c, LATERAL (…) x`의 쉼표.** `FROM`에 테이블을 쉼표로 늘어놓으면, `ON` 조건 없이 잇는 조인과 같습니다. 짝을 맞추는 조건은 서브쿼리 안의 `WHERE o.o_custkey = c.c_custkey`가 맡아요. 검증 환경에서 쉼표를 `JOIN LATERAL (…) AS x ON TRUE`로 바꿔 돌려도 결과가 같았습니다. 괄호 뒤의 `x`는 파생 테이블의 이름이에요(1-05 5절, `AS`를 뺀 모양).

**왜 맞나.** 고객마다 그 고객의 주문을 "주문일 늦은 순, 같은 날이면 주문 키 큰 순"으로 세우고 맨 앞 한 건만 가져옵니다. 같은 날 주문이 둘이어도 순서가 정해져 있으니 한 건만 나와요. 고객 18082는 1926660 하나만 나옵니다.

순서를 끝까지 정하지 않으면 어떻게 될까요? `ORDER BY o.o_orderdate DESC`만 쓴 `ch/4-01/03-lateral-no-tiebreak.sql`은 2,000행을 냈지만 채점기는 "다름"이라고 했습니다. 고객 34693과 57371에서 주문 키가 **작은** 주문(744900, 1709347)을 골랐어요. 행 수는 맞는데 내용이 틀린 경우입니다. 1-01 5절에서 본 대로, 같은 값끼리의 순서는 약속되지 않습니다.

**`o.o_custkey DESC`는 왜 넣었나.** 서브쿼리 안에서 `o_custkey`는 늘 한 값이라 정렬에는 아무 영향이 없어요. 그런데 이것을 빼고 `ORDER BY o.o_orderdate DESC, o.o_orderkey DESC`만 쓰면, 검증 환경의 MySQL은 그 고객의 주문을 모두 읽어 정렬한 뒤 한 건을 골랐습니다(`lab.sh analyze`에 `Sort`가 나오고, 고객마다 평균 9.8행을 읽음). 인덱스 `idx_orders_cust_date`의 순서인 (고객, 주문일, 주문 키)를 그대로 적어 주니, 인덱스를 거꾸로 읽다가 한 행에서 멈췄어요(`analyze`에 `(reverse)`, 고객마다 1행 이하).

| 쿼리 | 결과 | 시간 | 읽은 행 |
| --- | --- | ---: | ---: |
| 흔한 쿼리 | 2,006행(틀림) | 73.90 ms | 164,477 |
| `ORDER BY`에 `o_custkey` 없이(`04-lateral-sort.sql`) | 2,000행 | 88.68 ms | 77,000 (덜 셈) |
| 답안 | 2,000행 | 75.68 ms | 77,000 (덜 셈) |

두 `LATERAL` 쿼리의 읽은 행이 같게 나온 것은 채점기가 `LATERAL` 안에서 읽은 행을 세지 않기 때문입니다(2-03의 "덜 셈"). 이럴 때는 `analyze`로 봅니다.

**고쳐도 빨라지지 않았습니다.** 흔한 쿼리가 74 ms, 답안이 76 ms예요. 4부에서는 이런 문제가 나옵니다. 흔한 쿼리가 틀렸으니 비교할 것은 시간이 아니라 결과입니다. 고객 테이블 75,000행을 다 읽는 부분(`c_nationkey`에 인덱스가 없음)이 두 쿼리에 똑같이 남아 있어서, 시간은 비슷하게 나와요.
