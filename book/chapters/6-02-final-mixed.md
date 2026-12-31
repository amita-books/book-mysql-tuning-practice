# 6-02 책 끝 섞인 문제

마지막 문제 여섯 개입니다. 실무 화면에서 받을 법한 요구로 골랐어요. 이번에는 세 가지가 섞여 있습니다.

- 패턴 하나로 끝나는 문제
- **패턴 둘이 겹친** 문제
- **고칠 필요가 없는** 문제

6-01의 순서대로 보세요. 고칠 필요가 없다고 판단했다면 흔한 쿼리를 그대로 `work/`에 복사해 채점하고, 왜 그렇게 판단했는지 한 줄로 적어 둡니다. 그 판단도 답입니다.

```console
docker compose exec mysql bash lab.sh check e1 work/e1.sql
```

## 문제 e1

> 주문 검색 화면에서 주문번호 칸에 123456을 넣고, 고객 번호 칸은 비웠습니다. 화면은 주문번호를 숫자로 넘깁니다.

```{.sql file="examples/lab/before/e1.sql"}
-- e1 고치기 전 — 검색 화면: 주문번호 123456(숫자로 받음), 고객 번호는 비움
SELECT o_orderkey, o_orderno, o_custkey, o_orderdate
  FROM orders
 WHERE o_orderno = IFNULL(123456, o_orderno)
   AND o_custkey = IFNULL(NULL, o_custkey);
```

## 문제 e2

> 고객 상세 화면에 그 고객의 최근 주문 10건을 보여 줍니다. 고객 17081로 재 주세요.

```{.sql file="examples/lab/before/e2.sql"}
-- e2 고치기 전 — 고객 17081의 최근 주문 10건
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey = 17081
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 10;
```

## 문제 e3

> 업종마다 1998년에 주문하지 않은 고객이 몇 명인지 주세요. 업종별 쿠폰 예산을 잡으려고 합니다.

```{.sql file="examples/lab/before/e3.sql"}
-- e3 고치기 전 — 업종마다 1998년에 주문하지 않은 고객 수
SELECT c_mktsegment, COUNT(*) AS customers_n
  FROM customer
 WHERE c_custkey NOT IN (SELECT o_custkey FROM orders
                          WHERE o_orderdate >= '1998-01-01')
 GROUP BY c_mktsegment
 ORDER BY c_mktsegment;
```

## 문제 e4

> 1996년 고객별 주문 수를 내려받습니다. 고객 번호와 건수 두 열만요.

```{.sql file="examples/lab/before/e4.sql"}
-- e4 고치기 전 — 1996년 고객별 주문 수 (고객 번호와 건수만 내려받음)
SELECT o_custkey, COUNT(*) AS orders_n
  FROM orders
 WHERE YEAR(o_orderdate) = 1996
   AND o_custkey IS NOT NULL
 GROUP BY o_custkey
 ORDER BY o_custkey;
```

## 문제 e5

> `Brand#13` 부품을 포장(`p_container`)별로 묶어, 예전 시스템 재고 합계가 큰 포장 5개를 주세요.

```{.sql file="examples/lab/before/e5.sql"}
-- e5 고치기 전 — Brand#13 부품의 포장별 예전 시스템 재고, 합계 상위 5개
SELECT p.p_container, COUNT(*) AS parts_n, SUM(s.ls_qty) AS qty
  FROM part p
  JOIN legacy_stock s ON s.ls_p_code = p.p_code
 WHERE p.p_brand = 'Brand#13'
 GROUP BY p.p_container
 ORDER BY qty DESC, p.p_container
 LIMIT 5;
```

## 문제 e6

> 고객 7번의 최근 주문 20건을 고객 이름과 함께 보여 주세요.

```{.sql file="examples/lab/before/e6.sql"}
-- e6 고치기 전 — 고객 7번의 최근 주문 20건과 고객 이름
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_name
  FROM customer c
  JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_custkey = 7
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
```

## 할 수 있다

- [ ] 패턴 둘이 겹쳐 결과까지 틀리는 쿼리를 풀 수 있다.
- [ ] 고칠 필요가 없는 쿼리를 계획과 숫자로 판단하고, 그대로 둘 수 있다.
- [ ] 3부의 규칙(인덱스 열을 가공하지 않기)을 지켜도 빨라지지 않는 경우를 설명할 수 있다.

