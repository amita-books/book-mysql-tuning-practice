-- b6 — 1부 확인 문제 6
-- 요구: 1996년 3월 주문 중 금액이 가장 큰 세 건을 고객 이름과 함께 보여 주세요.
--       주문 키 · 주문일 · 금액 · 고객 이름.
--       비회원 주문도 넣습니다(이름은 비움).
SELECT o.o_orderkey, o.o_orderdate, o.o_totalprice, c.c_name
  FROM orders o
  LEFT JOIN customer c ON c.c_custkey = o.o_custkey
 WHERE o.o_orderdate >= '1996-03-01' AND o.o_orderdate < '1996-04-01'
 ORDER BY o.o_totalprice DESC, o.o_orderkey
 LIMIT 3;
