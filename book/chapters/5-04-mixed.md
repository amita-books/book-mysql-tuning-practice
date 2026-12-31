# 5-04 5부 섞인 문제

5부의 패턴을 중심으로 앞 부의 패턴이 섞인 문제 네 개입니다. 네 문제 모두 결과는 맞게 나오는 쪽에 가깝지만, 한 문제는 채점기가 "다름"이라고 할 거예요. 요구를 잘 읽으세요.

푸는 순서는 4부와 같습니다. 결과 → 읽은 행 → 시간 순으로 보고, 읽은 행이 덜 세어질 수 있는 쿼리면 `analyze`로 확인합니다.

```console
docker compose exec mysql bash lab.sh check m5a work/m5a.sql
```

## 문제 m5a

> 공급자 123이 1998년 7월 이후 주문에 부품을 댄 적이 있으면 공급자 화면에 표시를 붙여 주세요.

`lineitem.l_suppkey`에는 인덱스가 없습니다.

```{.sql file="examples/lab/before/m5a.sql"}
-- m5a 고치기 전 — 공급자 123이 1998년 7월 이후 주문에 부품을 댄 적이 있는가
-- (앱은 count > 0 만 봄)
SELECT COUNT(*) > 0 AS has_row
  FROM lineitem l
  JOIN orders o ON o.o_orderkey = l.l_orderkey
 WHERE l.l_suppkey = 123
   AND o.o_orderdate >= '1998-07-01';
```

## 문제 m5b

> 상태 `P` 주문의 주문 키와 주문일을 주문일 · 주문 키 순으로 보여 주세요. 화면에는 이 두 열만 나옵니다.

`orders(o_orderstatus, o_orderdate)`에 `idx_orders_status_date`가 있습니다.

```{.sql file="examples/lab/before/m5b.sql"}
-- m5b 고치기 전 — 상태 P 주문의 주문 키와 주문일 목록 (화면은 두 열만 씀)
SELECT *
  FROM orders
 WHERE o_orderstatus = 'P'
 ORDER BY o_orderdate, o_orderkey;
```

## 문제 m5c

> 1998년 7월 이후 주문에서 수량 합계가 가장 큰 공급자 5곳을 주세요. 공급자 번호 · 이름 · 주소 · 전화번호와 수량 합계를 함께요.

```{.sql file="examples/lab/before/m5c.sql"}
-- m5c 고치기 전 — 1998년 7월 이후 수량 합계 상위 공급자 5곳 (공급자 정보 포함)
SELECT s.s_suppkey, s.s_name, s.s_address, s.s_phone,
       SUM(l.l_quantity) AS qty
  FROM supplier s
  JOIN lineitem l ON l.l_suppkey  = s.s_suppkey
  JOIN orders   o ON o.o_orderkey = l.l_orderkey
 WHERE o.o_orderdate >= '1998-07-01'
 GROUP BY s.s_suppkey, s.s_name, s.s_address, s.s_phone
 ORDER BY qty DESC, s.s_suppkey
 LIMIT 5;
```

## 문제 m5d

> 연도별 주문 수를 구하는 쿼리에서 1997년 한 줄만 꺼내 주세요.

```{.sql file="examples/lab/before/m5d.sql"}
-- m5d 고치기 전 — 연도별 주문 수에서 1997년만
SELECT YEAR(o_orderdate) AS yr, COUNT(*) AS orders_n
  FROM orders
 GROUP BY yr
HAVING yr = 1997;
```

## 할 수 있다

- [ ] 문제마다 5부의 어느 패턴(멈추기 · 열 줄이기 · 순서 · 먼저 묶기 · 조건 먼저)인지 이름을 붙일 수 있다.
- [ ] 읽은 행이 같은데 시간이 다른 쿼리를 보고, 그 차이가 어디서 오는지 계획으로 설명할 수 있다.

## 풀이 {.answers}

### 풀이 m5a — 있는지만 물을 때 (5-01 첫 기능)

```text
문제 m5a — 결과: 같음 (행 순서까지)
  내 쿼리 : 1행 · 37.00 ms · 읽은 행 51819
  답안    : 1행 · 18.47 ms · 읽은 행 25691
```

```{.sql file="examples/lab/answers/m5a.sql"}
-- m5a 답안 — 하나만 찾으면 멈추는 EXISTS
SELECT EXISTS (SELECT 1
                 FROM lineitem l
                 JOIN orders o ON o.o_orderkey = l.l_orderkey
                WHERE l.l_suppkey = 123
                  AND o.o_orderdate >= '1998-07-01') AS has_row;
```

두 쿼리 모두 1998년 7월 이후 주문을 날짜 인덱스로 읽고, 주문마다 주문 줄에서 공급자 123을 찾습니다. 흔한 쿼리는 주문 10,315건을 끝까지 봤고, 답안은 `analyze`로 보면 **5,111번째 주문**에서 공급자 123의 줄을 찾고 멈췄어요. 그래서 시간이 절반입니다.

5-01의 담당자 문제는 40배 차이였는데 여기는 2배예요. 맞는 행이 범위의 중간쯤에서 처음 나왔기 때문입니다. `EXISTS`가 얼마나 일찍 멈추는지는 데이터에 달려 있어요.

