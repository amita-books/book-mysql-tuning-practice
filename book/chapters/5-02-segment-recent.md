# 5-02 그 업종 고객의 최근 주문 20건

이 장은 쿼리보다 계획을 먼저 봅니다. 실무에서 느린 쿼리를 받으면 계획을 같이 받는 경우가 많고, 계획만 보고도 어디가 문제인지 짐작할 수 있어야 하니까요.

## 요구

> 자동차(`AUTOMOBILE`) 업종 고객의 주문을 최근 것부터 20건 보여 주세요. 같은 날이면 주문 키가 큰 것이 먼저입니다.

쓸 수 있는 것: `orders.o_orderdate`에 `idx_orders_date`, `orders(o_custkey, o_orderdate)`에 `idx_orders_cust_date`. `c_mktsegment`에는 인덱스가 없어요. 다섯 업종의 고객 수는 각각 1만 5천 명 안팎으로 비슷합니다(자동차 14,881명).

## 1. 계획 먼저 읽기

흔한 쿼리의 계획입니다.

| table | type | key | ref | rows | filtered | Extra |
| --- | --- | --- | --- | ---: | ---: | --- |
| c | ALL | NULL | NULL | 73897 | 10.00 | Using where; Using temporary; Using filesort |
| o | ref | idx_orders_cust_date | tpch.c.c_custkey | 15 | 100.00 | NULL |

::: predict
1. 어느 테이블을 먼저 읽나요? 그 테이블을 어떻게 읽나요? ______
2. `Using temporary; Using filesort`는 무엇을 정렬한다는 뜻일까요? 몇 행쯤을 정렬할까요? ______
3. 결과는 20행입니다. `LIMIT 20`은 이 계획의 어느 단계에서 일을 줄여 줄까요? ______
:::

이 세 질문의 답을 적은 뒤에 다음 쪽으로 넘어가세요.

## 2. 흔한 쿼리 {.newpage}

```{.sql file="examples/lab/before/12.sql"}
-- 12 고치기 전 — 자동차(AUTOMOBILE) 업종 고객의 최근 주문 20건
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_custkey, c.c_name
  FROM customer c
  JOIN orders o ON o.o_custkey = c.c_custkey
 WHERE c.c_mktsegment = 'AUTOMOBILE'
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
```

## 3. 돌려 보고 계획 확인하기

```console
docker compose exec mysql bash lab.sh check 12 before/12.sql
docker compose exec mysql bash lab.sh analyze before/12.sql
```

`analyze`의 줄마다 `rows=`를 보고, 1에서 적은 답과 맞춰 보세요. 결과는 **풀이 1**에 있습니다.

## 4. 고쳐 보기

계획에서 찾은 문제를 없애려면 어느 테이블을 먼저 읽어야 할까요? `work/my12.sql`에 써서 채점합니다.

```console
docker compose exec mysql bash lab.sh check 12 work/my12.sql
```

답안은 **풀이 2**에 있습니다. 답안을 본 뒤에는 고객 조건이 **드물 때**도 재 보세요.

```console
docker compose exec mysql bash lab.sh measure ch/5-02/01-rare-default.sql
docker compose exec mysql bash lab.sh measure ch/5-02/02-rare-straight.sql
docker compose exec mysql bash lab.sh measure ch/5-02/03-very-rare-straight.sql
docker compose exec mysql bash lab.sh measure ch/5-02/04-very-rare-default.sql
```

결과는 **풀이 3**에 있습니다.

## 할 수 있다

- [ ] 계획에서 먼저 읽는 테이블과 정렬이 일어나는 곳을 짚을 수 있다.
- [ ] `ORDER BY … LIMIT`이 조인 결과를 다 만든 뒤에 일하는지, 읽으면서 멈추게 하는지 `analyze`로 구분할 수 있다.
- [ ] `STRAIGHT_JOIN`으로 테이블 읽는 순서를 정할 수 있다.
- [ ] 순서를 고정하면 조건이 드물 때 크게 느려질 수 있다는 것을 재서 보일 수 있다.

## 풀이 {.answers}

### 풀이 1 — 계획 읽기의 답과 실제

```text
문제 12 — 결과: 같음 (행 순서까지)
  내 쿼리 : 20행 · 364.54 ms · 읽은 행 219133
  답안    : 20행 · 0.68 ms · 읽은 행 175
```

```text
-> Limit: 20 row(s)  (actual … rows=20 loops=1)
    -> Sort: o.o_orderdate DESC, o.o_orderkey DESC, limit input to 20 row(s)
         per chunk  (actual … rows=20 loops=1)
        -> Stream results  (actual … rows=144113 loops=1)
            -> Nested loop inner join  (actual … rows=144113 loops=1)
                -> Filter: (c.c_mktsegment = 'AUTOMOBILE')
                     (actual … rows=14881)
                    -> Table scan on c  (actual … rows=75000 loops=1)
                -> Index lookup on o using idx_orders_cust_date
                     (o_custkey=c.c_custkey)  (actual … rows=9.68 loops=14881)
```

(줄였습니다. 시간과 비용 값은 빼고 행 수만 남겼어요.)

