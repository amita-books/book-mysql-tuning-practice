-- b1 — 1부 확인 문제 1
-- 요구: 1998년에 들어온 비회원 주문은 몇 건인가요?
SELECT COUNT(*) AS guest_orders
  FROM orders
 WHERE o_custkey IS NULL
   AND o_orderdate >= '1998-01-01' AND o_orderdate < '1999-01-01';
