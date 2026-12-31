-- 3-03 OR의 두 조건이 한 테이블에 있을 때
SELECT o_orderkey, o_orderno, o_orderdate
  FROM orders
 WHERE o_custkey = 17081
    OR o_orderno = '0001234567'
 ORDER BY o_orderkey;
