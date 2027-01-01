# 1-02 비어 있는 값, NULL

앞 장에서 `orders`의 `o_custkey`는 비어 있을 수 있다고 했습니다(`DESCRIBE`의 `Null`이 `YES`). 이 데이터에서는 **비회원 주문**, 곧 고객 없이 들어온 주문이에요. 비어 있는 값을 SQL에서는 `NULL`이라고 씁니다.

`NULL`은 작아 보이지만, 4부에서 결과가 **오류 없이 틀리는** 쿼리의 원인이 됩니다. 이 장에서 `NULL`이 비교와 셈에서 어떻게 움직이는지 미리 익혀 둡니다.

## 이 장에서 할 것

1. 비어 있을 수 있는 열을 찾습니다.
2. `= NULL`과 `IS NULL`의 차이를 봅니다.
3. 참 · 거짓 말고 세 번째 답인 "모름"을 익힙니다.
4. `COUNT(*)`와 `COUNT(열)`이 다른 이유를 봅니다.

## 1. 비어 있을 수 있는 열

```{.sql file="examples/lab/ch/1-02/01-nullable-columns.sql"}
-- 1-02 비어 있을 수 있는 열은 어디인가
SELECT table_name, column_name
  FROM information_schema.columns
 WHERE table_schema = 'tpch'
   AND is_nullable = 'YES'
 ORDER BY table_name, column_name;
```

| TABLE_NAME | COLUMN_NAME |
| --- | --- |
| nation | n_comment |
| orders | o_custkey |
| region | r_comment |

설명 글(`comment`)을 빼면 `o_custkey` 하나뿐입니다. 원래 TPC-H에는 이 열이 늘 차 있는데, 실무 DB에는 비회원 주문처럼 비어 있는 값이 흔해서 연습용으로 일부를 비워 두었어요(2부에서 봅니다).

## 2. 비회원 주문 세기

"고객이 비어 있는 주문"을 처음 쓰면 이렇게 쓰기 쉽습니다.

```{.sql file="examples/lab/ch/1-02/02-equals-null.sql"}
-- 1-02 고객이 비어 있는 주문을 = 로 찾기
SELECT COUNT(*)
  FROM orders
 WHERE o_custkey = NULL;
```

::: predict
결과는 몇일까요?

내 예측: ______________
:::

결과는 풀이 1에 있습니다. 비어 있는 값을 찾을 때는 `=`가 아니라 `IS NULL`을 씁니다.

```{.sql file="examples/lab/ch/1-02/03-is-null.sql"}
-- 1-02 고객이 비어 있는 주문을 IS NULL 로 찾기
SELECT COUNT(*)
  FROM orders
 WHERE o_custkey IS NULL;
```

| COUNT(*) |
| ---: |
| 22172 |

비회원 주문은 22,172건, 전체 주문의 약 3%입니다. 비어 있지 않은 것은 `IS NOT NULL`로 찾아요.

## 3. 참, 거짓, 그리고 모름

왜 `= NULL`로는 찾을 수 없을까요? `NULL`은 "값이 없음", 다르게 말하면 "**무슨 값인지 모름**"입니다. 모르는 값과 비교하면 답도 "모름"이 돼요. MySQL에서 비교의 결과를 직접 보면 이렇습니다. `1`은 참, `0`은 거짓이에요.

```{.sql file="examples/lab/ch/1-02/04-compare-null.sql"}
-- 1-02 NULL 과 비교하면 무엇이 나오나 (1 참, 0 거짓, NULL 모름)
SELECT 1 = 1, 1 = 2, 1 = NULL, NULL = NULL, 1 <> NULL, NULL IS NULL;
```

| 1 = 1 | 1 = 2 | 1 = NULL | NULL = NULL | 1 <> NULL | NULL IS NULL |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 1 | 0 | NULL | NULL | NULL | 1 |

- `1 = NULL`: 모르는 값이 1인지 아닌지 모르니 **모름**.
- `NULL = NULL`: 모르는 값 둘이 같은지도 모르니 **모름**.
- `1 <> NULL`(같지 않다): 이것도 **모름**.
- `NULL IS NULL`만 참입니다. `IS NULL`은 "비어 있는가"를 묻기 때문이에요.

그리고 `WHERE`는 조건이 **참인 행만** 남깁니다. 거짓인 행도, 모름인 행도 버려요. 2절의 `WHERE o_custkey = NULL`은 75만 행 모두에서 "모름"이라 0행이 된 것입니다.

조건을 `AND` · `OR`로 이을 때도 모름이 끼어듭니다.

```{.sql file="examples/lab/ch/1-02/05-and-or-null.sql"}
-- 1-02 모름(NULL)이 AND · OR 와 만나면
SELECT TRUE AND NULL, FALSE AND NULL, TRUE OR NULL, FALSE OR NULL;
```

::: predict
네 칸에 각각 1(참) · 0(거짓) · NULL(모름) 중 무엇이 나올까요? "모름"에 참을 넣어도, 거짓을 넣어도 답이 같으면 그 답이 나옵니다.

| TRUE AND NULL | FALSE AND NULL | TRUE OR NULL | FALSE OR NULL |
| --- | --- | --- | --- |
| | | | |
:::

답은 풀이 2에 있어요.

## 4. "아닌 것"을 셀 때

이번에는 "고객 7번이 아닌 주문"을 셉니다. 고객 7번의 주문은 앞 장에서 19건이었어요.

