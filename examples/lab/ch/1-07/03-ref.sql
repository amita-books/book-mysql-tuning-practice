-- 1-07 같은 값이 여럿일 수 있는 인덱스로 찾기
SELECT o_orderkey, o_orderdate
  FROM orders
 WHERE o_custkey = 7;
