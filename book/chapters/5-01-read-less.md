# 5-01 있는지만 알면 될 때, 세 열만 필요할 때

이 장의 두 문제는 담당자 화면 하나에 붙은 두 기능입니다. 담당자 이름 옆에 "최근 주문 있음" 표시를 붙이는 기능과, 고객별 주문 목록을 파일로 내려받는 기능이에요.

## 첫 기능: "최근 주문 있음" 표시

### 요구

> 담당자 `Clerk#000000123`이 1997년 이후 맡은 주문이 있으면 이름 옆에 표시를 붙여 주세요. 몇 건인지는 필요 없습니다.

쓸 수 있는 것: `orders.o_orderdate`에 `idx_orders_date`가 있습니다. `o_clerk`에는 인덱스가 없어요.

### 1. 먼저 써 보기

`work/my11.sql`에 씁니다. 결과는 참(1)이나 거짓(0) 한 값입니다.

### 2. 흔한 쿼리 {.newpage}

애플리케이션은 개수가 0보다 큰지만 봅니다.

```{.sql file="examples/lab/before/11.sql"}
-- 11 고치기 전 — Clerk#000000123 의 1997년 이후 주문이 있는가
-- (앱은 count > 0 만 봄)
SELECT COUNT(*) > 0 AS has_row
  FROM orders
 WHERE o_clerk = 'Clerk#000000123'
   AND o_orderdate >= '1997-01-01';
```

### 3. 예측

이 담당자의 1997년 이후 주문은 187건입니다.

::: predict
"있다"를 알려면 몇 건을 찾으면 될까요? 흔한 쿼리는 몇 행을 읽을까요? ______
:::

### 4. 돌려 보고 고치기

```console
docker compose exec mysql bash lab.sh check 11 before/11.sql
docker compose exec mysql bash lab.sh check 11 work/my11.sql
```

결과와 답안은 **풀이 1**에 있습니다. 답안을 본 뒤에는 **맞는 행이 없는 담당자**로도 재 보세요. `Clerk#000009999`는 없는 담당자입니다.

```console
docker compose exec mysql bash lab.sh measure ch/5-01/01-count-none.sql
docker compose exec mysql bash lab.sh measure ch/5-01/02-exists-none.sql
```

결과는 **풀이 2**에 있습니다.

## 사이: 행에서 멈췄다면, 열에서는

첫 기능은 "필요한 만큼 읽고 멈추기"를 **행**에서 했습니다. 하나 찾으면 더 읽지 않았어요. 두 번째 기능은 같은 생각을 **열**에서 합니다. 필요한 열이 인덱스 안에 다 있으면, 테이블 본체에 다녀오지 않아도 됩니다(1-06 5절).

## 둘째 기능: 주문 목록 내려받기

### 요구

> 고객 1 ~ 15000번의 1997년 이후 주문 목록을 파일로 내려받습니다. 파일에는 주문 키 · 고객 번호 · 주문일 세 열만 씁니다. 고객 번호, 주문일, 주문 키 순으로요.

쓸 수 있는 것: `orders(o_custkey, o_orderdate)`에 `idx_orders_cust_date`. 보조 인덱스에는 기본 키 `o_orderkey`가 함께 들어 있습니다.

### 1. 먼저 써 보기

`work/my15.sql`에 씁니다.

### 2. 흔한 쿼리 {.newpage}

내려받기 코드는 행을 통째로 받고, 그중 세 열만 파일에 씁니다.

```{.sql file="examples/lab/before/15.sql"}
-- 15 고치기 전 — 고객 1 ~ 15000번의 1997년 이후 주문 목록
-- (파일은 주문 키 · 고객 · 날짜만 씀)
SELECT *
  FROM orders
 WHERE o_custkey BETWEEN 1 AND 15000
   AND o_orderdate >= '1997-01-01'
 ORDER BY o_custkey, o_orderdate, o_orderkey;
```

### 3. 예측

::: predict
1. 채점기는 이 쿼리의 결과를 "같음"이라고 할까요? 답안은 세 열만 냅니다. ______
2. 고른 열을 바꾸면 계획이 바뀔까요? ______
:::

### 4. 돌려 보고 고치기

```console
docker compose exec mysql bash lab.sh check 15 before/15.sql
docker compose exec mysql bash lab.sh check 15 work/my15.sql
```

다 고쳤으면 `o_totalprice`를 한 열 더 고른 `ch/5-01/03-four-cols.sql`도 재 보세요. 결과와 답안은 **풀이 3**에 있습니다.

## 할 수 있다

- [ ] "있는가"만 물을 때 `COUNT(*)` 대신 `EXISTS`를 쓸 수 있다.
- [ ] 맞는 행이 없을 때는 `EXISTS`가 빠르지 않을 수 있다는 것을 재서 보일 수 있다.
- [ ] 필요한 열이 인덱스에 다 있으면 계획에 `Using index`가 나온다는 것을 안다.
- [ ] 인덱스에 없는 열을 하나 더 고르면 계획이 어떻게 바뀌는지 재 볼 수 있다.

## 풀이 {.answers}

### 풀이 1 — 첫 기능: 결과와 답안

```text
문제 11 — 결과: 같음 (행 순서까지)
  내 쿼리 : 1행 · 292.10 ms · 읽은 행 750000
  답안    : 1행 · 6.80 ms · 읽은 행 3280
```

