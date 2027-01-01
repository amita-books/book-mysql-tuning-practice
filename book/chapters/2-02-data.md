# 2-02 연습용으로 손본 데이터

TPC-H는 깔끔하게 만든 데이터라, 실무 DB에 흔한 모양 몇 가지가 없습니다. 숫자만 든 글자 열, 비어 있는 외래 키, 문자셋이 다른 예전 테이블 같은 것이요. 3부 · 4부의 패턴은 이런 모양에서 생기니, 넣은 뒤에 여섯 가지를 손봤습니다(`sql/03_fix.sql`). 이 장은 그 목록이에요.

## 1. 손본 것 여섯 가지

| 번호 | 무엇을 | 왜 | 처음 쓰는 곳 |
| --- | --- | --- | --- |
| ① | `orders.o_orderno` 열을 더함. `VARCHAR(12)`, 주문 키를 10자리로 채운 글자(`0001234567`). 유일 키 `uk_orders_no` | 실무의 주문번호 · 사번 · 우편번호처럼 숫자만 든 글자 열 | 3부 |
| ② | 주문의 약 3%의 `o_custkey`를 비움 | 비회원 주문. 비어 있을 수 있는 외래 키 | 1-02 |
| ③ | `customer.c_email` 열을 더함. 유일 키 `uk_customer_email` | 이메일로 고객을 찾는 화면 | 3부 |
| ④ | `part.p_code` 열을 더함(`P0000001` 모양). 유일 키 `uk_part_code` | 예전 시스템과 맞춰 보는 키 | 3부 |
| ⑤ | `legacy_stock` 테이블을 만듦. 문자셋 `utf8mb3`(나머지는 `utf8mb4`). 부품 10개 중 6개만 재고 행 | 예전 시스템에서 넘어온 테이블 | 1-04 |
| ⑥ | 보조 인덱스 6개를 만듦(아래 표의 7줄 중 `idx_stock_code`는 ⑤에서 테이블과 함께 만듦) | TPC-H 원본에는 기본 키만 있음. 실무 DB처럼 인덱스를 둠. 기본 키가 아닌 인덱스를 **보조 인덱스**라고 함 | 1-06 |

②는 매번 같은 주문이 비도록, 주문 키로 계산한 값(`CRC32`)으로 골랐습니다. 데이터를 다시 넣어도 같은 22,172건이 비어요.

## 2. 인덱스 목록

| 테이블 | 인덱스 | 열 |
| --- | --- | --- |
| `orders` | `idx_orders_cust_date` | `o_custkey, o_orderdate` |
| `orders` | `idx_orders_date` | `o_orderdate` |
| `orders` | `idx_orders_status_date` | `o_orderstatus, o_orderdate` |
| `lineitem` | `idx_lineitem_part` | `l_partkey` |
| `customer` | `idx_customer_phone` | `c_phone` |
| `part` | `idx_part_brand` | `p_brand` |
| `legacy_stock` | `idx_stock_code` | `ls_p_code` |

유일 키 세 개(①③④)와 기본 키도 인덱스입니다. 유일 키로 만든 인덱스를 **유니크 인덱스**라고도 불러요(`UNIQUE KEY`). 3부에서는 이 이름으로 나옵니다. 3부부터 문제마다 "쓸 수 있는 인덱스"를 알려 주지만, 이 표를 펴 두고 풀어도 좋아요.

**인덱스를 새로 만들지 않습니다.** 이 책의 전제는 "인덱스를 만들 권한이 없어도 쿼리만 고쳐서 줄인다"예요. 인덱스를 제안하는 법은 6부에서 봅니다.

## 3. 문자셋이 다른 테이블

⑤의 `legacy_stock`만 문자셋이 다릅니다. **문자셋**은 글자를 바이트로 저장하는 규칙이고, **콜레이션**(collation)은 글자를 비교하고 정렬하는 규칙이에요.

```{.sql file="examples/lab/ch/2-02/01-collations.sql"}
-- 2-02 테이블마다 콜레이션
SELECT table_name, table_collation
  FROM information_schema.tables
 WHERE table_schema = 'tpch'
 ORDER BY table_name;
```

