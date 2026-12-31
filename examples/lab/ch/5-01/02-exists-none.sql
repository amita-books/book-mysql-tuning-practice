-- 5-01 맞는 행이 없을 때: EXISTS
SELECT EXISTS (SELECT 1 FROM orders
                WHERE o_clerk = 'Clerk#000009999'
                  AND o_orderdate >= '1997-01-01') AS has_row;
