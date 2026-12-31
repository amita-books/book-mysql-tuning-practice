-- 1-01 주문 1번의 주문 줄
SELECT l_orderkey, l_linenumber, l_partkey, l_quantity
  FROM lineitem
 WHERE l_orderkey = 1
 ORDER BY l_linenumber;
