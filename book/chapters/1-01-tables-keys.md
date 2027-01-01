# 1-01 테이블과 키

튜닝은 "이 쿼리가 몇 행을 읽나"를 따지는 일입니다. 그러려면 먼저 테이블에 무엇이 들어 있고, 한 행이 무엇을 뜻하는지 알아야 해요. 이 장에서는 연습 데이터의 테이블 9개를 둘러보고, 행 하나를 가리키는 열인 **키**와, 결과의 순서를 정하는 `ORDER BY`를 배웁니다.

## 이 장에서 할 것

1. 테이블 9개가 무엇을 담는지 봅니다.
2. 기본 키와 유일 키를 찾습니다.
3. `ORDER BY`와 `LIMIT`으로 순서를 정해 앞의 몇 행만 봅니다.

## 1. 테이블 9개

연습 데이터는 부품을 사고파는 가상의 도매 회사입니다. 고객이 주문을 하고, 주문 하나에는 부품을 몇 개씩 사는 줄이 여러 개 붙어요.

| 테이블 | 한 행이 뜻하는 것 | 행 수 |
| --- | --- | ---: |
| `region` | 지역 하나 (아시아, 유럽 …) | 5 |
| `nation` | 나라 하나 | 25 |
| `supplier` | 공급사 하나 | 5,000 |
| `customer` | 고객 한 명 | 75,000 |
| `part` | 부품 하나 | 100,000 |
| `partsupp` | 어느 공급사가 어느 부품을 대는지, 한 쌍 | 400,000 |
| `orders` | 주문 한 건 | 750,000 |
| `lineitem` | 주문 안의 한 줄 (어느 부품을 몇 개) | 2,999,671 |
| `legacy_stock` | 예전 시스템에서 넘어온 재고 한 줄 | 60,000 |

열 이름 앞에는 테이블의 머리글자가 붙습니다. `o_orderdate`는 `orders`의 주문일, `c_name`은 `customer`의 이름이에요. 열 이름만 보고도 어느 테이블 것인지 알 수 있습니다.

`legacy_stock`은 원래 TPC-H에 없는 테이블이에요. 연습을 위해 더했습니다. 2부에서 무엇을 왜 더했는지 봅니다.

**한 행이 무엇인지**는 튜닝에서 자주 다시 나옵니다. 예를 들어 "주문이 몇 건인가"를 `lineitem`에서 세면, 주문 한 건이 줄 수만큼 여러 번 세어져요. 이 차이는 1-04에서 테이블을 이을 때 다시 봅니다.

## 2. 기본 키 — 행 하나를 가리키는 열

**기본 키**(primary key)는 테이블의 행 하나를 딱 하나로 가리키는 열입니다. 같은 값이 두 번 나올 수 없고, 비어 있을 수도 없어요. 주문 번호 `o_orderkey`가 1인 주문은 하나뿐입니다.

테이블마다 기본 키가 무엇인지는 MySQL이 따로 적어 두는 테이블(`information_schema`)에서 볼 수 있어요.

```{.sql file="examples/lab/ch/1-01/01-primary-keys.sql"}
-- 1-01 테이블마다 기본 키 열
SELECT table_name, column_name, ordinal_position
  FROM information_schema.key_column_usage
 WHERE table_schema = 'tpch'
   AND constraint_name = 'PRIMARY'
 ORDER BY table_name, ordinal_position;
```

`information_schema.key_column_usage`처럼 점(`.`)으로 이으면 "`information_schema` 안의 `key_column_usage` 테이블"이라는 뜻입니다. 이 테이블에는 키마다 어느 열로 되어 있는지가 적혀 있어요. `table_schema = 'tpch'`는 연습 데이터베이스 `tpch`의 것만, `constraint_name = 'PRIMARY'`는 기본 키만 고르는 조건입니다. MySQL은 기본 키에 늘 `PRIMARY`라는 이름을 붙여요. `ordinal_position`은 키 안에서 그 열의 순서(1, 2, …)입니다.

| TABLE_NAME | COLUMN_NAME | ORDINAL_POSITION |
| --- | --- | ---: |
| customer | c_custkey | 1 |
| legacy_stock | ls_id | 1 |
| lineitem | l_orderkey | 1 |
| lineitem | l_linenumber | 2 |
| nation | n_nationkey | 1 |
| orders | o_orderkey | 1 |
| part | p_partkey | 1 |
| partsupp | ps_partkey | 1 |
| partsupp | ps_suppkey | 2 |
| region | r_regionkey | 1 |
| supplier | s_suppkey | 1 |

대부분 열 하나인데, `lineitem`과 `partsupp`는 열 **두 개**가 함께 기본 키입니다(`ORDINAL_POSITION`이 1과 2).

::: predict
`lineitem`의 기본 키는 왜 `l_orderkey` 하나로는 안 되고 `l_linenumber`까지 필요할까요? 1절의 표에서 `lineitem`의 한 행이 무엇인지 떠올려 보세요.

내 생각: ______________________________________________
:::

주문 1번의 줄을 보면 답이 보입니다.

