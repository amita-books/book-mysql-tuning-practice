-- 1-05 아시아 지역의 나라: 지역 번호를 쿼리로 찾아 쓰기
SELECT n_nationkey, n_name
  FROM nation
 WHERE n_regionkey = (SELECT r_regionkey FROM region WHERE r_name = 'ASIA')
 ORDER BY n_nationkey;
