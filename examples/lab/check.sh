#!/usr/bin/env bash
# check.sh — 내가 쓴 쿼리를 답안과 맞춰 봅니다. MySQL 컨테이너 안에서 돕니다.
#   docker compose exec mysql bash lab.sh check 번호 내쿼리.sql
#   docker compose exec mysql bash lab.sh measure 쿼리.sql      (답안 없이 재기만)
#
# 보는 것 세 가지
#   1. 결과가 같은가   — 행 순서까지 같은지, 순서만 다른지
#   2. 시간            — 한 번 데워 둔 뒤 5번 재서 가운데 값(서버가 문장을 끝낼 때까지)
#   3. 읽은 행         — performance_schema 의 ROWS_EXAMINED (엔진이 살펴본 행 수의 근사치)
# 답안은 answers/번호.sql 에 있습니다. 먼저 스스로 풀고 나서 열어 보세요.
set -euo pipefail
cd "$(dirname "$0")"
RUNS=5

# 주석 줄을 빼고 한 문장으로 만듭니다(CR과 끝의 ; 는 떼어 냅니다).
one() { tr -d '\r' < "$1" | grep -v '^[[:space:]]*--' | tr '\n' ' ' \
          | sed 's/;[[:space:]]*$//'; }
mysqlx() { MYSQL_PWD=practice mysql -uroot tpch -N -B; }
fp() { md5sum | cut -d' ' -f1; }

# 결과: 행 수 · 순서까지 본 지문 · 정렬한 지문
result() {
  local out; out="$(echo "$1;" | mysqlx)"
  local n; n=$(printf '%s' "$out" | grep -c '' || true)
  printf '%s %s %s\n' "$n" "$(printf '%s' "$out" | fp)" \
    "$(printf '%s' "$out" | sort | fp)"
}

# 시간(ms) · 읽은 행: 한 번 데우고 RUNS 번 잰 뒤 가운데 값
measure() {
  local sql="$1" rows=() ms=()
  echo "$sql;" | mysqlx >/dev/null
  for _ in $(seq 1 "$RUNS"); do
    local line
    line="$(printf '%s;\nSELECT "@@STP", ROUND(TIMER_WAIT/1e9, 2), ROWS_EXAMINED
      FROM performance_schema.events_statements_history
     WHERE THREAD_ID = PS_CURRENT_THREAD_ID()
     ORDER BY EVENT_ID DESC LIMIT 1;\n' "$sql" | mysqlx | grep '^@@STP')"
    ms+=("$(echo "$line" | cut -f2)"); rows+=("$(echo "$line" | cut -f3)")
  done
  local mid=$(( (RUNS + 1) / 2 ))
  printf '%s %s\n' "$(printf '%s\n' "${ms[@]}" | sort -n | sed -n "${mid}p")" \
    "$(printf '%s\n' "${rows[@]}" | sort -n | sed -n "${mid}p")"
}

# 재기만: measure 쿼리.sql
if [ "${1:-}" = "--measure" ]; then
  [ -f "${2:-}" ] || { echo "파일이 없습니다: ${2:-}" >&2; exit 1; }
  q_sql="$(one "$2")"
  read -r q_n _ _ <<<"$(result "$q_sql")"
  read -r q_ms q_rows <<<"$(measure "$q_sql")"
  printf '%s — 결과 %s행 · %.2f ms · 읽은 행 %s\n' "$2" "$q_n" "$q_ms" "$q_rows"
  exit 0
fi

[ $# -eq 2 ] || { sed -n '3,4p' "$0"; exit 1; }
num="$1"; mine="$2"
ans="answers/$num.sql"
[ -f "$ans" ]  || { echo "답안이 없습니다: $ans" >&2; exit 1; }
[ -f "$mine" ] || { echo "파일이 없습니다: $mine" >&2; exit 1; }

m_sql="$(one "$mine")"; a_sql="$(one "$ans")"
read -r m_n m_md5 m_sorted <<<"$(result "$m_sql")"
read -r a_n a_md5 a_sorted <<<"$(result "$a_sql")"

if   [ "$m_md5" = "$a_md5" ];       then same="같음 (행 순서까지)"
elif [ "$m_sorted" = "$a_sorted" ]; then same="순서만 다름 — ORDER BY 를 확인하세요"
else                                     same="다름 — 결과가 틀렸습니다"; fi

read -r m_ms m_rows <<<"$(measure "$m_sql")"
read -r a_ms a_rows <<<"$(measure "$a_sql")"

printf '\n문제 %s — 결과: %s\n' "$num" "$same"
printf '  내 쿼리 : %s행 · %.2f ms · 읽은 행 %s\n' "$m_n" "$m_ms" "$m_rows"
printf '  답안    : %s행 · %.2f ms · 읽은 행 %s\n' "$a_n" "$a_ms" "$a_rows"