```{.sql file="examples/lab/ch/1-01/03-lines-of-order-1.sql"}
-- 1-01 주문 1번의 주문 줄
SELECT l_orderkey, l_linenumber, l_partkey, l_quantity
  FROM lineitem
 WHERE l_orderkey = 1
 ORDER BY l_linenumber;
```

| l_orderkey | l_linenumber | l_partkey | l_quantity |
| ---: | ---: | ---: | ---: |
| 1 | 1 | 77595 | 17.00 |
| 1 | 2 | 33655 | 36.00 |
| 1 | 3 | 31850 | 8.00 |
| 1 | 4 | 1066 | 28.00 |
| 1 | 5 | 12014 | 24.00 |
| 1 | 6 | 7818 | 32.00 |

풀이 1에서 정리합니다.

## 3. 열의 모양 보기 — `DESCRIBE`

테이블의 열과 타입, 키를 한눈에 보려면 `DESCRIBE`를 씁니다.

```{.sql file="examples/lab/ch/1-01/02-describe-orders.sql"}
-- 1-01 orders 테이블의 열
DESCRIBE orders;
```

| Field | Type | Null | Key | Default | Extra |
| --- | --- | --- | --- | --- | --- |
| o_orderkey | int | NO | PRI | NULL | |
| o_orderno | varchar(12) | NO | UNI | NULL | |
| o_custkey | int | YES | MUL | NULL | |
| o_orderstatus | char(1) | NO | MUL | NULL | |
| o_totalprice | decimal(15,2) | NO | | NULL | |
| o_orderdate | date | NO | MUL | NULL | |
| o_orderpriority | char(15) | NO | | NULL | |
| o_clerk | char(15) | NO | | NULL | |
| o_shippriority | int | NO | | NULL | |
| o_comment | varchar(79) | NO | | NULL | |

| 칸 | 뜻 |
| --- | --- |
| `Type` | 열의 타입. `int`는 정수, `varchar(12)`는 12자까지의 글자, `date`는 날짜, `decimal(15,2)`는 소수점 아래 두 자리까지의 수 |
| `Null` | `YES`면 비어 있을 수 있습니다(다음 장) |
| `Key` `PRI` | 기본 키 |
| `Key` `UNI` | **유일 키.** 기본 키는 아니지만 같은 값이 두 번 나올 수 없는 열. `o_orderno`는 화면에 보여 주는 주문번호예요 |
| `Key` `MUL` | 같은 값이 여러 번 나올 수 있는 열에 인덱스가 있다는 표시. 인덱스는 1-06에서 배웁니다 |

`o_custkey`의 `Null`이 `YES`인 것을 기억해 두세요. 주문인데 고객이 비어 있을 수 있다는 뜻이고, 다음 장의 주제입니다.

## 4. 순서 정하기 — `ORDER BY`

1-00의 풀이에서, `LIMIT`만 쓰면 MySQL이 어느 행을 보여 줄지 약속하지 않는다고 했습니다. 순서를 정하려면 `ORDER BY`를 씁니다.

```{.sql file="examples/lab/ch/1-01/04-cust7-by-date.sql"}
-- 1-01 고객 7번의 주문을 날짜순으로
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 WHERE o_custkey = 7
 ORDER BY o_orderdate;
```

::: predict
고객은 75,000명, 주문은 750,000건입니다. 고객 7번의 주문은 몇 건쯤일까요?

내 예측: ______________ 건
:::

결과는 풀이 2에 있어요. `ORDER BY 열`은 작은 값부터(오름차순), `ORDER BY 열 DESC`는 큰 값부터(내림차순)입니다. `LIMIT`과 함께 쓰면 "가장 큰 몇 개"를 고를 수 있어요.

```{.sql file="examples/lab/ch/1-01/05-top5-price.sql"}
-- 1-01 금액이 가장 큰 주문 다섯 건
SELECT o_orderkey, o_orderdate, o_totalprice
  FROM orders
 ORDER BY o_totalprice DESC
 LIMIT 5;
```

| o_orderkey | o_orderdate | o_totalprice |
| ---: | --- | ---: |
| 1750466 | 1992-11-30 | 512267.69 |
| 2961026 | 1992-09-14 | 505660.38 |
| 2232932 | 1997-04-13 | 500579.60 |
| 2841926 | 1993-01-30 | 495928.10 |
| 1914983 | 1992-07-01 | 492644.84 |

## 5. 순서가 같은 행이 여럿이면

이번에는 가장 이른 날짜의 주문 세 건을 봅니다.

```{.sql file="examples/lab/ch/1-01/06-first-day.sql"}
-- 1-01 가장 이른 날짜의 주문 세 건 (같은 날짜가 많다)
SELECT o_orderkey, o_orderdate
  FROM orders
 ORDER BY o_orderdate
 LIMIT 3;
```

| o_orderkey | o_orderdate |
| ---: | --- |
| 3271 | 1992-01-01 |
| 5607 | 1992-01-01 |
| 20742 | 1992-01-01 |

세 건 모두 1992-01-01이에요. 그날 주문은 몇 건일까요?

