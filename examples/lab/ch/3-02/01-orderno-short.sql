-- 3-02 따옴표는 붙였지만 앞의 0을 빼먹은 경우
SELECT COUNT(*)
  FROM orders
 WHERE o_orderno = '123456';
