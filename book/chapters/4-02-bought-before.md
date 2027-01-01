# 4-02 그 부품을 산 적 있는 고객

## 요구

> 1998년 7월 이후 `Brand#13` 부품을 산 적이 있는 고객의 번호와 이름을 주세요. 고객 번호 순으로요.

쓸 수 있는 것: `orders.o_orderdate`에 `idx_orders_date`, `lineitem`의 기본 키 `(l_orderkey, l_linenumber)`, `part.p_brand`에 `idx_part_brand`가 있습니다.

## 1. 먼저 써 보기

`work/my07.sql`에 씁니다.

## 2. 흔한 쿼리 {.newpage}

고객 → 주문 → 주문 줄 → 부품으로 네 테이블을 잇고, 같은 고객이 여러 번 나오지 않게 `DISTINCT`를 붙입니다.

```{.sql file="examples/lab/before/07.sql"}
-- 07 고치기 전 — 1998년 7월 이후 Brand#13 부품을 산 적이 있는 고객
SELECT DISTINCT c.c_custkey, c.c_name
  FROM customer c
  JOIN orders   o ON o.o_custkey  = c.c_custkey
  JOIN lineitem l ON l.l_orderkey = o.o_orderkey
  JOIN part     p ON p.p_partkey  = l.l_partkey
 WHERE p.p_brand = 'Brand#13'
   AND o.o_orderdate >= '1998-07-01'
 ORDER BY c.c_custkey;
```

## 3. 예측

1998년 7월 이후 주문은 10,315건, `Brand#13` 부품은 3,976개입니다.

::: predict
1. `DISTINCT`를 빼면 결과는 몇 행일까요? 붙이면요? 두 숫자 중 어느 쪽이 클까요? ______
2. 결과는 맞을까요? ______
:::

## 4. 돌려 보고 문제 찾기

```console
docker compose exec mysql bash lab.sh check 07 before/07.sql
docker compose exec mysql bash lab.sh file ch/4-02/01-no-distinct.sql
```

두 번째 줄은 `DISTINCT`를 뺐을 때의 행 수를 셉니다. 결과는 **풀이 1**에 있습니다. 막히면 **풀이 2**(힌트)를 봅니다.

## 5. 고쳐 보기

```console
docker compose exec mysql bash lab.sh check 07 work/my07.sql
```

답안은 **풀이 3**에 있습니다.

## 할 수 있다

- [ ] 조인으로 행이 불어난 뒤 `DISTINCT`로 줄이는 쿼리를 알아볼 수 있다.
- [ ] "~한 적이 있는가"를 `EXISTS`로 쓸 수 있다.
- [ ] 계획의 `MATERIALIZED`를 보고 서브쿼리 결과를 먼저 만들어 둔다는 것을 안다.

## 풀이 {.answers}

### 풀이 1 — 돌려 본 결과

```text
문제 07 — 결과: 같음 (행 순서까지)
  내 쿼리 : 1463행 · 248.38 ms · 읽은 행 245309
  답안    : 1463행 · 150.35 ms · 읽은 행 97712
```

| | 행 수 |
| --- | ---: |
| `DISTINCT` 없이 | 1,606 |
| `DISTINCT` 붙여서 | 1,463 |

결과는 맞습니다. 4부에서 결과가 맞는 문제도 있어요. 다만 조인 결과는 1,606행이었고, `DISTINCT`가 그중 143행을 지웠습니다. 한 고객이 `Brand#13` 부품을 두 번 이상 산 경우예요.

### 풀이 2 — 힌트

요구는 "산 **적이 있는가**"입니다. 몇 번 샀는지, 어느 주문이었는지는 묻지 않아요. 고객마다 그런 주문 줄이 한 건이라도 있는지만 물으면 어떻게 쓸 수 있을까요? 4-01의 `NOT EXISTS`에서 `NOT`을 뺀 모양을 떠올려 보세요.

### 풀이 3 — 답안

