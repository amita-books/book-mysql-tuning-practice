-- e1 고치기 전 — 검색 화면: 주문번호 123456(숫자로 받음), 고객 번호는 비움
SELECT o_orderkey, o_orderno, o_custkey, o_orderdate
  FROM orders
 WHERE o_orderno = IFNULL(123456, o_orderno)
   AND o_custkey = IFNULL(NULL, o_custkey);