| TABLE_NAME | TABLE_COLLATION |
| --- | --- |
| customer | utf8mb4_0900_ai_ci |
| legacy_stock | utf8mb3_general_ci |
| lineitem | utf8mb4_0900_ai_ci |
| nation | utf8mb4_0900_ai_ci |
| orders | utf8mb4_0900_ai_ci |
| part | utf8mb4_0900_ai_ci |
| partsupp | utf8mb4_0900_ai_ci |
| region | utf8mb4_0900_ai_ci |
| supplier | utf8mb4_0900_ai_ci |

`utf8mb3`는 MySQL 5.x 시절의 기본값에 가까운 예전 방식이고, `utf8mb4`는 MySQL 8의 기본값입니다. 오래된 DB를 옮겨 오면 이렇게 섞여 있는 일이 흔해요. 섞여 있으면 무슨 일이 생기는지는 3부에서 봅니다.

## 4. 재고 테이블의 행 수

::: predict
부품은 100,000개이고, ⑤는 "부품 10개 중 6개만 재고 행이 있다", 부품마다 재고 행은 하나입니다. `legacy_stock`은 몇 행일까요? 그리고 재고 행이 없는 부품은 몇 개일까요?

`legacy_stock` ______ 행, 재고 없는 부품 ______ 개
:::

1-00에서 넣은 뒤 본 행 수 표를 다시 보거나, 직접 세어 보세요. 답은 풀이 1에 있습니다.

## 할 수 있다

- [ ] 손본 것 여섯 가지가 각각 실무의 어떤 모양을 흉내 낸 것인지 말할 수 있다.
- [ ] 이 데이터의 보조 인덱스를 찾아볼 수 있다.
- [ ] 문자셋과 콜레이션이 무엇인지, 어느 테이블이 다른지 안다.

## 풀이 {.answers}

### 풀이 1 — 재고 테이블의 행 수

`legacy_stock`은 **60,000행**, 재고가 없는 부품은 **40,000개**입니다.

```{.sql file="examples/lab/ch/2-02/02-no-stock.sql"}
-- 2-02 재고 행이 없는 부품은 몇 개인가
SELECT COUNT(*)
  FROM part p
  LEFT JOIN legacy_stock s ON s.ls_p_code = p.p_code
 WHERE s.ls_id IS NULL;
```

| COUNT(*) |
| ---: |
| 40000 |

1-04에서 배운 "`LEFT JOIN` + 오른쪽 기본 키 `IS NULL`"로 짝이 없는 부품을 셌어요. 오른쪽 `legacy_stock`의 기본 키는 `ls_id`입니다.

`lab.sh explain`으로 계획을 보면 한 가지가 눈에 띕니다(칸 일부만 실었습니다).

| table | type | key | rows | Extra |
| --- | --- | --- | ---: | --- |
| p | index | uk_part_code | 99122 | Using index |
| s | index | idx_stock_code | 60282 | Using where; Not exists; Using index; Using join buffer (hash join) |

`Not exists`는 짝을 하나 찾으면 그 부품은 더 찾지 않는다는 표시(4-01)이고, `Using join buffer (hash join)`은 **해시 조인**을 썼다는 뜻입니다. 해시 조인은 한쪽(여기서는 재고)을 한 번 다 읽어 메모리에 찾기 쉬운 표로 만들어 두고, 다른 쪽 행마다 그 표에서 짝을 찾는 조인 방식이에요. 1-07의 중첩 루프 조인처럼 행마다 인덱스로 찾아가지 않습니다.

두 줄 모두 `type: index`, 곧 인덱스 전체를 처음부터 끝까지 읽습니다. 1-07 5절의 조인처럼 부품마다 재고 인덱스에서 짝을 하나씩 찾는(`ref`) 계획이 아니에요. `ls_p_code`에 인덱스가 있는데도 왜 그렇게 찾지 않는지는 3부의 한 장에서 밝힙니다. 검증 환경에서 이 쿼리는 읽은 행 160,000 · 114 ms였어요.