```{.sql file="examples/lab/ch/1-02/06-not-cust7.sql"}
-- 1-02 고객 7번이 아닌 주문은 몇 건인가
SELECT COUNT(*)
  FROM orders
 WHERE o_custkey <> 7;
```

::: predict
전체 750,000건에서 19건을 빼면 749,981건입니다. 결과도 749,981일까요?

내 예측: ______________
:::

풀이 3에서 맞춰 봅니다. 이 장에서 가장 중요한 결과예요.

## 5. `COUNT(*)`와 `COUNT(열)`

`COUNT`는 괄호 안에 무엇을 쓰느냐에 따라 세는 것이 다릅니다.

```{.sql file="examples/lab/ch/1-02/07-count-star-vs-col.sql"}
-- 1-02 COUNT(*) 와 COUNT(열)
SELECT COUNT(*), COUNT(o_custkey)
  FROM orders;
```

| COUNT(*) | COUNT(o_custkey) |
| ---: | ---: |
| 750000 | 727828 |

- `COUNT(*)`는 **행**을 셉니다. 750,000.
- `COUNT(o_custkey)`는 그 열이 **비어 있지 않은 행**만 셉니다. 750,000 − 22,172 = 727,828.

"주문이 몇 건인가"와 "고객이 있는 주문이 몇 건인가"는 다른 질문이고, 이 둘을 바꿔 쓰면 숫자가 달라집니다.

## 6. 비어 있으면 다른 값으로 — `IFNULL`

보여 줄 때 비어 있는 칸을 다른 값으로 바꾸려면 `IFNULL(열, 대신할 값)`을 씁니다.

```{.sql file="examples/lab/ch/1-02/08-ifnull.sql"}
-- 1-02 비어 있으면 다른 값으로 바꿔 보여 주기
SELECT o_orderkey, o_custkey, IFNULL(o_custkey, 0) AS cust_or_0
  FROM orders
 WHERE o_orderkey >= 35 AND o_orderkey <= 38
 ORDER BY o_orderkey;
```

| o_orderkey | o_custkey | cust_or_0 |
| ---: | ---: | ---: |
| 35 | 63794 | 63794 |
| 36 | 57626 | 57626 |
| 37 | NULL | 0 |
| 38 | 62414 | 62414 |

주문 37번이 비회원 주문이에요. `AS cust_or_0`은 결과 열에 이름을 붙이는 것입니다. `IFNULL`은 3부의 "비어 있는 칸은 빼고 검색해 주세요" 장에서 다시 나옵니다.

::: tip
`COALESCE(열, 대신할 값)`도 같은 일을 합니다. `COALESCE`는 다른 DB에서도 쓰는 표준 이름이고, `IFNULL`은 MySQL의 이름이에요.
:::

## 할 수 있다

- [ ] 비어 있는 값을 찾을 때 `= NULL`이 아니라 `IS NULL`을 쓴다.
- [ ] `NULL`과 비교하면 참도 거짓도 아닌 "모름"이 되고, `WHERE`는 참인 행만 남긴다는 것을 안다.
- [ ] `<> 값` 조건이 비어 있는 행까지 버린다는 것을 설명할 수 있다.
- [ ] `COUNT(*)`와 `COUNT(열)`의 차이를 말할 수 있다.

## 풀이 {.answers}

### 풀이 1 — `= NULL`의 결과

| COUNT(*) |
| ---: |
| 0 |

0입니다. 비회원 주문이 22,172건 있는데도 하나도 세지 않았어요. 오류도 나지 않습니다. 이유는 3절에서 봅니다.

### 풀이 2 — `AND` · `OR`와 모름

| TRUE AND NULL | FALSE AND NULL | TRUE OR NULL | FALSE OR NULL |
| ---: | ---: | ---: | ---: |
| NULL | 0 | 1 | NULL |

- `FALSE AND 모름`: 한쪽이 이미 거짓이면 다른 쪽이 무엇이든 거짓입니다. 그래서 0.
- `TRUE OR 모름`: 한쪽이 이미 참이면 다른 쪽이 무엇이든 참입니다. 그래서 1.
- 나머지 둘은 모름에 무엇이 들어가느냐에 따라 답이 달라지니 모름입니다.

조건 여러 개를 `AND`로 이었을 때 그중 하나라도 "모름"이면, 나머지가 모두 참이어도 전체가 "모름"이 되어 `WHERE`에서 버려집니다. 4부 첫 장에서 이 성질 때문에 결과가 0행이 되는 쿼리를 만나요.

### 풀이 3 — 고객 7번이 아닌 주문

| COUNT(*) |
| ---: |
| 727809 |

749,981이 아니라 727,809입니다. 22,172건이 모자라요. 비회원 주문 22,172건의 숫자와 같습니다.

비회원 주문에서는 `o_custkey <> 7`이 `NULL <> 7`, 곧 "모름"이 됩니다. 고객이 없으니 고객 7번이 아닌 것이 분명해 보이지만, SQL은 "모르는 값이 7이 아닌지 모른다"고 봐요. 그래서 `WHERE`가 버립니다.

비회원 주문까지 넣고 싶다면, 앞 쿼리의 `WHERE` 줄을 이렇게 바꿉니다.

```{.sql .excerpt}
WHERE o_custkey <> 7 OR o_custkey IS NULL
```

검증 환경에서 이렇게 고쳐 세면 749,981건이 나왔습니다.

**"아닌 것"을 셀 때는, 그 열이 비어 있을 수 있는지부터 확인하세요.** `DESCRIBE`의 `Null` 칸이 `YES`면 이 문제가 생길 수 있습니다.
