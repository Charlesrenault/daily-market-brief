#!/usr/bin/env bash
# Fetches dated, official euro-area FX and yield-curve data from the ECB Data Portal API.
# No API key. Read-only. Prints a compact block for pasting into the brief.
#
# Why this exists: general web search indexes news articles, not price data, and returns
# undated or prior-year levels for specific instruments. Every figure printed below carries
# the ECB's own observation date, so it can never be silently stale.
#
# Usage: bash tools/market-data.sh
# Exit code is always 0 — a fetch failure prints "unavailable" rather than breaking the run.

B="https://data-api.ecb.europa.eu/service/data"
CURL="curl -s --max-time 30 --retry 2 --retry-delay 2"

echo "=== ECB OFFICIAL DATA (source: ECB Data Portal, data-api.ecb.europa.eu) ==="
echo ""

echo "-- EUR reference rates (daily fixing, ~16:00 CET) --"
fx=$($CURL "$B/EXR/D.USD+JPY+GBP+CHF.EUR.SP00.A?lastNObservations=2&format=csvdata")
if [ -z "$fx" ]; then
  echo "   unavailable (ECB EXR fetch failed) — fall back to search and mark the source inline"
else
  echo "$fx" | awk -F, 'NR>1 && $3!="" {
      key=$3; d[key,++n[key]]=$7; v[key,n[key]]=$8
    }
    END {
      split("USD JPY GBP CHF", order, " ")
      for (i=1; i<=4; i++) {
        c=order[i]; if (!(c SUBSEP 1) in v && n[c]=="") continue
        last=n[c]; cur=v[c,last]+0; prev=(last>1? v[c,last-1]+0 : 0); dt=d[c,last]
        if (cur==0) continue
        chg=(prev>0 ? (cur-prev)/prev*100 : 0)
        printf "   EUR/%s  %.4f", c, cur
        if (prev>0) printf "  (%+.2f%% d/d)", chg
        printf "   as of %s\n", dt
        store[c]=cur
      }
      if (store["USD"]>0) {
        printf "   -- derived: USD/JPY %.2f | GBP/USD %.4f | EUR/USD %.4f\n", \
          (store["JPY"]>0 ? store["JPY"]/store["USD"] : 0), \
          (store["GBP"]>0 ? store["USD"]/store["GBP"] : 0), store["USD"]
      }
    }'
fi
echo ""

echo "-- Euro area AAA government yield curve (spot, % p.a.) --"
printf "   %-6s %-12s %-10s %s\n" "TENOR" "DATE" "YIELD" "D/D"
prev10=""; cur10=""
for m in SR_1Y SR_2Y SR_5Y SR_10Y SR_30Y; do
  row=$($CURL "$B/YC/B.U2.EUR.4F.G_N_A.SV_C_YM.$m?lastNObservations=2&format=csvdata" \
        | awk -F, 'NR>1 && $9!="" {d[++n]=$9; v[n]=$10}
                   END { if (n>0) printf "%s %.4f %s", d[n], v[n], (n>1 ? sprintf("%+.1f", (v[n]-v[n-1])*100) : "n/a") }')
  if [ -z "$row" ]; then
    printf "   %-6s %s\n" "${m#SR_}" "unavailable"
  else
    set -- $row
    printf "   %-6s %-12s %-10s %s bp\n" "${m#SR_}" "$1" "$2" "$3"
    [ "$m" = "SR_2Y" ] && cur2=$2
    [ "$m" = "SR_10Y" ] && cur10=$2
  fi
done
if [ -n "$cur2" ] && [ -n "$cur10" ]; then
  awk -v a="$cur2" -v b="$cur10" 'BEGIN{printf "   2s10s slope: %+.0f bp\n", (b-a)*100}'
fi
echo ""
echo "Notes: the AAA curve is the euro-area AAA-rated composite — a sound Bund proxy, but it is"
echo "NOT the Bund itself; label it as such. It does not give BTP, OAT or Gilt yields, so the"
echo "BTP-Bund spread still needs a search (or mark it n/a). ECB rates are a daily fixing, not"
echo "intraday, and are not published on TARGET holidays."
