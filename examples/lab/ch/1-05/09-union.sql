-- 1-05 두 결과를 이어 붙이고 겹치는 행은 하나로: UNION
SELECT c_custkey FROM customer WHERE c_custkey <= 3
UNION
SELECT c_custkey FROM customer WHERE c_custkey >= 2 AND c_custkey <= 4;
