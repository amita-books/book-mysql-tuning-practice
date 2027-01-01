# 3-02 숫자로 받은 주문번호, 예전 시스템의 재고

이 장에서는 운영 화면 두 개를 연달아 고칩니다. 아침에는 "주문번호로 찾기"가 느리다는 연락이, 오후에는 "예전 시스템 재고 보기"가 느리다는 연락이 옵니다. 두 쿼리는 모양이 전혀 다르지만, 다 풀고 나면 같은 이야기였다는 것을 알게 돼요.

단계는 3-01과 같습니다. 이제 단계마다 상자는 없어요.

## 아침: 주문번호로 찾기

### 요구

> 고객센터 화면에서 주문번호 123456을 넣으면 주문 한 건을 보여 줍니다. 요즘 이 화면이 느려요.

쓸 수 있는 것: `orders.o_orderno`(VARCHAR(12))에 유니크 인덱스 `uk_orders_no`가 있습니다. 주문번호는 앞을 0으로 채운 10자리 글자로 저장되어 있어요(`0000000001`).

### 1. 먼저 써 보기

`work/my02.sql`에 씁니다.

### 2. 흔한 쿼리 {.newpage}

화면이 넘겨 준 주문번호가 숫자였다면, 쿼리에도 숫자가 그대로 들어갑니다.

```{.sql file="examples/lab/before/02.sql"}
-- 02 고치기 전 — 주문번호 123456의 주문 (번호를 숫자로 넘긴 경우)
SELECT o_orderkey, o_orderno, o_custkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderno = 123456;
```

### 3. 예측

::: predict
1. 이 쿼리는 주문을 찾을까요? 저장된 값은 `0000123456`입니다. ______
2. 읽은 행은 1행일까요, 75만 행일까요? ______
:::

### 4. 돌려 보고 문제 찾기

```console
docker compose exec mysql bash lab.sh check 02 before/02.sql
docker compose exec mysql bash lab.sh explain before/02.sql
```

결과와 계획은 **풀이 1**에 있습니다. 이번에는 `explain` 출력 아래에 `경고`가 붙어 나와요. 무엇이라고 하는지 읽어 보세요. 막히면 **풀이 2**, **풀이 3**을 봅니다.

### 5. 고쳐 보기

```console
docker compose exec mysql bash lab.sh check 02 work/my02.sql
```

답안은 **풀이 4**에 있습니다.

## 오후: 예전 시스템의 재고

### 요구

> 브랜드 `Brand#13` 부품의 재고를 부품 코드 순으로 보여 주세요. 재고는 예전 시스템에서 넘어온 `legacy_stock`에 있습니다.

쓸 수 있는 것: `part.p_code`에 유니크 인덱스 `uk_part_code`, `part.p_brand`에 `idx_part_brand`, `legacy_stock.ls_p_code`에 `idx_stock_code`가 있습니다. 2-02에서 본 대로 `legacy_stock`만 문자셋이 `utf8mb3`예요.

### 1. 먼저 써 보기

`work/my03.sql`에 씁니다.

### 2. 흔한 쿼리 {.newpage}

1-04에서 배운 대로 부품 코드로 잇습니다.

```{.sql file="examples/lab/before/03.sql"}
-- 03 고치기 전 — Brand#13 부품의 예전 시스템 재고
SELECT p.p_code, p.p_name, s.ls_warehouse, s.ls_qty
  FROM part p
  JOIN legacy_stock s ON s.ls_p_code = p.p_code
 WHERE p.p_brand = 'Brand#13'
 ORDER BY p.p_code;
```

### 3. 예측

::: predict
1. `Brand#13` 부품은 3,976개입니다. MySQL은 어느 테이블부터 읽을까요? ______
2. 재고 인덱스 `idx_stock_code`는 쓰일까요? ______
:::

### 4. 돌려 보고 문제 찾기

```console
docker compose exec mysql bash lab.sh check 03 before/03.sql
docker compose exec mysql bash lab.sh explain before/03.sql
```

결과와 계획은 **풀이 5**에 있습니다. 아침의 경고와 비교해 보세요. 막히면 **풀이 6**, **풀이 7**을 봅니다.

### 5. 고쳐 보기

```console
docker compose exec mysql bash lab.sh check 03 work/my03.sql
```

답안은 **풀이 8**에 있습니다.

## 저녁: 두 문제를 나란히

두 답안을 다 본 뒤에 읽으세요.

| | 아침(02) | 오후(03) |
| --- | --- | --- |
| 비교한 두 값 | 글자 열 ↔ 숫자 | `utf8mb3` 열 ↔ `utf8mb4` 열 |
| MySQL이 맞추려고 바꾼 쪽 | `o_orderno`(인덱스 열) | `ls_p_code`(인덱스 열) |
| 경고 | 1739 `uk_orders_no` | 1739 `idx_stock_code` |
| 고친 방법 | 상수를 열의 모양에 맞춤 | 바꾸는 일을 반대쪽 값에 걺 |