1. **고객부터 읽습니다.** 고객 75,000명을 다 읽어(`Table scan on c`) 자동차 업종 14,881명을 남겨요. 업종에 인덱스가 없으니 다 읽을 수밖에 없습니다.
2. **조인 결과 전체를 정렬합니다.** 자동차 고객마다 주문을 찾아(평균 9.68건) 이은 행이 **144,113행**이고, 그것을 주문일 순으로 정렬했어요. 계획의 `Using temporary; Using filesort`가 이 정렬입니다. 첫 줄 `c`에 붙어 있지만, 조인을 다 한 뒤의 일이에요.
3. **`LIMIT 20`은 맨 끝에서만 일을 줄입니다.** 정렬할 때 위의 20행만 남기면 된다는 것(`limit input to 20 row(s)`)만 알려 줘요. 14만 행을 만드는 일은 그대로입니다.

### 풀이 2 — 답안

```{.sql file="examples/lab/answers/12.sql"}
-- 12 답안 — 정렬 열이 있는 orders 부터 읽게 합니다 (STRAIGHT_JOIN)
-- 이유: 고객 업종에 인덱스가 없고 자동차 업종이 20%라,
--       최근 주문부터 보면 금방 20건이 찹니다
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_custkey, c.c_name
  FROM orders o
  STRAIGHT_JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_mktsegment = 'AUTOMOBILE'
 ORDER BY o.o_orderdate DESC, o.o_orderkey DESC
 LIMIT 20;
```

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| o | index | idx_orders_date | 199 | Using where; Backward index scan |
| c | eq_ref | PRIMARY | 1 | Using where |

| | 시간(두 번 잼) | 읽은 행 |
| --- | ---: | ---: |
| 고치기 전 | 363.60 ~ 364.54 ms | 219,133 |
| 고친 후 | 0.68 ~ 0.73 ms | 175 |

**이 패턴의 이름: 정렬 열이 있는 테이블부터 읽어 `LIMIT`에서 멈추기.**

`STRAIGHT_JOIN`은 "왼쪽 테이블을 먼저 읽어라"라는 뜻의 조인입니다. 이제 MySQL은 주문을 날짜 인덱스로 최근부터 거꾸로 읽고, 주문마다 고객을 기본 키로 찾아 업종을 봐요. 자동차 업종이 20%쯤 되니, 주문 89건(비회원 주문 3건 포함)을 읽은 곳에서 20건이 찼습니다. 정렬은 없어요. 인덱스가 이미 그 순서니까요.

MySQL은 왜 스스로 이 순서를 고르지 않았을까요? 계획을 짤 때 "자동차 업종 고객의 주문이 최근 주문 사이에 얼마나 자주 섞여 있는지"를 알 수 없어서입니다. 업종에 인덱스도 통계도 없으니 `filtered`를 10%로 짐작했고(실제는 20%), 그 짐작으로는 고객부터 읽는 쪽이 싸 보였어요.

### 풀이 3 — 고객 조건이 드물 때

| 고객 조건 | 맡김(고객부터) | `STRAIGHT_JOIN`(주문부터) |
| --- | --- | --- |
| 자동차 업종(약 20%) | 363.60 ms · 219,133행 | **0.68 ms** · 175행 |
| 나라 7의 자동차 업종(약 0.8%) | 40.13 ms · 81,150행 | **11.09 ms** · 5,848행 |
| 고객 한 명(이름 `Customer#000000007`, 주문 19건) | **34.15 ms** · 75,038행 | 2715.22 ms · 1,477,828행 |

(두 번씩 재서 낮은 쪽을 실었습니다. 파일은 `ch/5-02/`에 있어요.)

셋째 줄은 업종 조건에 `c.c_name = 'Customer#000000007'`을 더해 고객을 한 명으로 줄인 쿼리입니다(`03-very-rare-straight.sql` · `04-very-rare-default.sql`). 고객 번호가 아니라 **이름**으로 고른 것이라, 고객 번호로 주문을 바로 찾을 수는 없어요.

조건이 드물어질수록 `STRAIGHT_JOIN`의 이득이 줄다가, 고객이 한 명이 되자 **80배 느려졌습니다.** 이 고객의 주문은 19건뿐이라 20건을 채우지 못하고, 75만 건의 주문을 최근부터 끝까지 다 읽었어요. 읽은 행 1,477,828은 그 주문 750,000행에, 비회원이 아닌 주문 727,828건마다 고객을 기본 키로 한 번씩 찾은 727,828행을 더한 수입니다(`analyze`의 `loops=727828`). MySQL에 맡긴 쿼리는 고객 75,000행을 다 읽어 이름이 맞는 한 명을 찾고, 그 고객의 주문 19건을 `idx_orders_cust_date`로 찾아서 끝났습니다(읽은 행 75,038).

**주의할 것.** `STRAIGHT_JOIN`은 조건과 데이터가 어떻든 순서를 고정합니다. 이 장의 요구처럼 "업종 하나"로 늘 20% 안팎이 걸리는 화면에만 씁니다. 검색 조건이 바뀌는 화면에 쓰면 어떤 검색에서는 크게 느려져요. 그런 화면이라면 3-04의 동적 SQL처럼, 조건에 따라 다른 쿼리를 보내는 편이 낫습니다. 쓸 때는 답안처럼 **왜 이 순서인지 주석으로 남깁니다.**
