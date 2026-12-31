-- 1-05 아시아 지역 나라의 고객은 몇 명인가
SELECT COUNT(*)
  FROM customer
 WHERE c_nationkey IN (SELECT n_nationkey
                         FROM nation
                        WHERE n_regionkey = 2);