두 문제 모두 같은 값이 모양만 달랐습니다. 모양이 다르면 MySQL은 비교하기 전에 한쪽을 바꿔요. **바뀌는 쪽이 인덱스 열이면, 3-01에서 함수로 감싼 것과 같아집니다.** 쿼리에는 함수가 보이지 않지만 MySQL이 대신 씌운 거예요. 그래서 이런 문제는 쿼리만 읽어서는 찾기 어렵고, `explain`의 경고와 `possible_keys` · `ref` 칸이 단서가 됩니다.

## 더 해 보기

2-02에서 재고 행이 없는 부품 40,000개를 셌습니다. 그때 계획은 두 줄 모두 `type: index`였어요. 오후의 답안처럼 고쳐서 재 봅니다.

```{.sql file="examples/lab/ch/3-02/03-no-stock-convert.sql"}
-- 3-02 재고 행이 없는 부품 수 (2-02의 쿼리를 고친 것)
SELECT COUNT(*)
  FROM part p
  LEFT JOIN legacy_stock s ON s.ls_p_code = CONVERT(p.p_code USING utf8mb3)
 WHERE s.ls_id IS NULL;
```

```console
docker compose exec mysql bash lab.sh measure ch/2-02/02-no-stock.sql
docker compose exec mysql bash lab.sh measure ch/3-02/03-no-stock-convert.sql
```

::: predict
고친 쿼리는 빨라질까요? ______
:::

답은 **풀이 9**에 있습니다.

## 할 수 있다

- [ ] 글자 열을 숫자와 비교하면 인덱스를 못 쓴다는 것을 알고, 상수를 열의 타입과 저장된 모양에 맞출 수 있다.
- [ ] 문자셋이 다른 두 열을 이을 때 어느 쪽이 바뀌는지 알고, 바뀌는 일을 이 조인에서 인덱스가 필요 없는 쪽(먼저 읽는 쪽)에 걸 수 있다.
- [ ] `explain`의 경고 1739를 읽고, 어느 인덱스를 왜 못 썼는지 말할 수 있다.
- [ ] 계획이 `ref`로 바뀌어도 느려질 수 있다는 것을 재서 확인할 수 있다.

## 풀이 {.answers}

### 풀이 1 — 아침: 돌려 본 결과와 계획

```text
문제 02 — 결과: 같음 (행 순서까지)
  내 쿼리 : 1행 · 246.41 ms · 읽은 행 750000
  답안    : 1행 · 0.20 ms · 읽은 행 1
```

| table | type | possible_keys | key | rows | filtered |
| --- | --- | --- | --- | ---: | ---: |
| orders | ALL | uk_orders_no | NULL | 743102 | 10.00 |

```text
경고 1739: Cannot use ref access on index 'uk_orders_no' due to type
  or collation conversion on field 'o_orderno'
경고 1739: Cannot use range access on index 'uk_orders_no' due to type
  or collation conversion on field 'o_orderno'
```

(경고는 폭에 맞춰 줄을 나눴습니다.)

주문은 찾습니다. 결과도 답안과 같아요. 그런데 한 건을 찾으려고 75만 행을 읽었습니다. 3-01과 다른 점이 있어요. `possible_keys`에 `uk_orders_no`가 **올라 있는데** `key`가 비었습니다. 쓸 만한 인덱스로 떠올렸다가 내려놓은 거예요. 경고가 그 이유입니다. "`o_orderno` 열의 타입이나 콜레이션을 바꿔야 해서 `uk_orders_no`로 찾을 수 없다."

### 풀이 2 — 아침: 힌트 1

`o_orderno`는 글자이고 `123456`은 숫자입니다. 글자 `'0000123456'`과 숫자 `123456`을 같다고 보려면, MySQL은 둘 중 무엇을 무엇으로 바꿔야 할까요? 그 일을 75만 행 중 어느 행에 해야 할까요?

### 풀이 3 — 아침: 힌트 2

인덱스 `uk_orders_no`에 줄 서 있는 값은 `'0000123456'` 같은 글자입니다. 쿼리 쪽 값을 그 모양 그대로 써 주면 어떨까요?

### 풀이 4 — 아침: 답안

```{.sql file="examples/lab/answers/02.sql"}
-- 02 답안 — 열의 타입(문자열)과 저장된 모양(10자리, 앞을 0으로 채움)에 맞춥니다
SELECT o_orderkey, o_orderno, o_custkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_orderno = '0000123456';
```

