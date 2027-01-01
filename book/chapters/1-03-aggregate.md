# 1-03 세고 묶기

"주문이 몇 건인가", "고객마다 주문이 몇 건인가"처럼, 여러 행을 하나의 숫자로 줄이는 일을 **집계**라고 합니다. 튜닝할 쿼리의 상당수가 집계를 해요. 그리고 집계는 결과가 몇 행이든 **읽는 행은 많을 수 있다**는 점에서 튜닝과 가깝습니다. 75만 행을 읽어 숫자 하나를 내는 일이 흔하니까요.

## 이 장에서 할 것

1. 집계 함수 다섯 가지(`COUNT` · `SUM` · `AVG` · `MIN` · `MAX`)를 씁니다.
2. `GROUP BY`로 묶음마다 집계합니다.
3. `HAVING`으로 묶음을 거릅니다.
4. `DISTINCT`로 겹치는 값을 하나로 줄입니다.

## 1. 집계 함수

```{.sql file="examples/lab/ch/1-03/01-aggregates-1996.sql"}
-- 1-03 1996년 주문: 건수 · 합계 · 평균 · 가장 이른 날 · 가장 늦은 날
SELECT COUNT(*), SUM(o_totalprice), AVG(o_totalprice),
       MIN(o_orderdate), MAX(o_orderdate)
  FROM orders
 WHERE o_orderdate >= '1996-01-01' AND o_orderdate < '1997-01-01';
```

| COUNT(*) | SUM(o_totalprice) | AVG(o_totalprice) | MIN(o_orderdate) | MAX(o_orderdate) |
| ---: | ---: | ---: | --- | --- |
| 114407 | 16727865077.23 | 146213.650189 | 1996-01-01 | 1996-12-31 |

`WHERE`가 1996년 주문 114,407행을 남기고, 집계 함수가 그 행들을 숫자 하나씩으로 줄였습니다.

| 함수 | 하는 일 |
| --- | --- |
| `COUNT(*)` | 행 수 |
| `SUM(열)` | 합계 |
| `AVG(열)` | 평균 |
| `MIN(열)` · `MAX(열)` | 가장 작은 값 · 가장 큰 값. 날짜에도 쓸 수 있습니다 |

날짜 조건을 "1996-01-01 이상, 1997-01-01 미만"으로 쓴 것을 봐 두세요. 1년을 날짜 열 그대로 범위로 말한 거예요. 이렇게 쓰는 이유는 3부 첫 장에서 나옵니다.

`SUM` · `AVG` · `MIN` · `MAX`도 `COUNT(열)`처럼 **비어 있는 값은 빼고** 계산합니다(앞 장).

## 2. 묶음마다 — `GROUP BY`

주문 상태(`o_orderstatus`)별로 몇 건인지 셉니다.

```{.sql file="examples/lab/ch/1-03/02-status-groups.sql"}
-- 1-03 주문 상태별 건수
SELECT o_orderstatus, COUNT(*)
  FROM orders
 GROUP BY o_orderstatus
 ORDER BY o_orderstatus;
```

::: predict
주문 상태는 F(끝남) · O(진행 중) · P(일부만 끝남) 세 가지입니다. 75만 건이 셋에 어떻게 나뉠까요? 고르게 25만 건씩일까요?

F ______ O ______ P ______
:::

`GROUP BY 열`은 그 열의 값이 같은 행끼리 묶고, 집계 함수를 **묶음마다** 계산합니다. 결과는 묶음 하나에 한 행이에요. 묶음은 **그룹**이라고도 부릅니다. 열을 여럿 쓰면(`GROUP BY 열1, 열2`) 두 열의 값이 **모두** 같은 행끼리 한 묶음이 돼요. 결과는 풀이 1에 있습니다.

같은 방법으로 업종(`c_mktsegment`)별 고객 수를 셉니다.

```{.sql file="examples/lab/ch/1-03/03-segment-groups.sql"}
-- 1-03 업종별 고객 수
SELECT c_mktsegment, COUNT(*)
  FROM customer
 GROUP BY c_mktsegment
 ORDER BY c_mktsegment;
```

| c_mktsegment | COUNT(*) |
| --- | ---: |
| AUTOMOBILE | 14881 |
| BUILDING | 15018 |
| FURNITURE | 14968 |
| HOUSEHOLD | 15214 |
| MACHINERY | 14919 |

