-- 3-01 더 해 보기: 전화번호 앞 두 글자를 잘라 비교
SELECT COUNT(*)
  FROM customer
 WHERE LEFT(c_phone, 2) = '25';
