# 3-04 비어 있는 칸은 빼고 검색해 주세요

## 요구

> 주문 검색 화면에는 고객 번호 · 주문 상태 · 시작일 칸이 있습니다. 칸을 비우면 그 조건은 빼고 찾아 주세요. 최근 주문부터 50건만 보여 줍니다.

이번에 들어온 값은 고객 번호 17081, 상태는 비움, 시작일 1996-01-01입니다.

쓸 수 있는 것: `orders(o_custkey, o_orderdate)`에 `idx_orders_cust_date`, `orders.o_orderdate`에 `idx_orders_date`, `orders(o_orderstatus, o_orderdate)`에 `idx_orders_status_date`가 있습니다.

## 1. 먼저 써 보기

`work/my05.sql`에 씁니다. 칸이 비었는지에 따라 쿼리가 달라질 수 있다는 점을 생각하면서요.

## 2. 흔한 쿼리 {.newpage}

쿼리를 하나만 두고 싶을 때 많이 쓰는 모양입니다. 화면이 넘긴 값이 비어 있으면(`NULL`) `IFNULL`이 열 자신을 돌려주니, "열 = 열"이 되어 조건이 없는 것처럼 보여요. `IFNULL`은 1-02 6절에서 봤습니다.

```{.sql file="examples/lab/before/05.sql"}
-- 05 고치기 전 — 검색 화면: 고객 번호 17081, 상태는 비움, 1996년부터, 최근 50건
SELECT o_orderkey, o_orderno, o_orderstatus, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey     = IFNULL(17081, o_custkey)
   AND o_orderstatus = IFNULL(NULL,  o_orderstatus)
   AND o_orderdate  >= '1996-01-01'
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 50;
```

## 3. 예측

::: predict
1. `IFNULL(17081, o_custkey)`는 늘 17081입니다. MySQL은 `idx_orders_cust_date`를 쓸까요? ______
2. 고객 17081의 1996년 이후 주문은 6건입니다. 읽은 행은 몇 개쯤일까요? ______
:::

## 4. 돌려 보고 문제 찾기

```console
docker compose exec mysql bash lab.sh check 05 before/05.sql
docker compose exec mysql bash lab.sh explain before/05.sql
```

결과와 계획은 **풀이 1**에 있습니다. 막히면 **풀이 2**, **풀이 3**을 봅니다.

## 5. 고쳐 보기

```console
docker compose exec mysql bash lab.sh check 05 work/my05.sql
```

답안은 **풀이 4**에 있습니다.

## 덧붙인 문제: 칸을 다 비우면

상담원이 칸을 모두 비우고 검색했습니다. 시작일도 비었어요. 흔한 쿼리는 이렇게 됩니다(건수만 셉니다).

```{.sql file="examples/lab/ch/3-04/01-all-blank-ifnull.sql"}
-- 3-04 칸을 다 비운 경우: IFNULL로 쓴 쿼리
SELECT COUNT(*)
  FROM orders
 WHERE o_custkey     = IFNULL(NULL, o_custkey)
   AND o_orderstatus = IFNULL(NULL, o_orderstatus);
```

::: predict
조건이 모두 빠졌으니 주문 전체 750,000건이 나와야 합니다. 이 쿼리의 결과는 몇 건일까요? ______
:::

```console
docker compose exec mysql bash lab.sh file ch/3-04/01-all-blank-ifnull.sql
```

답은 **풀이 5**에 있습니다.

## 더 해 보기

애플리케이션에서는 값을 쿼리 문자열에 직접 넣지 않고 `?` 자리에 넘기는 일이 많습니다. MySQL에서 `PREPARE`로 같은 일을 해 볼 수 있어요. 아래 두 파일은 값을 `?`로 넘긴 뒤, 방금 실행이 읽은 행을 `performance_schema`에서 꺼내 보여 줍니다.