업종은 다섯 가지가 거의 고르게, 각각 약 20%씩입니다. 값이 고르게 퍼졌는지, 한쪽에 몰렸는지는 1-06에서 인덱스가 쓸모 있는지를 따질 때 다시 중요해져요.

## 3. 비어 있는 값도 한 묶음이 된다

고객별 주문 수를 고객 번호 순으로 앞의 세 묶음만 봅니다.

```{.sql file="examples/lab/ch/1-03/04-group-null.sql"}
-- 1-03 고객별 주문 수: 앞의 세 묶음
SELECT o_custkey, COUNT(*)
  FROM orders
 GROUP BY o_custkey
 ORDER BY o_custkey
 LIMIT 3;
```

| o_custkey | COUNT(*) |
| ---: | ---: |
| NULL | 22172 |
| 1 | 8 |
| 2 | 12 |

맨 앞에 `NULL` 묶음이 있습니다. 비회원 주문 22,172건이 한 묶음으로 모였어요. `WHERE`의 비교에서는 `NULL = NULL`이 "모름"이었지만, `GROUP BY`는 비어 있는 값끼리 한 묶음으로 모읍니다. 그리고 `ORDER BY`에서 `NULL`은 가장 작은 값처럼 맨 앞에 와요.

비회원 묶음을 빼려면 묶기 전에 `WHERE o_custkey IS NOT NULL`로 거릅니다.

```{.sql file="examples/lab/ch/1-03/05-top-customers.sql"}
-- 1-03 주문이 가장 많은 고객 다섯 명
SELECT o_custkey, COUNT(*) AS orders_n
  FROM orders
 WHERE o_custkey IS NOT NULL
 GROUP BY o_custkey
 ORDER BY orders_n DESC, o_custkey
 LIMIT 5;
```

| o_custkey | orders_n |
| ---: | ---: |
| 37984 | 41 |
| 65557 | 40 |
| 42595 | 38 |
| 11737 | 37 |
| 12241 | 37 |

`ORDER BY`에 집계 결과의 이름(`orders_n`)을 쓸 수 있습니다. 주문 수가 같으면 고객 번호 순으로 정했어요(1-01 5절).

## 4. 묶음을 거르기 — `HAVING`

"주문이 37건 이상인 고객"처럼 **집계 결과로** 거르고 싶을 때는 `WHERE`가 아니라 `HAVING`을 씁니다.

```{.sql file="examples/lab/ch/1-03/06-having.sql"}
-- 1-03 주문이 37건 이상인 고객
SELECT o_custkey, COUNT(*) AS orders_n
  FROM orders
 WHERE o_custkey IS NOT NULL
 GROUP BY o_custkey
HAVING COUNT(*) >= 37
 ORDER BY o_custkey;
```

| o_custkey | orders_n |
| ---: | ---: |
| 11737 | 37 |
| 12241 | 37 |
| 17350 | 37 |
| 37984 | 41 |
| 42595 | 38 |
| 65557 | 40 |

37건인 고객이 셋이에요. 3절에서 "다섯 명"을 뽑을 때는 그중 17350번이 고객 번호 순서에 밀려 빠졌습니다. `LIMIT`으로 자를 때는 같은 값에서 잘리는 행이 생긴다는 것을 이렇게 볼 수 있어요.

`WHERE`와 `HAVING`은 거르는 때가 다릅니다.

| | 언제 거르나 | 쓸 수 있는 것 |
| --- | --- | --- |
| `WHERE` | 묶기 **전**, 행마다 | 열의 값 |
| `HAVING` | 묶은 **뒤**, 묶음마다 | 집계 결과(`COUNT(*)` 등) |

MySQL이 쿼리를 처리하는 순서로 보면 이렇습니다.

```text
FROM → WHERE → GROUP BY → HAVING → SELECT → ORDER BY → LIMIT
```

이 순서는 튜닝에서 중요합니다. `WHERE`에서 많이 걸러 낼수록 그 뒤의 일(묶기, 정렬)이 줄어요. 5부의 집계 장에서 다시 봅니다.

## 5. 묶지 않은 열

이 쿼리는 돌지 않습니다.

```{.sql file="examples/lab/ch/1-03/07-bad-group.sql"}
-- 1-03 묶지 않은 열을 그대로 보여 달라고 하면
SELECT o_custkey, o_orderdate, COUNT(*)
  FROM orders
 GROUP BY o_custkey;
```

