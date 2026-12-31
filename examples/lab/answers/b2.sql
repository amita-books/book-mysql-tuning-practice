-- b2 — 1부 확인 문제 2
-- 요구: 고객이 가장 많은 나라 세 곳의 이름과 고객 수를 보여 주세요.
--       고객 수가 같으면 나라 이름 순입니다.
SELECT n.n_name, COUNT(*) AS customers_n
  FROM customer c
  JOIN nation n ON n.n_nationkey = c.c_nationkey
 GROUP BY n.n_name
 ORDER BY customers_n DESC, n.n_name
 LIMIT 3;
