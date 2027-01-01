# 1-04 두 테이블 잇기

주문 테이블에는 고객 번호(`o_custkey`)만 있고 고객 이름은 없습니다. 이름은 고객 테이블에 있어요. 두 테이블을 이어서 한 결과로 보는 것을 **조인**(join)이라고 합니다. 패턴 15가지 중 절반 넘게 조인이 나와요.

이 장에서 가장 중요한 것은 문법보다 **조인하면 행 수가 어떻게 바뀌는가**입니다. 행이 줄기도 하고, 늘기도 해요.

## 이 장에서 할 것

1. `JOIN`으로 짝이 맞는 행을 잇습니다.
2. `LEFT JOIN`으로 짝이 없는 행도 남깁니다.
3. 하나에 여럿이 붙는 관계에서 행이 불어나는 것을 봅니다.
4. 테이블 세 개를 잇습니다.

## 1. 짝이 맞는 행 잇기 — `JOIN`

```{.sql file="examples/lab/ch/1-04/01-join-first-orders.sql"}
-- 1-04 주문 다섯 건과 그 고객의 이름
SELECT o.o_orderkey, o.o_orderdate, c.c_custkey, c.c_name
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderkey <= 5
 ORDER BY o.o_orderkey;
```

| o_orderkey | o_orderdate | c_custkey | c_name |
| ---: | --- | ---: | --- |
| 1 | 1996-01-02 | 18451 | Customer#000018451 |
| 2 | 1996-12-01 | 39001 | Customer#000039001 |
| 3 | 1993-10-14 | 61657 | Customer#000061657 |
| 4 | 1995-10-11 | 68389 | Customer#000068389 |
| 5 | 1994-07-30 | 22243 | Customer#000022243 |

- `FROM orders o`: `orders`를 짧게 `o`라고 부르겠다는 뜻입니다(**별칭**). 열 앞에 `o.`을 붙여 어느 테이블의 열인지 밝혀요.
- `JOIN customer c ON c.c_custkey = o.o_custkey`: 주문 행마다, 고객 번호가 같은 고객 행을 찾아 옆에 붙입니다. `ON` 뒤가 **짝을 맞추는 조건**이에요.

`o_custkey`처럼 다른 테이블의 기본 키를 가리키는 열을 **외래 키**(foreign key)라고 부릅니다. 이 데이터의 열 이름은 가리키는 테이블의 키와 이름 끝이 같아서(`o_custkey` → `c_custkey`) 어디로 이어지는지 짐작할 수 있어요.

## 2. 짝이 없는 행은 어떻게 되나

주문과 고객을 이으면 몇 행이 될까요?

```{.sql file="examples/lab/ch/1-04/02-join-count.sql"}
-- 1-04 주문과 고객을 이으면 몇 행인가
SELECT COUNT(*)
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey;
```

::: predict
주문은 750,000건이고, 주문 하나에는 고객이 많아야 한 명입니다. 이은 결과는 몇 행일까요? 1-02의 비회원 주문을 떠올려 보세요.

내 예측: ______________
:::

풀이 1에서 봅니다. `JOIN`은 **양쪽 모두 짝이 있는 행만** 남깁니다. 짝이 없는 행은 결과에서 빠져요.

## 3. 짝이 없어도 남기기 — `LEFT JOIN`

"모든 고객과 그 주문"을 보고 싶으면, 주문이 없는 고객도 남겨야 합니다. 그럴 때 `LEFT JOIN`을 씁니다. **왼쪽(`FROM` 쪽) 테이블의 행은 짝이 없어도 모두 남기고**, 짝이 없으면 오른쪽 열을 `NULL`로 채워요.

```{.sql file="examples/lab/ch/1-04/03-left-join-count.sql"}
-- 1-04 고객을 기준으로 주문을 이으면 몇 행인가
SELECT COUNT(*)
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey;
```

| COUNT(*) |
| ---: |
| 752830 |

주문이 있는 고객의 주문 727,828행에, 주문이 없는 고객 25,002명이 한 행씩 더해져 752,830행입니다(727,828 + 25,002).

짝이 없는 행의 오른쪽 열이 `NULL`이라는 성질로 "주문이 없는 고객"을 셀 수 있어요.

```{.sql file="examples/lab/ch/1-04/04-no-orders.sql"}
-- 1-04 주문이 없는 고객은 몇 명인가
SELECT COUNT(*)
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE o.o_orderkey IS NULL;
```

| COUNT(*) |
| ---: |
| 25002 |

앞 장에서 `COUNT(DISTINCT o_custkey)`로 구한 25,002명과 같습니다. 다른 방법으로 세어 같은 숫자가 나오면 둘 다 믿을 수 있어요. 튜닝으로 쿼리를 고친 뒤에도 이렇게 **결과가 같은지부터** 확인합니다.