```text
ERROR 1055 (42000): Expression #2 of SELECT list is not in GROUP BY
clause and contains nonaggregated column 'tpch.orders.o_orderdate' ...
```

고객 한 명의 묶음에는 주문이 여러 건 있고, 주문일도 여러 개예요. 그중 어느 날짜를 보여 줄지 정하지 않았으니 MySQL이 거절합니다. 보여 주고 싶은 것이 "마지막 주문일"이면 `MAX(o_orderdate)`처럼 집계 함수로 하나를 골라야 해요.

::: note
오류 문장은 검증 환경의 `mysql` 클라이언트에서 본 것을 두 줄로 줄였습니다. DBeaver에서는 같은 오류 번호(1055)가 다른 모양의 창으로 나올 수 있습니다(검증하지 못했습니다).
:::

## 6. 겹치는 값을 하나로 — `DISTINCT`

`SELECT DISTINCT`는 결과에서 똑같은 행을 하나만 남깁니다.

```{.sql file="examples/lab/ch/1-03/08-distinct-status.sql"}
-- 1-03 주문 상태에는 어떤 값이 있나
SELECT DISTINCT o_orderstatus
  FROM orders
 ORDER BY o_orderstatus;
```

| o_orderstatus |
| --- |
| F |
| O |
| P |

`COUNT(DISTINCT 열)`은 겹치지 않는 값이 몇 가지인지 셉니다.

```{.sql file="examples/lab/ch/1-03/09-count-distinct.sql"}
-- 1-03 주문을 한 번이라도 한 고객은 몇 명인가
SELECT COUNT(DISTINCT o_custkey)
  FROM orders;
```

::: predict
고객은 75,000명입니다. 주문을 한 번이라도 한 고객은 몇 명일까요? 힌트: `COUNT(DISTINCT 열)`도 비어 있는 값은 세지 않습니다.

내 예측: ______________ 명
:::

답은 풀이 2에 있어요.

`DISTINCT`는 편하지만, 겹치는 것을 찾으려면 결과를 모두 모은 뒤 비교해야 합니다. 4부에 "조인해서 행이 불어난 것을 `DISTINCT`로 줄이는" 쿼리가 나와요. 그때 이 비용을 다시 봅니다.

## 할 수 있다

- [ ] 집계 함수 다섯 가지로 건수 · 합계 · 평균 · 가장 작은 값 · 가장 큰 값을 구할 수 있다.
- [ ] `GROUP BY`로 묶음마다 집계하고, `NULL`도 한 묶음이 된다는 것을 안다.
- [ ] `WHERE`와 `HAVING`의 차이를 처리 순서로 설명할 수 있다.
- [ ] `GROUP BY`에 없는 열은 집계 함수로 골라야 한다는 것을 안다.
- [ ] `COUNT(DISTINCT 열)`로 겹치지 않는 값의 수를 셀 수 있다.

## 풀이 {.answers}

### 풀이 1 — 주문 상태별 건수

| o_orderstatus | COUNT(*) |
| --- | ---: |
| F | 364780 |
| O | 365884 |
| P | 19336 |

고르지 않습니다. F와 O가 거의 반씩이고, P는 19,336건으로 **전체의 2.6%**뿐이에요.

이렇게 한 값이 아주 적은 열은 튜닝에서 쓸모가 있습니다. "P 상태의 주문"을 찾으면 75만 건 중 2만 건만 보면 되니까요. 반대로 "F 상태의 주문"을 찾으면 절반을 봐야 합니다. 같은 열에 같은 모양의 조건인데, **어떤 값이냐에 따라 걸러 내는 양이 다릅니다.** 1-06에서 이것을 "선택도"라는 말로 다시 봐요.

### 풀이 2 — 주문을 한 번이라도 한 고객

| COUNT(DISTINCT o_custkey) |
| ---: |
| 49998 |

49,998명입니다. 비회원 주문의 `NULL`은 세지 않았어요. 75,000 − 49,998 = **25,002명은 주문이 한 건도 없는** 고객입니다. 고객의 3분의 1이에요. 이 숫자는 다음 장에서 테이블을 이을 때 다른 방법으로 다시 세어 맞춰 봅니다.
