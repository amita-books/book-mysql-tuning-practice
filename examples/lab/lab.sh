#!/usr/bin/env bash
# MySQL 컨테이너 안에서 돕니다:  docker compose exec mysql bash lab.sh <명령>
#
#   load [SF]             테이블 만들기 → 데이터 넣기 → 손보기(03_fix.sql) → 행 수
#   counts                테이블별 행 수
#   q "SQL"               SQL 한 줄 실행
#   file 파일.sql         파일 하나 실행 (예: file ch/1-00/01-count-orders.sql)
#   explain 파일.sql      실행 계획 보기 (EXPLAIN)
#   analyze 파일.sql      실제로 돌리며 계획 보기 (EXPLAIN ANALYZE)
#   measure 파일.sql      결과 행 수 · 시간 · 읽은 행 재기 (예: measure ch/1-06/01-by-pk.sql)
#   check 번호 파일.sql   내 쿼리를 답안과 맞춰 보기 (예: check 01 work/my01.sql)
set -euo pipefail
cd "$(dirname "$0")"
SF_DEFAULT=0.5

mysqlx() { MYSQL_PWD=practice mysql -uroot tpch "$@"; }

counts() {
  mysqlx -t -e "
    SELECT 'region' t, COUNT(*) n FROM region UNION ALL
    SELECT 'nation', COUNT(*) FROM nation UNION ALL
    SELECT 'supplier', COUNT(*) FROM supplier UNION ALL
    SELECT 'customer', COUNT(*) FROM customer UNION ALL
    SELECT 'part', COUNT(*) FROM part UNION ALL
    SELECT 'partsupp', COUNT(*) FROM partsupp UNION ALL
    SELECT 'orders', COUNT(*) FROM orders UNION ALL
    SELECT 'lineitem', COUNT(*) FROM lineitem UNION ALL
    SELECT 'legacy_stock', COUNT(*) FROM legacy_stock"
}

# Windows 편집기로 저장한 파일의 줄 끝(CRLF)에서 CR을 뗍니다.
nocr() { tr -d '\r' < "$1"; }
# 주석 줄을 빼고 한 문장으로(끝의 ; 는 뗌)
one() { nocr "$1" | grep -v '^[[:space:]]*--' | tr '\n' ' ' \
          | sed 's/;[[:space:]]*$//'; }

cmd="${1:-}"; shift || true
case "$cmd" in
  load)
    sf="${1:-$SF_DEFAULT}"
    [ -f "data/sf$sf/lineitem.tbl" ] || {
      echo "데이터가 없습니다. 먼저: docker compose run --rm gen" >&2; exit 1; }
    SECONDS=0
    echo "[1/3] 테이블 만들기"; mysqlx < sql/01_schema.sql
    echo "[2/3] 데이터 넣기 (SF $sf)"
    sed "s|__DIR__|/lab/data/sf$sf|" sql/02_load.sql | mysqlx --local-infile=1
    echo "      ${SECONDS}초"; SECONDS=0
    echo "[3/3] 손보기 (03_fix.sql)"; mysqlx < sql/03_fix.sql >/dev/null
    echo "      ${SECONDS}초"
    counts ;;
  counts) counts ;;
  q)      mysqlx -t -e "$1" ;;
  file)   nocr "$1" | mysqlx -t ;;
  explain) echo "EXPLAIN $(one "$1");" | mysqlx -t
    # 인덱스를 못 쓰게 된 까닭 같은 경고가 있으면 함께 보여 줍니다 (3-02)
    printf 'EXPLAIN %s;\nSHOW WARNINGS;\n' "$(one "$1")" | mysqlx -N -B \
      | awk -F'\t' '$1=="Warning" { print "경고 " $2 ": " $3 }' ;;
  analyze) echo "EXPLAIN ANALYZE $(one "$1");" | mysqlx -N -B -r ;;
  measure) bash check.sh --measure "$1" ;;
  check)  bash check.sh "$@" ;;
  *) sed -n '2,10p' "$0"; exit 1 ;;
esac