`o.o_orderkey`를 고른 이유는, 주문의 기본 키라서 짝이 있으면 절대 비어 있지 않기 때문이에요. 그러니 이 열이 `NULL`이면 짝이 없다는 뜻입니다.

## 4. 고객마다 주문 수 — `COUNT(*)`와 `COUNT(열)`

`LEFT JOIN`과 `GROUP BY`를 함께 쓰면 "고객마다 주문이 몇 건인가"를 주문 없는 고객까지 셀 수 있습니다.

```{.sql file="examples/lab/ch/1-04/05-orders-per-customer.sql"}
-- 1-04 고객 1 ~ 6번의 주문 수 (주문이 없는 고객도)
SELECT c.c_custkey, COUNT(*), COUNT(o.o_orderkey)
  FROM customer c
  LEFT JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_custkey <= 6
 GROUP BY c.c_custkey
 ORDER BY c.c_custkey;
```

::: predict
고객 3번과 6번은 주문이 없습니다. 두 고객의 `COUNT(*)`와 `COUNT(o.o_orderkey)`는 각각 얼마일까요?

3번: `COUNT(*)` ____ `COUNT(o.o_orderkey)` ____

6번: `COUNT(*)` ____ `COUNT(o.o_orderkey)` ____
:::

풀이 2에서 맞춰 봅니다.

## 5. 하나에 여럿이 붙으면 행이 불어난다

주문 하나에는 주문 줄이 여러 개 붙습니다. 이런 관계를 **1:N**(일 대 다)이라고 해요. 고객 하나에 주문 여럿, 주문 하나에 줄 여럿이 모두 1:N입니다.

1:N 관계에서 "1" 쪽을 "N" 쪽과 이으면, 1 쪽의 행이 N번 반복됩니다.

```{.sql file="examples/lab/ch/1-04/06-order1-lines.sql"}
-- 1-04 주문 1번을 주문 줄과 이으면
SELECT o.o_orderkey, o.o_totalprice, l.l_linenumber, l.l_quantity
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
 WHERE o.o_orderkey = 1
 ORDER BY l.l_linenumber;
```

| o_orderkey | o_totalprice | l_linenumber | l_quantity |
| ---: | ---: | ---: | ---: |
| 1 | 193738.97 | 1 | 17.00 |
| 1 | 193738.97 | 2 | 36.00 |
| 1 | 193738.97 | 3 | 8.00 |
| 1 | 193738.97 | 4 | 28.00 |
| 1 | 193738.97 | 5 | 24.00 |
| 1 | 193738.97 | 6 | 32.00 |

주문 1번의 금액 193,738.97이 여섯 번 나옵니다. 이 상태에서 금액을 더하면 어떻게 될까요?

```{.sql file="examples/lab/ch/1-04/07-sum-before-join.sql"}
-- 1-04 1996년 3월 주문 금액 합계: 주문만으로
SELECT COUNT(*), SUM(o.o_totalprice)
  FROM orders o
 WHERE o.o_orderdate >= '1996-03-01' AND o.o_orderdate < '1996-04-01';
```

| COUNT(*) | SUM(o.o_totalprice) |
| ---: | ---: |
| 9510 | 1380049273.93 |

```{.sql file="examples/lab/ch/1-04/08-sum-after-join.sql"}
-- 1-04 1996년 3월 주문 금액 합계: 주문 줄과 이은 뒤
SELECT COUNT(*), SUM(o.o_totalprice)
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
 WHERE o.o_orderdate >= '1996-03-01' AND o.o_orderdate < '1996-04-01';
```

::: predict
두 번째 쿼리의 `COUNT(*)`와 `SUM`은 첫 번째와 비교해 어떻게 될까요? 같을까요, 클까요, 작을까요? 몇 배쯤일까요?

`COUNT(*)` ______________ `SUM` ______________
:::

풀이 3에서 봅니다. 오류 없이 틀린 숫자가 나오는 흔한 모양이에요. 5부의 집계 장에서 이 문제를 속도와 함께 다시 만납니다.

## 6. 테이블 세 개 잇기

`JOIN`은 이어서 여러 번 쓸 수 있습니다. 고객 → 주문 → 주문 줄 → 부품으로 갑니다.

```{.sql file="examples/lab/ch/1-04/09-three-tables.sql"}
-- 1-04 고객 7번의 1998년 주문에 든 부품
SELECT o.o_orderkey, l.l_linenumber, p.p_name, p.p_brand
  FROM orders o
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
  JOIN part p ON p.p_partkey = l.l_partkey
 WHERE o.o_custkey = 7
   AND o.o_orderdate >= '1998-01-01'
 ORDER BY o.o_orderkey, l.l_linenumber;
```

