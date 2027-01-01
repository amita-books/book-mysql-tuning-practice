# 3-03 검색창 하나로 이메일이나 주문번호

## 요구

> 고객센터 화면의 검색창은 하나입니다. 상담원이 무엇을 넣든 이메일이 같은 고객의 주문과 주문번호가 같은 주문을 모두 보여 주세요. 주문 키 순으로요.

쓸 수 있는 것: `customer.c_email`에 유니크 인덱스 `uk_customer_email`, `orders.o_orderno`에 유니크 인덱스 `uk_orders_no`, `orders(o_custkey, o_orderdate)`에 인덱스 `idx_orders_cust_date`가 있습니다.

이 장에서는 검색창에 `cust17081@example.test`와 `0001234567`이 함께 들어왔다고 칩니다.

## 1. 먼저 써 보기

`work/my04.sql`에 씁니다.

## 2. 흔한 쿼리 {.newpage}

"이메일이 같거나 주문번호가 같거나"를 그대로 옮깁니다.

```{.sql file="examples/lab/before/04.sql"}
-- 04 고치기 전 — 고객 이메일이나 주문번호, 둘 중 하나로 주문 찾기
SELECT o.o_orderkey, o.o_orderno, c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_email = 'cust17081@example.test'
    OR o.o_orderno = '0001234567'
 ORDER BY o.o_orderkey;
```

## 3. 예측

::: predict
1. 조건 두 개는 모두 유니크 인덱스가 있는 열입니다. 읽은 행은 몇 개쯤일까요? ______
2. 결과는 몇 행일까요? 고객 17081의 주문은 14건이고, 주문 `0001234567`은 다른 고객의 주문입니다. ______
:::

## 4. 돌려 보고 문제 찾기

```console
docker compose exec mysql bash lab.sh check 04 before/04.sql
docker compose exec mysql bash lab.sh explain before/04.sql
```

결과와 계획은 **풀이 1**에 있습니다. 막히면 **풀이 2**, **풀이 3**을 봅니다.

## 5. 고쳐 보기

```console
docker compose exec mysql bash lab.sh check 04 work/my04.sql
```

답안은 **풀이 4**에 있습니다. `UNION`과 `UNION ALL` 중 무엇을 골랐는지, 왜 골랐는지도 적어 두세요. 풀이 4에서 두 가지를 재 봅니다.

## 더 해 보기

`OR`의 두 조건이 **한 테이블**에 있으면 어떨까요?

```{.sql file="examples/lab/ch/3-03/05-or-one-table.sql"}
-- 3-03 OR의 두 조건이 한 테이블에 있을 때
SELECT o_orderkey, o_orderno, o_orderdate
  FROM orders
 WHERE o_custkey = 17081
    OR o_orderno = '0001234567'
 ORDER BY o_orderkey;
```

`measure`와 `explain`으로 재 보고, `type` 칸에 무엇이 나오는지 보세요. 답은 **풀이 5**에 있습니다.

## 할 수 있다

- [ ] 서로 다른 테이블의 열을 `OR`로 이으면 인덱스로 좁히지 못한다는 것을 안다.
- [ ] `OR` 조건을 `UNION`으로 나눠, 갈래마다 자기 인덱스를 쓰게 할 수 있다.
- [ ] 두 갈래에 다 맞는 행이 있을 때 `UNION ALL`이 결과를 바꾼다는 것을 안다.
- [ ] 고른 열이 행을 가려내지 못하면 `UNION`이 결과를 바꾼다는 것을 안다.

## 풀이 {.answers}

### 풀이 1 — 돌려 본 결과와 계획

```text
문제 04 — 결과: 같음 (행 순서까지)
  내 쿼리 : 15행 · 1439.35 ms · 읽은 행 1477828
  답안    : 15행 · 0.59 ms · 읽은 행 45
```

| table | type | possible_keys | key | ref | rows |
| --- | --- | --- | --- | --- | ---: |
| o | index | uk_orders_no,idx_orders_cust_date | PRIMARY | NULL | 743102 |
| c | eq_ref | PRIMARY,uk_customer_email | PRIMARY | tpch.o.o_custkey | 1 |