| | 시간 | 읽은 행 | `type` / `key` |
| --- | ---: | ---: | --- |
| 고치기 전 | 246.41 ms | 750,000 | `ALL` / 없음 |
| 고친 후 | 0.20 ms | 1 | `const` / `uk_orders_no` |

`type: const`는 유니크 인덱스로 딱 한 행을 찾았다는 뜻입니다(1-07 2절).

**이 패턴의 이름: 비교하는 값의 타입을 열에 맞추기.**

**왜 바뀌나.** MySQL은 글자와 숫자를 비교할 때 둘 다 숫자로 바꿔 비교합니다. 바뀌는 쪽에 `o_orderno` 열도 들어가니, 모든 행의 주문번호를 숫자로 바꿔 봐야 해요. 3-01에서 `DATE_FORMAT(o_orderdate, …)`를 쓴 것과 같은 일이 쿼리에 보이지 않게 일어난 겁니다. 상수를 글자로 쓰면 바꿀 일이 없어 인덱스로 바로 찾아요.

**주의할 것.**

따옴표만 붙이면 안 됩니다. **저장된 모양**까지 맞춰야 해요. 앞의 0을 빼고 `'123456'`으로 쓰면 빨라지기는 하지만 결과가 0건입니다.

```{.sql file="examples/lab/ch/3-02/01-orderno-short.sql"}
-- 3-02 따옴표는 붙였지만 앞의 0을 빼먹은 경우
SELECT COUNT(*)
  FROM orders
 WHERE o_orderno = '123456';
```

검증 환경에서 `COUNT(*)`는 0, 읽은 행 0 · 0.15 ms였습니다. 숫자로 비교할 때는 `'0000123456'`이 숫자 123456이 되어 찾아졌던 거예요. 빠른데 틀린 쿼리입니다. 채점기가 결과부터 보는 까닭이에요.

실제 코드에서는 이 값이 대개 애플리케이션의 변수로 들어옵니다. 변수의 타입이 숫자면 같은 일이 생겨요. 열이 글자면 넘기는 값도 글자로 넘깁니다.

### 풀이 5 — 오후: 돌려 본 결과와 계획

```text
문제 03 — 결과: 같음 (행 순서까지)
  내 쿼리 : 2362행 · 232.97 ms · 읽은 행 122362
  답안    : 2362행 · 28.25 ms · 읽은 행 10314
```

| table | type | possible_keys | key | ref | rows | Extra |
| --- | --- | --- | --- | --- | ---: | --- |
| s | ALL | idx_stock_code | NULL | NULL | 60282 | Using temporary; Using filesort |
| p | eq_ref | uk_part_code,idx_part_brand | uk_part_code | tpch.s.ls_p_code | 1 | Using index condition; Using where |

```text
경고 1739: Cannot use ref access on index 'idx_stock_code' due to type
  or collation conversion on field 'ls_p_code'
```

(칸 일부만 싣고, 경고는 폭에 맞춰 줄을 나눴습니다.)

MySQL은 `Brand#13` 부품 3,976개부터 읽지 않았습니다. **재고 60,000행을 전부 읽고**(`s`, `ALL`), 재고 한 행마다 부품을 유니크 인덱스로 찾아(`p`, `eq_ref`) 브랜드를 걸렀어요. 경고는 아침과 같은 번호 1739입니다. 이번에는 `ls_p_code` 열을 바꿔야 해서 `idx_stock_code`를 못 쓴다고 해요.

### 풀이 6 — 오후: 힌트 1

`p_code`는 `utf8mb4`, `ls_p_code`는 `utf8mb3`입니다. 둘을 비교하려면 한쪽을 다른 쪽 문자셋으로 바꿔야 해요. `utf8mb4`는 `utf8mb3`가 담는 글자를 모두 담을 수 있고, 반대는 아닙니다. MySQL은 어느 쪽을 바꿨을까요? 경고에 나온 열 이름을 보세요.

### 풀이 7 — 오후: 힌트 2

아침에는 상수를 열의 모양에 맞췄습니다. 이번에는 둘 다 열이에요. 바꾸는 일을 `ls_p_code`가 아니라 `p.p_code`에 걸려면 어떻게 쓰면 될까요? 글자의 문자셋을 바꾸는 함수는 `CONVERT(값 USING 문자셋)`입니다.

### 풀이 8 — 오후: 답안

```{.sql file="examples/lab/answers/03.sql"}
-- 03 답안 — 변환을 utf8mb4 쪽(part) 값에 걸어 legacy_stock 인덱스를 살립니다
SELECT p.p_code, p.p_name, s.ls_warehouse, s.ls_qty
  FROM part p
  JOIN legacy_stock s ON s.ls_p_code = CONVERT(p.p_code USING utf8mb3)
 WHERE p.p_brand = 'Brand#13'
 ORDER BY p.p_code;
```

