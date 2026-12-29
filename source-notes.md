# Source & Query Memory

Append-only-ish log. Each entry is one run's takeaways. Keep entries short (3-6 bullets).
Newest entry at the TOP. Before writing a new brief, read this whole file first and let it
bias which sources you hit first and which queries you use.

## How to use this file (read this before every run)
- If a source below is marked GOOD for a data type, try it first.
- If a source is marked BAD/PAYWALLED/STALE, don't waste a search on it for that data type.
- Reuse query phrasings marked GOOD; they're phrasings that actually returned the needed
  figure with a timestamp, not just a headline.
- Rates/FX/commodities levels go stale fast — always note the as-of timestamp you found,
  and prefer sources that show one.

## Starter defaults (no history yet — first run should validate/replace these)
- Reuters, Bloomberg, FT, AP — good for verified headlines on policy/deals/earnings, often
  paywalled beyond headline+lede for FT/Bloomberg; treat the free portion as the citable claim.
- Official sources for data prints: Eurostat, national stats offices (Destatis, INSEE,
  ISTAT, ONS), ECB/Fed/BoE/BoJ press releases — always prefer these over secondhand summaries
  for the actual vs. consensus figures.
- Investing.com / TradingEconomics — decent for quick level checks and consensus figures,
  but cross-check anything market-moving against a tier-1 source before citing as CONFIRMED.
- Exchange/company IR pages — best source for earnings figures, always the tie-breaker on
  beat/miss numbers.

---

## Entries

### 2026-12-29 — data layer rebuilt (maintenance entry, not a brief run)
- **ECB Data Portal (data-api.ecb.europa.eu) is now the first call for FX and the euro curve.**
  Run `bash tools/market-data.sh`. Free, no key, ~3s, and every figure carries the ECB's own
  observation date. Covers EUR/USD, EUR/JPY, EUR/GBP, EUR/CHF (+ derived USD/JPY, GBP/USD) and
  the euro-area AAA curve 1Y/2Y/5Y/10Y/30Y with d/d bp moves. Do NOT search for these any more.
- **BAD — stooq.com:** CSV endpoints (`/q/l/`, `/q/d/l/`) now sit behind a JavaScript browser
  check and return HTTP 404 to any plain HTTP client. Unusable without a real browser.
- **BAD — query1/query2.finance.yahoo.com:** hard HTTP 429 ("Edge: Too Many Requests") from this
  network's IP range on plain requests. Not a UA problem; do not try to work around it.
- **Consequence:** no free API exists here for equity index levels, Brent/gold/copper or UST
  yields. Those remain search-sourced — which is where the whole level budget should now go.
- **Root cause of the old brief's blank tables:** general web search indexes news articles, not
  price data. Searching "DAX close today" returns prior-year or undated numbers. Prefer WebFetch
  against a specific quote page, and use WebSearch "extended" mode when standard returns stale.
- **Also fixed this run:** the no-push rule that silently discarded this file after every run.
  See README.md. If this entry is the newest one you can see and the date is far in the past,
  the push is broken again — say so in the brief.