```{.sql file="examples/lab/ch/1-01/07-first-day-count.sql"}
-- 1-01 1992-01-01 에 들어온 주문은 몇 건인가
SELECT COUNT(*)
  FROM orders
 WHERE o_orderdate = '1992-01-01';
```

| COUNT(*) |
| ---: |
| 310 |

310건이 모두 "가장 이른 날짜"로 똑같습니다. `ORDER BY o_orderdate`는 날짜 순서만 정할 뿐, 같은 날짜 310건 중 어느 셋을 먼저 보여 줄지는 정하지 않아요.

::: predict
같은 날짜 안의 순서까지 정하려면 무엇을 더하면 될까요? 2절의 기본 키를 떠올려 보세요.

내 생각: ______________________________________________
:::

```{.sql file="examples/lab/ch/1-01/08-first-day-tiebreak.sql"}
-- 1-01 같은 날짜면 주문 키 순으로: 결과가 하나로 정해진다
SELECT o_orderkey, o_orderdate
  FROM orders
 ORDER BY o_orderdate, o_orderkey
 LIMIT 3;
```

결과와 설명은 풀이 3에 있습니다. 이 "같은 값이 여럿일 때 순서" 문제는 4부의 두 장(고객마다 마지막 주문 1건, 25,001번째 페이지)에서 다시 나와요.

## 할 수 있다

- [ ] 테이블 9개 중 `orders`와 `lineitem`의 한 행이 무엇인지 말할 수 있다.
- [ ] `DESCRIBE`로 열의 타입, 비어 있을 수 있는지, 키를 볼 수 있다.
- [ ] 기본 키와 유일 키의 차이를 말할 수 있다.
- [ ] `ORDER BY ... DESC`와 `LIMIT`으로 가장 큰 몇 개를 고를 수 있다.
- [ ] 결과의 순서를 하나로 정하려면 기본 키까지 `ORDER BY`에 넣어야 하는 이유를 안다.

## 풀이 {.answers}

### 풀이 1 — `lineitem`의 기본 키가 두 열인 이유

`lineitem`의 한 행은 "주문 **안의** 한 줄"입니다. 주문 1번에는 줄이 6개 있고, 6줄 모두 `l_orderkey`가 1이에요. 그래서 `l_orderkey`만으로는 행 하나를 가리킬 수 없습니다. "주문 1번의 3번째 줄"처럼 `l_linenumber`까지 함께 말해야 하나로 정해져요.

`partsupp`도 같습니다. 한 행이 "공급사 하나와 부품 하나의 쌍"이라서, 부품 번호와 공급사 번호가 함께 기본 키예요.

이처럼 **기본 키를 보면 한 행이 무엇인지 알 수 있습니다.** 처음 보는 테이블에서는 기본 키부터 확인하세요.

### 풀이 2 — 고객 7번의 주문 수

19건입니다.

| o_orderkey | o_orderdate | o_totalprice |
| ---: | --- | ---: |
| 2958117 | 1993-02-01 | 84395.76 |
| 835173 | 1993-08-18 | 166929.49 |
| 1991461 | 1993-08-20 | 265741.02 |
| 2073893 | 1993-11-20 | 163140.19 |
| 2248546 | 1994-03-15 | 168202.02 |
| 2651266 | 1994-03-26 | 157534.73 |
| 1953381 | 1994-06-17 | 108104.86 |
| 1718016 | 1994-08-30 | 140654.01 |
| 1406820 | 1996-02-24 | 184776.49 |
| 2420194 | 1996-04-17 | 100545.11 |
| 1967460 | 1996-08-11 | 44854.24 |
| 212870 | 1996-10-30 | 136431.94 |
| 2290245 | 1996-12-07 | 267042.44 |
| 1603585 | 1997-03-26 | 225413.99 |
| 306439 | 1997-05-17 | 261360.65 |
| 1932643 | 1997-06-01 | 318114.44 |
| 9154 | 1997-06-23 | 313438.53 |
| 869574 | 1998-01-21 | 66677.24 |
| 491620 | 1998-05-22 | 140466.22 |

평균으로 따지면 고객 한 명에 10건(750,000 ÷ 75,000)이지만, 고객마다 다릅니다. 주문이 한 건도 없는 고객도 있어요. 1-04에서 세어 봅니다.

### 풀이 3 — 같은 날짜 안의 순서

`ORDER BY o_orderdate, o_orderkey`처럼 기본 키를 뒤에 더합니다. 날짜가 같으면 주문 키로 순서를 정하라는 뜻이에요. 주문 키는 기본 키라 같은 값이 없으니, 순서가 하나로 정해집니다.

| o_orderkey | o_orderdate |
| ---: | --- |
| 3271 | 1992-01-01 |
| 5607 | 1992-01-01 |
| 20742 | 1992-01-01 |

검증 환경에서는 5절의 결과와 같은 세 건이 나왔습니다. 그렇다고 `o_orderkey`를 빼도 된다는 뜻은 아니에요. 이번에는 MySQL이 읽는 방식 때문에 우연히 주문 키 순으로 나왔을 뿐이고, 읽는 방식이 바뀌면 다른 세 건이 나올 수 있습니다. 결과가 하나로 정해지는 것은 `ORDER BY`에 적은 것뿐이에요.
