# 3-05 3부 섞인 문제

3부에서 푼 다섯 문제와 닮은 문제 네 개입니다. 이번에는 어느 장의 문제와 닮았는지 밝히지 않고, 힌트도 없어요. 문제마다 흔한 쿼리가 주어집니다. 고칠 곳을 찾아 `work/` 아래에 고친 쿼리를 쓰고 채점기로 확인하세요.

```console
docker compose exec mysql bash lab.sh check m3a work/m3a.sql
```

푸는 순서는 같습니다. 결과와 읽은 행을 예측하고, `check`와 `explain`으로 보고, 고칩니다. `explain`의 경고도 꼭 읽어 보세요. 풀이는 장 끝에 있습니다.

## 문제 m3a

> 1995년 6월에 들어온 주문을 상태별로 세어 주세요.

```{.sql file="examples/lab/before/m3a.sql"}
-- m3a 고치기 전 — 1995년 6월 주문의 상태별 건수
SELECT o_orderstatus, COUNT(*) AS orders_n
  FROM orders
 WHERE o_orderdate LIKE '1995-06-%'
 GROUP BY o_orderstatus
 ORDER BY o_orderstatus;
```

## 문제 m3b

> 주문 1234567에 든 부품들의 예전 시스템 재고를 줄 번호 순으로 보여 주세요.

```{.sql file="examples/lab/before/m3b.sql"}
-- m3b 고치기 전 — 주문 1234567에 든 부품의 예전 시스템 재고
SELECT l.l_linenumber, p.p_code, s.ls_warehouse, s.ls_qty
  FROM lineitem l
  JOIN part p         ON p.p_partkey  = l.l_partkey
  JOIN legacy_stock s ON s.ls_p_code  = p.p_code
 WHERE l.l_orderkey = 1234567
 ORDER BY l.l_linenumber;
```

## 문제 m3c

> 상담원이 검색창에 전화번호 `25-989-741-2988`과 주문번호 `0000000007`을 넣었습니다. 전화번호가 같은 고객의 주문과 주문번호가 같은 주문을 주문 키 순으로 보여 주세요.

```{.sql file="examples/lab/before/m3c.sql"}
-- m3c 고치기 전 — 전화번호나 주문번호로 주문 찾기
SELECT o.o_orderkey, o.o_orderno, c.c_phone, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_phone = '25-989-741-2988'
    OR o.o_orderno = '0000000007'
 ORDER BY o.o_orderkey;
```

## 문제 m3d

> 주문 검색 화면에서 상태 칸에 `P`를 넣고, 고객 번호 칸은 비우고, 시작일에 1995-01-01을 넣었습니다. 최근 주문부터 20건 보여 주세요.

```{.sql file="examples/lab/before/m3d.sql"}
-- m3d 고치기 전 — 검색 화면: 상태 P, 고객 번호는 비움, 1995년부터, 최근 20건
SELECT o_orderkey, o_custkey, o_orderstatus, o_orderdate
  FROM orders
 WHERE o_orderstatus = COALESCE('P', o_orderstatus)
   AND o_custkey     = COALESCE(NULL, o_custkey)
   AND o_orderdate  >= '1995-01-01'
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 20;
```

## 할 수 있다

- [ ] 장 이름 없이도, 계획과 경고를 보고 3부의 어느 패턴인지 알아볼 수 있다.
- [ ] 네 문제를 모두 결과 "같음"으로, 읽은 행을 답안 수준으로 줄여 고칠 수 있다.

## 풀이 {.answers}

### 풀이 m3a — 날짜를 글자처럼 비교함 (3-01, 3-02)

```text
문제 m3a — 결과: 같음 (행 순서까지)
  내 쿼리 : 3행 · 240.02 ms · 읽은 행 750000
  답안    : 3행 · 19.64 ms · 읽은 행 9393
```

| | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| 고치기 전 | index | idx_orders_status_date | 743102 | Using where; Using index |
| 고친 후 | range | idx_orders_date | 9390 | Using index condition; Using temporary; Using filesort |

`LIKE`는 글자를 비교하는 연산자라, MySQL은 날짜 `o_orderdate`를 글자로 바꿔 비교합니다. 3-02의 숨은 변환이 함수 없이 일어났고, 결과는 3-01처럼 인덱스로 자리를 찾지 못해요. 계획의 `type: index`는 3-01 더 해 보기에서 본 것과 같습니다. 필요한 열(`o_orderstatus`, `o_orderdate`)이 `idx_orders_status_date`에 다 있으니 그 인덱스를 처음부터 끝까지 읽은 것이에요.

```{.sql file="examples/lab/answers/m3a.sql"}
-- m3a 답안 — 날짜 열을 글자로 바꾸지 않고 범위로 씁니다
SELECT o_orderstatus, COUNT(*) AS orders_n
  FROM orders
 WHERE o_orderdate >= '1995-06-01'
   AND o_orderdate <  '1995-07-01'
 GROUP BY o_orderstatus
 ORDER BY o_orderstatus;
```

| o_orderstatus | orders_n |
| --- | ---: |
| F | 61 |
| O | 8230 |
| P | 1099 |

### 풀이 m3b — 문자셋이 다른 열을 이음 (3-02 오후)