(칸 일부만 실었습니다. 두 줄 모두 `Extra`는 `Using where`.)

결과 15행(고객 17081의 14건 + 주문 `0001234567` 1건)은 맞습니다. 읽은 행은 약 148만, 시간은 1.4초예요. 3부에서 지금까지 본 것 중 가장 느립니다.

계획은 주문을 기본 키 순으로 전부 읽고(`o`, `index`, `PRIMARY`), 주문마다 고객을 기본 키로 찾아갑니다(`c`, `eq_ref`). 그런 다음에야 두 조건을 봐요. `possible_keys`에는 `uk_orders_no`도 `uk_customer_email`도 올라 있지만 둘 다 `key`가 되지 못했습니다. 기본 키 순으로 읽는 것은 `ORDER BY o.o_orderkey` 때문이에요. 이미 순서대로 읽었으니 따로 정렬하지 않아도 됩니다.

### 풀이 2 — 힌트 1

`uk_orders_no`만 써서 주문을 좁혔다고 해 봅시다. 주문번호가 다르지만 이메일이 맞는 주문은 어떻게 될까요? 반대로 `uk_customer_email`만 써서 고객을 좁히면요? 한 테이블의 인덱스로는 `OR`의 다른 쪽에 맞는 행을 놓칩니다. 그래서 MySQL은 모든 행을 잇고 나서 두 조건을 봐요.

### 풀이 3 — 힌트 2

"이메일로 찾은 주문"과 "주문번호로 찾은 주문"을 따로 구하면, 각각은 자기 인덱스를 쓸 수 있습니다. 두 결과를 하나로 이어 붙이는 방법을 1-05 6절에서 봤어요.

### 풀이 4 — 답안

```{.sql file="examples/lab/answers/04.sql"}
-- 04 답안 — 테이블마다 자기 인덱스를 쓰도록 둘로 나눠 합칩니다
SELECT o.o_orderkey, o.o_orderno, c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_email = 'cust17081@example.test'
UNION
SELECT o.o_orderkey, o.o_orderno, c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderno = '0001234567'
 ORDER BY o_orderkey;
```

| id | select_type | table | type | key | rows |
| ---: | --- | --- | --- | --- | ---: |
| 1 | PRIMARY | c | const | uk_customer_email | 1 |
| 1 | PRIMARY | o | ref | idx_orders_cust_date | 14 |
| 2 | UNION | o | const | uk_orders_no | 1 |
| 2 | UNION | c | const | PRIMARY | 1 |
| 3 | UNION RESULT | `<union1,2>` | ALL | NULL | NULL |

| | 시간 | 읽은 행 |
| --- | ---: | ---: |
| 고치기 전 | 1439.35 ms | 1,477,828 |
| 고친 후 | 0.59 ms | 45 |

**이 패턴의 이름: 테이블이 다른 `OR`는 `UNION`으로 나누기.**

`select_type`의 `PRIMARY`는 기본 키가 아니라 "바깥 쿼리 또는 첫 갈래"라는 뜻이고, `UNION`은 둘째 갈래부터, `UNION RESULT`는 갈래들을 합친 결과입니다. `key` 칸의 `PRIMARY`(기본 키 인덱스)와 이름만 같아요.

**왜 바뀌나.** 첫 갈래(`id` 1)는 이메일 인덱스로 고객 하나를 찾고, 그 고객의 주문을 `idx_orders_cust_date`로 찾습니다. 둘째 갈래(`id` 2)는 주문번호 인덱스로 주문 하나를 찾고 그 고객을 기본 키로 찾아요. 마지막 줄 `UNION RESULT`가 두 결과를 모아 겹치는 행을 지우고 정렬합니다(`Using temporary; Using filesort`). 정렬할 행이 15개뿐이라 짧습니다.

맨 끝의 `ORDER BY`는 두 갈래를 합친 결과 전체에 걸립니다. 그래서 `o.o_orderkey`가 아니라 결과의 열 이름 `o_orderkey`로 씁니다.