| o_orderkey | l_linenumber | p_name | p_brand |
| ---: | ---: | --- | --- |
| 491620 | 1 | peru coral grey white gainsboro | Brand#21 |
| 491620 | 2 | wheat lavender blanched cornsilk blush | Brand#23 |
| 491620 | 3 | firebrick thistle sandy drab papaya | Brand#44 |
| 491620 | 4 | cornflower deep dim wheat metallic | Brand#52 |
| 869574 | 1 | smoke burnished green maroon peach | Brand#23 |
| 869574 | 2 | gainsboro bisque wheat honeydew tan | Brand#41 |
| 869574 | 3 | moccasin white tomato thistle red | Brand#13 |
| 869574 | 4 | hot navajo midnight blush steel | Brand#31 |
| 869574 | 5 | orchid sandy light puff midnight | Brand#54 |

부품 이름은 생성기가 색 이름을 섞어 만든 것이라 뜻은 없어요.

이 책에서 쓰는 테이블 사이의 길은 이렇습니다. 왼쪽이 "1", 오른쪽이 "N"이에요.

| 1 쪽 | N 쪽 | 잇는 조건 |
| --- | --- | --- |
| `customer` | `orders` | `c_custkey = o_custkey` |
| `orders` | `lineitem` | `o_orderkey = l_orderkey` |
| `part` | `lineitem` | `p_partkey = l_partkey` |
| `nation` | `customer` | `n_nationkey = c_nationkey` |
| `part` | `legacy_stock` | `p_code = ls_p_code` |

마지막 줄의 `p_code`(`P0000001` 모양의 부품 코드 열)와 `legacy_stock`(예전 시스템의 재고 테이블, `ls_p_code`가 부품 코드)은 연습용으로 더한 것이에요(2-02). 3부에서 이 길로 잇는 쿼리가 느린 이유를 찾습니다.

## 할 수 있다

- [ ] 별칭을 붙여 `JOIN ... ON`으로 두 테이블을 이을 수 있다.
- [ ] `JOIN`은 짝이 없는 행을 버리고, `LEFT JOIN`은 왼쪽 행을 모두 남긴다는 것을 안다.
- [ ] `LEFT JOIN ... WHERE 오른쪽 기본 키 IS NULL`로 짝이 없는 행을 찾을 수 있다.
- [ ] 1:N을 이으면 1 쪽의 행이 반복되고, 그 상태로 1 쪽 값을 더하면 합계가 부풀려진다는 것을 안다.
- [ ] 결과를 다른 방법으로 다시 세어 맞춰 볼 수 있다.

## 풀이 {.answers}

### 풀이 1 — 주문과 고객을 이은 행 수

| COUNT(*) |
| ---: |
| 727828 |

750,000이 아니라 727,828입니다. 비회원 주문 22,172건은 `o_custkey`가 `NULL`이라 짝이 되는 고객이 없어요(`NULL = c_custkey`는 "모름"). 그래서 `JOIN`의 결과에서 빠졌습니다.

1-02에서 `COUNT(o_custkey)`로 센 727,828과 같아요. 주문에 고객을 붙여 보여 줄 때 비회원 주문까지 보여 주려면 `orders LEFT JOIN customer`로 씁니다.

### 풀이 2 — 주문 없는 고객의 `COUNT(*)`

| c_custkey | COUNT(*) | COUNT(o.o_orderkey) |
| ---: | ---: | ---: |
| 1 | 8 | 8 |
| 2 | 12 | 12 |
| 3 | 1 | 0 |
| 4 | 16 | 16 |
| 5 | 10 | 10 |
| 6 | 1 | 0 |

주문이 없는 3번과 6번은 `COUNT(*)`가 **1**, `COUNT(o.o_orderkey)`가 **0**입니다.

`LEFT JOIN`은 짝이 없는 고객도 한 행으로 남기고 주문 열을 `NULL`로 채웁니다. `COUNT(*)`는 행을 세니 그 한 행을 세어 1이 되고, `COUNT(o.o_orderkey)`는 비어 있는 값을 빼고 세니 0이 돼요. "주문 수"를 원하면 `COUNT(o.o_orderkey)`가 맞습니다. 4부에 이 둘을 헷갈리면 틀리는 요구가 나와요.

### 풀이 3 — 이은 뒤의 합계

| | COUNT(*) | SUM(o.o_totalprice) |
| --- | ---: | ---: |
| 주문만 | 9,510 | 1,380,049,273.93 |
| 주문 줄과 이은 뒤 | 37,811 | 6,889,298,084.80 |

행은 약 4배, 합계는 약 5배로 불었습니다. 주문마다 줄 수만큼 금액이 반복해서 더해졌기 때문이에요. 줄이 많은 주문일수록 더 많이 반복되니, 합계는 행 수와 같은 비율로 불지도 않습니다. **조인한 뒤에 1 쪽의 값을 더하면 틀립니다.** 고치는 방법(먼저 집계하고 잇기)은 5부에서 다룹니다.