```text
문제 m3b — 결과: 같음 (행 순서까지)
  내 쿼리 : 3행 · 20.62 ms · 읽은 행 60015
  답안    : 3행 · 0.33 ms · 읽은 행 15
```

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| l | ref | PRIMARY | 6 | Using temporary; Using filesort |
| p | eq_ref | PRIMARY | 1 | NULL |
| s | ALL | NULL | 60282 | Using where; Using join buffer (hash join) |

```text
경고 1739: Cannot use ref access on index 'idx_stock_code' due to type
  or collation conversion on field 'ls_p_code'
```

(고치기 전의 계획입니다. 칸 일부만 싣고, 경고는 폭에 맞춰 줄을 나눴습니다.)

주문의 줄 6개와 부품 6개는 기본 키로 바로 찾았습니다. 그런데 마지막 `legacy_stock`에서 6만 행을 다 읽었어요. 3-02 오후와 같은 경고 1739입니다. 테이블이 셋이 되어도, 문자셋이 다른 두 열이 만나는 곳은 하나예요.

```{.sql file="examples/lab/answers/m3b.sql"}
-- m3b 답안 — 문자셋 변환을 part 쪽 값에 겁니다
SELECT l.l_linenumber, p.p_code, s.ls_warehouse, s.ls_qty
  FROM lineitem l
  JOIN part p         ON p.p_partkey  = l.l_partkey
  JOIN legacy_stock s ON s.ls_p_code  = CONVERT(p.p_code USING utf8mb3)
 WHERE l.l_orderkey = 1234567
 ORDER BY l.l_linenumber;
```

고친 후 `s`는 `ref` / `idx_stock_code`가 됩니다. 결과가 3행인 것은 주문의 부품 6개 중 3개만 재고 행이 있기 때문이에요(2-02, 부품 10개 중 6개만 재고 행). 고치기 전 시간은 20 ms로 짧은 편입니다. 6만 행을 해시로 한 번 맞추는 일이라서요. 그래도 주문 한 건을 볼 때마다 재고 테이블 전체를 읽으니, 재고가 늘면 그만큼 느려집니다.

### 풀이 m3c — 테이블이 다른 OR (3-03)

```text
문제 m3c — 결과: 같음 (행 순서까지)
  내 쿼리 : 9행 · 1397.58 ms · 읽은 행 1477828
  답안    : 9행 · 0.39 ms · 읽은 행 28
```

고치기 전의 계획은 3-03과 같습니다. 주문 전체를 기본 키 순으로 읽고(`o`, `index`), 주문마다 고객을 찾아가요. 전화번호 인덱스 `idx_customer_phone`은 `possible_keys`에만 있습니다.

```{.sql file="examples/lab/answers/m3c.sql"}
-- m3c 답안 — 갈래마다 자기 인덱스로 찾고 UNION으로 합칩니다
SELECT o.o_orderkey, o.o_orderno, c.c_phone, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE c.c_phone = '25-989-741-2988'
UNION
SELECT o.o_orderkey, o.o_orderno, c.c_phone, o.o_orderdate
  FROM orders o
  JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderno = '0000000007'
 ORDER BY o_orderkey;
```

첫 갈래는 `idx_customer_phone`으로 고객을, `idx_orders_cust_date`로 그 고객의 주문을 찾습니다. 둘째 갈래는 `uk_orders_no`로 주문 하나를 찾아요. 전화번호는 유니크가 아니라서 이론상 고객이 여럿 나올 수 있지만, 그래도 결과의 `o_orderkey`가 행을 가려 주니 `UNION`으로 합쳐도 서로 다른 주문이 지워지지 않습니다(3-03 풀이 4).

### 풀이 m3d — 빈 칸을 함수로 받음 (3-04)

```text
문제 m3d — 결과: 같음 (행 순서까지)
  내 쿼리 : 20행 · 679.98 ms · 읽은 행 357455
  답안    : 20행 · 4.17 ms · 읽은 행 20
```

| | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| 고치기 전 | range | idx_orders_date | 371551 | Using index condition; Using where; Backward index scan |
| 고친 후 | range | idx_orders_status_date | 36784 | Using index condition; Backward index scan |

`COALESCE`는 `IFNULL`과 같은 일을 하는 함수입니다(1-02 6절). 이름만 바뀌었을 뿐 3-04와 같은 모양이에요. 상태 열이 함수 안에 있어 `idx_orders_status_date`가 `possible_keys`에도 없고, 1995년 이후 주문을 최근부터 거꾸로 읽으며 상태 `P`를 찾다가 357,455행을 읽었습니다. `P` 상태 주문은 1995-02-17 ~ 1995-06-16에만 있어서, 1998년부터 거꾸로 읽으면 한참 뒤에야 나와요.

```{.sql file="examples/lab/answers/m3d.sql"}
-- m3d 답안 — 값이 들어온 조건만 넣습니다
SELECT o_orderkey, o_custkey, o_orderstatus, o_orderdate
  FROM orders
 WHERE o_orderstatus = 'P'
   AND o_orderdate  >= '1995-01-01'
 ORDER BY o_orderdate DESC, o_orderkey DESC
 LIMIT 20;
```

고친 후에는 (상태, 주문일) 인덱스에서 `P`의 가장 늦은 날부터 거꾸로 20행만 읽고 멈춥니다. 계획의 `rows` 36,784는 조건에 맞는 행 수를 짐작한 값이고, `LIMIT` 덕분에 실제로 읽은 행은 20이에요. 고객 칸이 비었을 때 비회원 주문이 빠지는 문제(3-04 풀이 5)도 함께 사라집니다.