### 풀이 m5b — 필요한 열만 (5-01 둘째 기능)

```text
문제 m5b — 결과: 다름 — 결과가 틀렸습니다
  내 쿼리 : 19336행 · 55.26 ms · 읽은 행 19336
  답안    : 19336행 · 8.19 ms · 읽은 행 19336
```

"다름"은 열 수 때문입니다. 요구는 두 열이에요.

```{.sql file="examples/lab/answers/m5b.sql"}
-- m5b 답안 — idx_orders_status_date에 다 들어 있는 열만 읽습니다
SELECT o_orderkey, o_orderdate
  FROM orders
 WHERE o_orderstatus = 'P'
 ORDER BY o_orderdate, o_orderkey;
```

| | type / key | Extra | 시간(두 번 잼) |
| --- | --- | --- | ---: |
| 고치기 전 | `ref` / `idx_orders_status_date` | Using index condition | 53.69 ~ 55.26 ms |
| 고친 후 | `ref` / `idx_orders_status_date` | Using where; Using index | 8.05 ~ 8.19 ms |

**읽은 행은 19,336으로 같은데 시간이 7배 다릅니다.** 두 쿼리 모두 같은 인덱스에서 `P` 항목 19,336개를 읽어요. 다른 것은 흔한 쿼리가 항목마다 테이블 본체에 다녀와 나머지 열을 가져온다는 점입니다(1-06 5절). 채점기의 "읽은 행"은 인덱스에서 읽은 항목과 본체에서 가져온 행을 따로 세지 않아서, 이 차이가 읽은 행에 드러나지 않아요. 계획의 `Using index`가 있고 없음이 단서입니다.

### 풀이 m5c — 먼저 묶고 잇기 (5-03 첫 보고서)

```text
문제 m5c — 결과: 같음 (행 순서까지)
  내 쿼리 : 5행 · 153.36 ms · 읽은 행 93328
  답안    : 5행 · 56.64 ms · 읽은 행 15
```

답안의 읽은 행 15는 덜 셈입니다. 다시 재니 흔한 쿼리 153.58 ms, 답안 57.58 ms였어요.

```{.sql file="examples/lab/answers/m5c.sql"}
-- m5c 답안 — 공급자 번호로 먼저 묶어 5곳을 고른 뒤 정보를 붙입니다
SELECT s.s_suppkey, s.s_name, s.s_address, s.s_phone, t.qty
  FROM (SELECT l.l_suppkey, SUM(l.l_quantity) AS qty
          FROM lineitem l
          JOIN orders o ON o.o_orderkey = l.l_orderkey
         WHERE o.o_orderdate >= '1998-07-01'
         GROUP BY l.l_suppkey
         ORDER BY qty DESC, l.l_suppkey
         LIMIT 5) t
  JOIN supplier s ON s.s_suppkey = t.l_suppkey
 ORDER BY t.qty DESC, s.s_suppkey;
```

흔한 쿼리는 주문 줄 4만여 개마다 공급자를 찾아가고, 공급자의 긴 열(주소 · 전화)까지 묶음 열쇠로 써서 묶었습니다. 답안은 공급자 번호 하나로 묶어 5곳을 고른 뒤 다섯 번만 찾아가요. 5-03의 큰손 10명과 같은 모양입니다.

| s_suppkey | s_name | qty |
| ---: | --- | ---: |
| 3707 | Supplier#000003707 | 556.00 |
| 1532 | Supplier#000001532 | 547.00 |
| 772 | Supplier#000000772 | 546.00 |
| 1927 | Supplier#000001927 | 533.00 |
| 551 | Supplier#000000551 | 526.00 |

(주소와 전화번호는 폭 때문에 뺐습니다.)

### 풀이 m5d — 조건은 묶기 전에 (5-03 둘째 보고서, 3-01)

```text
문제 m5d — 결과: 같음 (행 순서까지)
  내 쿼리 : 1행 · 235.32 ms · 읽은 행 750000
  답안    : 1행 · 47.02 ms · 읽은 행 113451
```

```{.sql file="examples/lab/answers/m5d.sql"}
-- m5d 답안 — 묶기 전에, 가공하지 않은 날짜 범위로 거릅니다
SELECT YEAR(o_orderdate) AS yr, COUNT(*) AS orders_n
  FROM orders
 WHERE o_orderdate >= '1997-01-01'
   AND o_orderdate <  '1998-01-01'
 GROUP BY yr;
```

`HAVING yr = 1997`은 묶은 **뒤에** 거르는 조건입니다. 흔한 쿼리는 날짜 인덱스 75만 항목을 다 읽어 일곱 해로 묶은 다음 한 해만 남겼어요(`type: index`). 5-03 둘째 보고서의 파생 테이블이 `HAVING`으로 바뀌었을 뿐 같은 모양입니다. 조건을 `WHERE`의 날짜 범위로 옮기면 1997년 주문 113,451건만 읽어요. `YEAR(o_orderdate) = 1997`을 `WHERE`에 쓰면 3-01의 문제로 돌아가니, 범위로 씁니다.