```{.sql file="examples/lab/ch/3-04/04-prepare-or.sql"}
-- 3-04 값을 ?로 넘기는 경우: "값이 없으면 조건 무시"를 OR로 쓴 모양
SET @q = CONCAT(
  'SELECT o_orderkey FROM orders',
  ' WHERE (? IS NULL OR o_custkey = ?)',
  '   AND (? IS NULL OR o_orderstatus = ?)',
  '   AND o_orderdate >= ''1996-01-01''',
  ' ORDER BY o_orderdate DESC, o_orderkey DESC LIMIT 50');
PREPARE s FROM @q;
SET @c = 17081, @s = NULL;
EXECUTE s USING @c, @c, @s, @s;
-- 방금 EXECUTE가 읽은 행
SELECT ROWS_EXAMINED, ROWS_SENT
  FROM performance_schema.events_statements_history
 WHERE THREAD_ID = PS_CURRENT_THREAD_ID()
   AND SQL_TEXT LIKE 'EXECUTE%';
```

```console
docker compose exec mysql bash lab.sh file ch/3-04/04-prepare-or.sql
docker compose exec mysql bash lab.sh file ch/3-04/05-prepare-ifnull.sql
```

`05-prepare-ifnull.sql`은 같은 일을 `IFNULL(?, 열)`로 쓴 것입니다. 두 파일의 `ROWS_EXAMINED`를 비교해 보세요. 답은 **풀이 6**에 있습니다.

## 할 수 있다

- [ ] `열 = IFNULL(값, 열)`이 인덱스 열을 함수에 넣은 조건이라는 것을 알아볼 수 있다.
- [ ] 값이 들어온 칸의 조건만 넣는 쿼리(동적 SQL)로 바꿀 수 있다.
- [ ] 칸을 다 비우면 `IFNULL` 모양이 `NULL`인 행을 빼먹는다는 것을 설명할 수 있다.

## 풀이 {.answers}

### 풀이 1 — 돌려 본 결과와 계획

```text
문제 05 — 결과: 같음 (행 순서까지)
  내 쿼리 : 6행 · 575.13 ms · 읽은 행 295092
  답안    : 6행 · 0.26 ms · 읽은 행 6
```

| table | type | possible_keys | key | rows | filtered |
| --- | --- | --- | --- | ---: | ---: |
| orders | range | idx_orders_date | idx_orders_date | 371551 | 1.00 |

(`Extra`는 `Using index condition; Using where; Backward index scan`)

이번에는 인덱스를 씁니다. 그런데 `idx_orders_date`, 곧 시작일 조건의 인덱스예요. `possible_keys`에 `idx_orders_cust_date`가 없습니다. MySQL은 1996년 이후 주문을 최근부터 거꾸로 읽어 가며(`Backward index scan`) 고객 번호를 맞춰 봤어요. 고객 17081의 주문은 6건뿐이라 50건을 채우지 못하고, 1996년 이후 주문 **295,092건을 다** 읽었습니다.

### 풀이 2 — 힌트 1

`WHERE o_custkey = IFNULL(17081, o_custkey)`에서 `o_custkey`가 어디에 있는지 보세요. `=`의 오른쪽, 함수 **안**에도 있습니다. 3-01에서 인덱스 열을 함수에 넣으면 어떻게 됐나요? 사람 눈에는 늘 17081이지만, MySQL은 이 식을 "열의 값에 따라 달라지는 값"으로 봅니다.

### 풀이 3 — 힌트 2

어느 칸이 비었는지는 쿼리를 보내기 **전에** 애플리케이션이 압니다. 비어 있는 칸의 조건을 쿼리에 아예 넣지 않으면 어떨까요?

### 풀이 4 — 답안

```{.sql file="examples/lab/answers/05.sql"}
-- 05 답안 — 값이 들어온 조건만 SQL에 넣습니다(동적 SQL)
SELECT o_orderkey, o_orderno, o_orderstatus, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey    = 17081
   AND o_orderdate >= '1996-01-01'
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 50;
```

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| orders | range | idx_orders_cust_date | 6 | Using index condition; Backward index scan |