## 풀이 {.answers}

### 풀이 e1 — 패턴 둘이 겹쳐 결과가 틀림 (3-02 + 3-04)

```text
문제 e1 — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 0행 · 237.95 ms · 읽은 행 750000
  답안    : 1행 · 0.16 ms · 읽은 행 1
```

느린 것은 예상대로인데, **0행**입니다. 3-02 아침의 쿼리(`o_orderno = 123456`)는 느려도 주문을 찾았어요. 무엇이 다를까요?

| 식 | 결과 |
| --- | --- |
| `IFNULL(123456, 'x')` | `'123456'`(글자) |
| `IFNULL(123456, 'x') = '0000123456'` | 0(거짓) |
| `123456 = '0000123456'` | 1(참) |

`IFNULL(123456, o_orderno)`의 두 값은 숫자와 글자입니다. MySQL은 `IFNULL`의 결과를 둘 다 담을 수 있는 **글자**로 정해요. 그래서 비교는 글자 `'123456'`과 글자 `'0000123456'`의 비교가 되고, 앞의 0 때문에 같지 않습니다. 숫자로 비교할 때는 같던 값이 글자로 비교되며 달라진 거예요. 3-04의 `IFNULL`과 3-02의 타입 문제가 겹쳐서 생긴 일입니다.

```{.sql file="examples/lab/answers/e1.sql"}
-- e1 답안 — 들어온 칸만 넣고(3-04), 값은 열의 모양대로(3-02)
SELECT o_orderkey, o_orderno, o_custkey, o_orderdate
  FROM orders
 WHERE o_orderno = '0000123456';
```

### 풀이 e2 — 고칠 필요 없음

```text
문제 e2 — 결과: 같음 (행 순서까지)
  내 쿼리 : 10행 · 0.23 ms · 읽은 행 10
  답안    : 10행 · 0.23 ms · 읽은 행 10
```

`idx_orders_cust_date`(고객, 주문일)로 고객 17081 자리에 가서, 주문일 늦은 쪽부터 거꾸로 10건만 읽습니다. 10행을 보여 주려고 10행을 읽었으니 더 줄일 데가 없어요. 5-02와 같은 "최근 20건"인데 이 쿼리가 빠른 것은, 조건(고객)과 정렬(주문일)이 **한 인덱스에 차례로** 들어 있기 때문입니다.

### 풀이 e3 — 결과부터 (4-01), 고친 뒤가 더 느림

```text
문제 e3 — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 0행 · 191.51 ms · 읽은 행 75000
  답안    : 5행 · 267.99 ms · 읽은 행 860146
```

1998년 주문에도 비회원 주문이 있으니 `NOT IN`은 0행입니다. 다섯 업종 모두 사라졌어요.

```{.sql file="examples/lab/answers/e3.sql"}
-- e3 답안 — 없음은 NOT EXISTS로 (4-01)
SELECT c.c_mktsegment, COUNT(*) AS customers_n
  FROM customer c
 WHERE NOT EXISTS (SELECT 1 FROM orders o
                    WHERE o.o_custkey = c.c_custkey
                      AND o.o_orderdate >= '1998-01-01')
 GROUP BY c.c_mktsegment
 ORDER BY c.c_mktsegment;
```

| c_mktsegment | customers_n |
| --- | ---: |
| AUTOMOBILE | 7936 |
| BUILDING | 7862 |
| FURNITURE | 8052 |
| HOUSEHOLD | 8085 |
| MACHINERY | 7924 |

답안이 흔한 쿼리보다 느립니다(다시 재니 188.14 ms와 266.87 ms). 계획을 보면 MySQL은 `NOT EXISTS`를 "1998년에 주문한 고객 목록"을 먼저 만들어 두고(`MATERIALIZED`) 고객마다 목록에 없는지 보는 방식으로 돌렸는데, 그 목록을 만들 때 주문 테이블 전체를 읽었어요(`type: ALL`). 그래도 고칠 것은 이쪽입니다. 흔한 쿼리는 빠르게 틀린 답을 냈으니까요.

### 풀이 e4 — 규칙대로 고쳐도 같음