```{.sql file="examples/lab/answers/07.sql"}
-- 07 답안 — "산 적이 있는가"를 EXISTS 로 씁니다
SELECT c.c_custkey, c.c_name
  FROM customer c
 WHERE EXISTS (SELECT 1
                 FROM orders   o
                 JOIN lineitem l ON l.l_orderkey = o.o_orderkey
                 JOIN part     p ON p.p_partkey  = l.l_partkey
                WHERE o.o_custkey = c.c_custkey
                  AND p.p_brand = 'Brand#13'
                  AND o.o_orderdate >= '1998-07-01')
 ORDER BY c.c_custkey;
```

`EXISTS`는 서브쿼리에 행이 있는지만 보니, 안에서 무엇을 고르든 결과가 같습니다. 그래서 흔히 값 1을 고르는 `SELECT 1`로 씁니다.

| 쿼리 | 시간(세 번 잼) | 읽은 행 |
| --- | ---: | ---: |
| 흔한 쿼리 | 236.56 ~ 248.38 ms | 245,309 |
| 답안 | 120.59 ~ 150.35 ms | 97,712 |

**이 패턴의 이름: 있는지만 물을 때는 조인 + `DISTINCT` 대신 `EXISTS`.**

**계획이 어떻게 바뀌었나.** 고친 쿼리의 계획입니다(칸 일부).

| id | select_type | table | type | key | rows |
| ---: | --- | --- | --- | --- | ---: |
| 1 | SIMPLE | `<subquery2>` | ALL | NULL | NULL |
| 1 | SIMPLE | c | eq_ref | PRIMARY | 1 |
| 2 | MATERIALIZED | o | range | idx_orders_date | 10315 |
| 2 | MATERIALIZED | l | ref | PRIMARY | 4 |
| 2 | MATERIALIZED | p | eq_ref | PRIMARY | 1 |

`MATERIALIZED`는 서브쿼리(`id` 2)의 결과를 임시 테이블로 먼저 만들어 둔다는 뜻입니다. MySQL은 `EXISTS`를 "1998년 7월 이후 `Brand#13`를 산 고객 번호 목록"으로 바꿔, 목록을 한 번 만들고 겹치는 번호를 지운 뒤(`<subquery2>`) 그 번호로 고객을 찾았어요. 상관 서브쿼리처럼 고객마다 서브쿼리를 돌리지 않습니다.

**왜 빨라졌나.** `lab.sh analyze`로 두 쿼리를 보면 주문 10,315건과 주문 줄 4만여 개를 읽는 부분은 같습니다. 다른 곳은 고객을 찾는 횟수예요. 흔한 쿼리는 주문을 읽자마자 고객을 찾아가 **10,025번** 찾았고(부품 브랜드는 그 뒤에 거름), 답안은 목록이 1,463명으로 줄어든 뒤 **1,463번** 찾았습니다. 겹치는 행을 지우는 일도 흔한 쿼리는 (고객 번호, 이름) 행에, 답안은 고객 번호 하나에 했어요.

두 쿼리의 읽은 행 차이(245,309와 97,712)는 임시 테이블을 읽은 행을 어떻게 세느냐에 따라 달라질 수 있는 숫자라, 이 장에서는 시간과 `analyze`를 함께 봤습니다.

**주의할 것.**

- 이 장은 `EXISTS`가 약 1.6 ~ 2배 빨랐습니다. 늘 그렇지는 않아요. MySQL 8.0은 위의 `MATERIALIZED`처럼 `EXISTS`를 조인과 비슷한 계획으로 바꿔 돌리기도 해서, 데이터나 버전에 따라 차이가 줄거나 뒤집힐 수 있습니다. 이 책은 그런 경우까지 재 보지는 않았어요. 그래도 `EXISTS`는 "있는지만 묻는다"는 뜻이 쿼리에 드러나고, `DISTINCT`로 불어난 행을 지우는 일에 기대지 않아요.
- `DISTINCT`가 필요한 쿼리도 있습니다. "고객마다 산 브랜드 목록"처럼 조인한 쪽의 열을 결과에 내야 하면 조인이 맞아요. 이 패턴은 결과에 바깥 테이블(`customer`)의 열만 나올 때 씁니다.