| | 시간 | 읽은 행 |
| --- | ---: | ---: |
| 고치기 전 | 575.13 ms | 295,092 |
| 고친 후 | 0.26 ms | 6 |

**이 패턴의 이름: 빈 칸은 조건에서 빼기(동적 SQL).** 쿼리 하나로 모든 경우를 받으려 하지 말고, 들어온 값에 맞는 쿼리를 만듭니다.

**왜 바뀌나.** 상태 칸이 비었으니 상태 조건이 빠지고, 고객 번호는 열 그대로 비교합니다. 이제 `idx_orders_cust_date`(고객 번호, 주문일)로 고객 17081의 1996년 이후 주문을 바로 찾아, 최근부터 거꾸로 6건을 읽어요. 1-06 6절의 "열 두 개로 만든 인덱스"가 그대로 쓰였습니다.

실제 애플리케이션에서는 대개 SQL을 만드는 도구가 이 일을 합니다. 예를 들어 MyBatis의 `<if>`는 값이 있을 때만 조건 줄을 붙여요. 이 책은 그런 도구까지 돌려 보지는 않았고, 도구가 만들어 낸 SQL이 답안의 모양이면 됩니다.

**주의할 것.** 값이 들어오는 경우의 수만큼 쿼리 모양이 생깁니다. 칸이 세 개면 모양이 여덟 가지예요. 자주 쓰는 모양마다 `explain`을 한 번씩 보는 게 좋습니다. 상태만 넣은 검색이라면 `idx_orders_status_date`가 쓰이는지 보는 식으로요.

### 풀이 5 — 덧붙인 문제의 답

| COUNT(*) |
| ---: |
| 727828 |

750,000건이 아니라 **727,828건**입니다. 22,172건이 빠졌어요. 1-02에서 센 비회원 주문, 곧 `o_custkey`가 `NULL`인 주문의 수입니다.

칸이 비면 조건은 `o_custkey = o_custkey`가 됩니다. 비회원 주문에서는 `NULL = NULL`이고, 1-02에서 본 대로 그 결과는 참이 아니라 **모름**이에요. `WHERE`는 참인 행만 남기니 비회원 주문이 빠집니다. 빠르기만 문제가 아니라 결과도 틀리는 모양이에요.

동적 SQL은 칸이 다 비면 `WHERE` 없이 `SELECT COUNT(*) FROM orders`가 되어 750,000건을 셉니다(`ch/3-04/02-all-blank-dynamic.sql`).

### 풀이 6 — 더 해 보기의 답

| 파일 | `ROWS_EXAMINED` | `ROWS_SENT` |
| --- | ---: | ---: |
| `04-prepare-or.sql` (`? IS NULL OR 열 = ?`) | 6 | 6 |
| `05-prepare-ifnull.sql` (`열 = IFNULL(?, 열)`) | 295092 | 6 |

(두 파일을 번갈아 두 번씩 돌려 같은 값이 나왔습니다.)

`IFNULL` 모양은 `?`로 넘겨도 똑같이 295,092행을 읽습니다. 값이 어떻게 오든 열은 함수 안에 있으니까요.

`? IS NULL OR 열 = ?` 모양은 검증 환경(MySQL 8.0.46)에서 6행만 읽었습니다. MySQL이 `EXECUTE` 때 넘어온 값을 보고, `17081 IS NULL`은 거짓이고 `NULL IS NULL`은 참이라는 것을 계산해 조건을 줄인 것으로 보여요. 칸을 다 비워도 `NULL IS NULL`이 참이라 비회원 주문을 빼먹지 않습니다.

그래도 이 책의 답안은 동적 SQL입니다. `OR` 모양이 잘 풀리는지는 MySQL 버전과 애플리케이션이 값을 넘기는 방식에 달려 있고, 이 책은 MySQL 8.0.46의 `PREPARE`에서만 재 봤기 때문이에요. 이 모양을 쓰고 있다면 내 환경에서 실제로 읽은 행을 재 봅니다.