```text
문제 e4 — 결과: 같음 (행 순서까지)
  내 쿼리 : 42913행 · 175.88 ms · 읽은 행 727828
  답안    : 42913행 · 184.89 ms · 읽은 행 727828
```

(다시 재니 176.76 ms와 185.45 ms였습니다.)

`YEAR(o_orderdate)`는 3-01에서 본 인덱스 열 가공입니다. 그런데 범위로 고쳐도 시간과 읽은 행이 같아요.

| | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| 고치기 전 | range | idx_orders_cust_date | 371551 | Using where; Using index |
| 고친 후 | range | idx_orders_cust_date | 371551 | Using where; Using index |

두 쿼리 모두 **주문일 인덱스를 쓰지 않습니다.** `o_custkey IS NOT NULL`과 `GROUP BY o_custkey`에 맞는 `idx_orders_cust_date`(고객, 주문일)를 골라, 비회원이 아닌 주문 727,828항목을 고객 순으로 다 훑으며 주문일을 걸러요. 필요한 열이 모두 그 인덱스에 있어서(`Using index`) 테이블 본체에는 가지 않습니다. 주문일 조건은 어차피 인덱스로 좁히지 않으니, 함수가 있든 없든 같아요.

그래도 답안은 범위로 둡니다. 나중에 조건이나 인덱스가 바뀌면 그때 차이가 날 수 있으니까요. 다만 "규칙을 어겼으니 느릴 것"이라고 짐작하지 말고, 이렇게 재서 확인합니다.

### 풀이 e5 — 문자셋 (3-02 오후)

```text
문제 e5 — 결과: 같음 (행 순서까지)
  내 쿼리 : 5행 · 228.79 ms · 읽은 행 120005
  답안    : 5행 · 23.73 ms · 읽은 행 6343
```

묶고 정렬하는 부분이 더해졌을 뿐, 3-02 오후와 같은 계획입니다(재고 6만 행을 다 읽고 부품을 찾아감). 경고 1739가 단서예요.

```{.sql file="examples/lab/answers/e5.sql"}
-- e5 답안 — 문자셋 변환을 part 쪽 값에 겁니다 (3-02)
SELECT p.p_container, COUNT(*) AS parts_n, SUM(s.ls_qty) AS qty
  FROM part p
  JOIN legacy_stock s ON s.ls_p_code = CONVERT(p.p_code USING utf8mb3)
 WHERE p.p_brand = 'Brand#13'
 GROUP BY p.p_container
 ORDER BY qty DESC, p.p_container
 LIMIT 5;
```

| p_container | parts_n | qty |
| --- | ---: | ---: |
| MED CAN | 69 | 5826 |
| JUMBO CAN | 76 | 5754 |
| MED BAG | 67 | 5340 |
| WRAP CASE | 66 | 5025 |
| JUMBO CASE | 68 | 5022 |

### 풀이 e6 — 고칠 필요 없음, 5-02와 다른 점

```text
문제 e6 — 결과: 같음 (행 순서까지)
  내 쿼리 : 19행 · 0.32 ms · 읽은 행 19
  답안    : 19행 · 0.33 ms · 읽은 행 19
```

| table | type | key | ref | rows | Extra |
| --- | --- | --- | --- | ---: | --- |
| c | const | PRIMARY | const | 1 | NULL |
| o | ref | idx_orders_cust_date | const | 19 | Backward index scan |

5-02의 "고객 한 명" 쿼리는 MySQL에 맡겨도 34 ms였는데, 이 쿼리는 0.33 ms입니다. 다른 것은 조건이에요. 5-02는 고객 **이름**(`c_name`)으로 찾아 고객 테이블을 다 읽어야 했고, 이 문제는 고객 **번호**로 찾습니다. `c.c_custkey = 7`이고 `o.o_custkey = c.c_custkey`이니, MySQL은 `o.o_custkey = 7`도 참이라는 것을 알아요. 그래서 고객은 기본 키로 한 행(`const`), 주문은 `idx_orders_cust_date`로 고객 7번 자리에서 거꾸로 19건을 읽습니다. `ref` 칸이 둘 다 `const`인 것이 그 표시예요.

이 책의 마지막 문제가 "고칠 필요 없음"인 것은 일부러입니다. 느린 쿼리를 고치는 일만큼, 빠른 쿼리를 그대로 두는 판단도 숫자로 합니다.