| table | type | key | ref | rows | Extra |
| --- | --- | --- | --- | ---: | --- |
| p | ref | idx_part_brand | const | 3976 | Using index condition; Using filesort |
| s | ref | idx_stock_code | func | 1 | Using index condition |

| | 시간 | 읽은 행 |
| --- | ---: | ---: |
| 고치기 전 | 232.97 ms | 122,362 |
| 고친 후 | 28.25 ms | 10,314 |

**이 패턴의 이름: 문자셋이 다른 열을 이을 때 바꾸는 쪽을 정하기.**

**왜 바뀌나.** MySQL은 더 넓은 쪽(`utf8mb4`)에 맞추려고 `ls_p_code`를 바꿨습니다. 그러면 재고 인덱스로는 짝을 찾을 수 없으니, 재고를 전부 읽고 부품을 찾아가는 계획을 골랐어요. 답안은 `p.p_code`를 `utf8mb3`로 바꿔 넘깁니다. 이제 `ls_p_code`는 그대로라, 브랜드 인덱스로 부품 3,976개를 찾고 부품마다 재고 인덱스로 짝을 찾습니다. 계획의 `ref: func`가 "함수를 거친 값으로 찾는다"는 표시예요.

MySQL이 몰래 하던 일을 그대로 써 보면 차이가 잘 보입니다.

```{.sql file="examples/lab/ch/3-02/02-stock-wrong-side.sql"}
-- 3-02 변환을 legacy_stock 쪽에 직접 건 경우 (MySQL이 몰래 하던 일)
SELECT p.p_code, p.p_name, s.ls_warehouse, s.ls_qty
  FROM part p
  JOIN legacy_stock s ON CONVERT(s.ls_p_code USING utf8mb4) = p.p_code
 WHERE p.p_brand = 'Brand#13'
 ORDER BY p.p_code;
```

검증 환경에서 2362행 · 232.19 ms · 읽은 행 122,362. 고치기 전과 같은 숫자이고, 계획도 같은 모양입니다(`s`가 `ALL`). 이번에는 `possible_keys`에서도 `idx_stock_code`가 빠져요. 함수를 눈에 보이게 썼으니 처음부터 후보가 아닌 거죠.

**주의할 것.**

- `utf8mb4`를 `utf8mb3`로 바꾸는 것은 좁히는 방향입니다. 이모지처럼 `utf8mb3`에 없는 글자가 들어 있으면 같은 값이 되지 않아요. 부품 코드처럼 영문과 숫자만 쓰는 열이라 안전한 답안입니다.
- `explain`에 경고 1287도 함께 나올 수 있습니다. "`utf8mb3`는 앞으로 없어질 예정이니 `utf8mb4`를 쓰라"는 안내예요. 근본적인 해결은 `legacy_stock`의 문자셋을 `utf8mb4`로 바꾸는 일입니다. 다만 운영 DB에서 테이블을 바꾸는 작업은 크기에 따라 오래 걸리고 다른 일을 막을 수 있어서, 쿼리로 먼저 고치는 경우가 많아요. 이 책에서는 테이블을 바꾸는 작업까지 재 보지는 않았습니다.
- 고친 후에도 `Using filesort`(부품 코드 순 정렬)가 남습니다. 정렬할 행이 2,362행뿐이라, 이 쿼리에서는 손대지 않았어요.

### 풀이 9 — 더 해 보기의 답

| 쿼리 | 시간 | 읽은 행 | 계획 |
| --- | ---: | ---: | --- |
| 2-02 그대로 | 89.34 ~ 103.51 ms | 160,000 | `p` index · `s` index, hash join |
| `CONVERT`로 고침 | 278.47 ~ 280.38 ms | 160,000 | `p` index · `s` ref |

(두 쿼리를 번갈아 두 번씩 쟀습니다.)

느려졌습니다. 계획은 재고 인덱스로 짝을 하나씩 찾는 `ref`로 바뀌었는데도요. 이 쿼리는 짝이 **없는** 부품을 세니, 부품 10만 개를 어차피 다 봐야 합니다. 읽은 행은 16만으로 같고, 하는 일만 "재고 인덱스를 한 번 훑어 해시 조인(2-02)으로 맞추기"에서 "부품마다 재고 인덱스를 10만 번 찾아가기"로 바뀌었어요. 1-06 7절에서 인덱스로 36만 행을 읽는 쪽이 더 느렸던 것과 같은 이야기입니다.

그래서 이 책은 읽은 행을 먼저 보되, 시간도 함께 봅니다. 경고 1739가 뜬다고 늘 고쳐야 하는 것은 아니에요. 고친 뒤 재 보고 정합니다.