**`UNION`인가, `UNION ALL`인가.** 1-05 6절에서 `UNION ALL`은 그대로 이어 붙이고, `UNION`은 똑같은 행을 하나로 줄인다고 했습니다. 이 장의 검색에서는 둘이 서로 다른 방식으로 틀릴 수 있어요. 두 경우를 재 봤습니다.

첫째, **두 갈래에 다 맞는 행이 있으면 `UNION ALL`은 그 행을 두 번 냅니다.** 상담원이 고객 17081의 이메일과 그 고객의 주문번호 `0000123456`을 함께 넣었다고 해 봅시다.

```{.sql file="examples/lab/ch/3-03/02-union-all-overlap.sql"}
-- 3-03 두 조건에 다 맞는 주문이 있을 때: UNION ALL
SELECT o.o_orderkey, o.o_orderno, c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_email = 'cust17081@example.test'
UNION ALL
SELECT o.o_orderkey, o.o_orderno, c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderno = '0000123456'
 ORDER BY o_orderkey;
```

| 쿼리 | 결과 |
| --- | ---: |
| `OR`로 쓴 원래 쿼리(`ch/3-03/01-or-overlap.sql`) | 14행 |
| `UNION ALL`로 나눈 쿼리 | 15행 |

`UNION ALL`의 결과 앞부분입니다. 주문 123456이 두 번 나와요.

| o_orderkey | o_orderno | c_email | o_orderdate |
| ---: | --- | --- | --- |
| 123456 | 0000123456 | cust17081@example.test | 1994-07-08 |
| 123456 | 0000123456 | cust17081@example.test | 1994-07-08 |
| 192928 | 0000192928 | cust17081@example.test | 1994-04-25 |

`OR`는 한 행이 조건 두 개에 다 맞아도 한 번만 냅니다. `UNION`은 겹친 행을 지우니 14행으로 맞아요.

둘째, **고른 열로 행이 가려지지 않으면 `UNION`이 서로 다른 행을 하나로 합칩니다.** 화면에 이메일과 주문일만 보여 준다고 `o_orderkey`를 빼면 어떻게 될까요?

```{.sql file="examples/lab/ch/3-03/04-union-no-key.sql"}
-- 3-03 주문 키를 빼고 고른 경우: UNION
SELECT c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_email = 'cust17081@example.test'
UNION
SELECT c.c_email, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderno = '0001234567'
 ORDER BY o_orderdate;
```

| 쿼리 | 결과 |
| --- | ---: |
| `OR`로 쓴 쿼리(`ch/3-03/03-or-no-key.sql`) | 15행 |
| `UNION`으로 나눈 쿼리 | 14행 |

고객 17081은 1997-06-24에 주문을 두 건 했습니다(주문 1753445, 1786082). 고른 열만 보면 두 행이 똑같아서 `UNION`이 하나를 지웠어요.

그래서 정리하면 이렇습니다.

- 두 갈래가 겹칠 수 있으면 `UNION`을 쓰고, **행을 가려내는 열(여기서는 `o_orderkey`)을 결과에 넣습니다.**
- 두 갈래가 절대 겹치지 않는다고 말할 수 있을 때만 `UNION ALL`을 씁니다. 겹친 행을 지우는 일이 없어 조금 가볍습니다.

이 장의 검색은 같은 주문이 두 갈래에 다 맞을 수 있으니, 답안은 `o_orderkey`를 넣은 `UNION`입니다.

### 풀이 5 — 더 해 보기의 답

```text
ch/3-03/05-or-one-table.sql — 결과 15행 · 0.30 ms · 읽은 행 15
```

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| orders | index_merge | idx_orders_cust_date,uk_orders_no | 15 | Using sort_union(…); Using where; Using filesort |

`type: index_merge`는 인덱스 두 개로 각각 찾은 결과를 합쳤다는 뜻입니다(`sort_union`). **조건 두 개가 한 테이블에 있으면 MySQL이 `UNION`과 비슷한 일을 스스로 해요.** 이 장의 문제가 느렸던 것은 두 조건이 서로 다른 테이블에 있었기 때문입니다. 다만 MySQL이 늘 이 계획을 고르지는 않으니, 한 테이블의 `OR`도 `explain`으로 확인합니다.
