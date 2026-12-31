-- 1-05 두 결과를 이어 붙이기: UNION ALL
SELECT c_custkey FROM customer WHERE c_custkey <= 3
UNION ALL
SELECT c_custkey FROM customer WHERE c_custkey >= 2 AND c_custkey <= 4;