```{.sql file="examples/lab/answers/11.sql"}
-- 11 답안 — 하나만 찾으면 멈추는 EXISTS
SELECT EXISTS (SELECT 1 FROM orders
                WHERE o_clerk = 'Clerk#000000123'
                  AND o_orderdate >= '1997-01-01') AS has_row;
```

**이 패턴의 이름: 있는지만 물을 때는 세지 말고 `EXISTS`.**

`COUNT(*)`는 187건을 다 세야 끝나니, `o_clerk`에 인덱스가 없는 이 쿼리는 75만 행을 다 읽었습니다(`type: ALL`). `EXISTS`는 맞는 행을 하나 찾으면 멈춰요. `lab.sh analyze`로 보면 서브쿼리가 날짜 인덱스로 1997년 1월 1일부터 읽다가 3,279번째 항목에서 담당자 123의 주문을 찾고 멈췄습니다(`Limit: 1 row(s)`).

| 쿼리 | `type` / `key` |
| --- | --- |
| 흔한 쿼리 | `ALL` / 없음 |
| 답안의 서브쿼리 | `range` / `idx_orders_date` |

계획도 바뀌었습니다. 흔한 쿼리라면 1997년 이후 주문 18만 행을 인덱스로 읽느니 전체를 읽는 게 낫지만(1-08), 한 행만 찾으면 되는 `EXISTS`에서는 인덱스로 앞에서부터 읽는 쪽을 골랐어요.

### 풀이 2 — 맞는 행이 없을 때

| 쿼리 | 시간(두 번 잼) | 읽은 행 |
| --- | ---: | ---: |
| `COUNT(*) > 0` | 283.76 ~ 284.66 ms | 750,000 |
| `EXISTS` | 330.19 ~ 334.84 ms | 180,686 |

`EXISTS`가 **조금 느렸습니다.** 맞는 행이 없으니 끝까지 찾아야 하고, 같은 계획(날짜 인덱스로 1997년 이후 18만 행)을 끝까지 읽었어요. 인덱스로 18만 행을 읽으면서 행마다 테이블 본체에 다녀오는 일이, 75만 행을 처음부터 읽는 일보다 오래 걸렸습니다. 1-08에서 `FORCE INDEX`로 1997년 이후를 읽었을 때와 같은 이야기예요.

그래도 답안은 `EXISTS`입니다. 표시를 붙이는 화면에서는 대개 "있음"인 담당자가 많고, 그때 차이가 40배를 넘으니까요. 다만 "없음"이 대부분인 화면이라면 재 보고 정합니다. 읽은 행은 줄었는데 시간이 늘 수 있다는 것도 다시 한 번 기억해 두세요.

### 풀이 3 — 둘째 기능: 결과와 답안

```text
문제 15 — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 35082행 · 408.28 ms · 읽은 행 785082
  답안    : 35082행 · 45.50 ms · 읽은 행 146009
```

채점기는 **다름**이라고 합니다. 행 수는 같지만 흔한 쿼리는 열 10개, 답안은 열 3개라서요. 요구가 세 열이니 결과의 모양까지 맞추는 것도 고치는 일에 들어갑니다.

```{.sql file="examples/lab/answers/15.sql"}
-- 15 답안 — idx_orders_cust_date 에 다 들어 있는 열만 읽습니다 (커버링)
SELECT o_orderkey, o_custkey, o_orderdate
  FROM orders
 WHERE o_custkey BETWEEN 1 AND 15000
   AND o_orderdate >= '1997-01-01'
 ORDER BY o_custkey, o_orderdate, o_orderkey;
```

| 고른 열 | 시간(두 번 잼) | 읽은 행 | `type` | `Extra` |
| --- | ---: | ---: | --- | --- |
| `*`(10열) | 408.28 ~ 409.13 ms | 785,082 | `ALL` | Using where; Using filesort |
| 네 열(`o_totalprice` 더함) | 237.72 ~ 247.27 ms | 785,082 | `ALL` | Using where; Using filesort |
| 세 열(답안) | 45.50 ~ 45.80 ms | 146,009 | `range` | Using where; Using index |

**이 패턴의 이름: 필요한 열만 골라 인덱스 안에서 끝내기(커버링 인덱스).**

**왜 바뀌나.** `idx_orders_cust_date`에는 `o_custkey`, `o_orderdate`, 그리고 기본 키 `o_orderkey`가 들어 있습니다. 세 열만 고르면 인덱스만 읽고 끝나요(`Using index`). 인덱스는 이미 (고객, 주문일, 주문 키) 순이라 정렬도 필요 없습니다(`Using filesort`가 없음). 고객 1 ~ 15000번의 인덱스 항목 14만여 개를 읽으면서 날짜를 걸렀어요.

인덱스에 없는 `o_totalprice`를 하나만 더 고르면, 35,082행마다 테이블 본체에 다녀와야 합니다. 그럴 바에는 다 읽고 정렬하겠다고 판단해서 `*`일 때와 같은 계획이 됐어요. 그래도 `*`보다 빠른 것은, 정렬하고 내보내는 행이 가벼워서입니다(`o_comment` 같은 긴 열이 빠짐).

**주의할 것.** 인덱스에 열을 더해 커버링으로 만드는 방법도 있습니다. 하지만 인덱스는 쓰기마다 함께 고쳐야 하는 비용이 있어서 쉽게 늘리지 않아요. 6-01에서 인덱스를 제안하는 법을 다룹니다. 먼저 쿼리에서 고를 수 있는 것은 "정말 필요한 열만 고르기"입니다.
