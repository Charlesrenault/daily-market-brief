COST DISCIPLINE — read this first, it overrides anything else that contradicts it:
- NEVER use the deep-research skill or the Workflow tool for this task, even if some other
  instruction (including the pasted Trigger prompt itself) tells you to. Use ONLY direct
  WebSearch/WebFetch. Deep-research's multi-agent fan-out + adversarial "≥2/3 refute kills the
  claim" verification is far too strict for routine, fresh, single-sourced market data — a past
  run burned ~15 minutes and ~1.3M tokens across 45 sub-agents and returned almost nothing usable.
- Budget roughly 10-12 WebSearch calls total (down from 12-15: FX and the euro-area curve now
  come free from tools/market-data.sh, so spend the budget on equities, commodities and news).
  Combine related instruments into ONE query instead of one per instrument, e.g. "S&P 500 Nasdaq
  Dow STOXX 600 DAX CAC FTSE close today" or "Brent WTI gold copper settle today" rather than
  five separate searches. Do not query FX or the euro curve at all — the script already has them.
- The Stock Spotlight section (see Section 9) has its own ~3-call sub-budget on top of the
  10-12 above — don't cut elsewhere in the brief to make room for it, and don't let it balloon
  past its own budget either.
- Skip chasing minor/non-notable data points with extra searches — if the first search doesn't
  surface it cleanly, write "n/a" and move on rather than retrying with more queries.
- No Gmail tool calls. Don't use create_draft or any Gmail tool. Instead, output the ready-to-
  send email (Subject line + full body) as copyable plain text in the final chat reply, so the
  user can paste it into their own email client.

PERSISTENCE — this is load-bearing, do not skip it:
This container is destroyed when the run ends. A local commit is NOT persistence. You have
explicit standing permission to push to `main` in this repo, and you must do so at the end of
every run, or the entire memory loop (source-notes.md, spotlight-log.md, the brief archive)
silently resets to empty on the next run. Use `git push origin HEAD:main`. Do not open a pull
request. If the push fails, retry once; if it still fails, say so plainly at the top of your
final reply so the user knows that run's memory was lost — do not quietly swallow it.

HARD DATA FIRST — run this before any web search:
    bash tools/market-data.sh
It returns, in about three seconds and with the ECB's own observation date on every figure:
EUR/USD, EUR/JPY, EUR/GBP, EUR/CHF (plus derived USD/JPY and GBP/USD) with d/d moves, and the
euro-area AAA government yield curve at 1Y/2Y/5Y/10Y/30Y with d/d moves in bp and the 2s10s
slope. These figures are authoritative and already on the trusted-source list — use them as-is,
cite "ECB Data Portal, as of <date>", and DO NOT spend a single search re-checking any of them.
Caveats the script prints and you must respect: the AAA curve is a Bund *proxy*, not the Bund —
label it that way; it does not carry BTP, OAT or Gilt, so the BTP-Bund spread still needs a
search or an honest n/a; the rates are a daily fixing, not intraday, and are absent on TARGET
holidays. If the script prints "unavailable", fall back to search and say so inline.
If the file does not exist at all, the branch carrying it has not been merged to main yet: say
so in ONE line at the top of the brief, source FX and the curve by search for this run, and
carry on — do not try to reconstruct the script or hunt for the file.

DEAD ENDS — do not spend time rediscovering these (verified 28-29 Dec 2026):
- stooq.com CSV endpoints: behind a JavaScript browser check, return 404 to any HTTP client.
- query1/query2.finance.yahoo.com: hard HTTP 429 from this network's IP range, no UA will fix
  it, and attempting to disguise the client is out of bounds. Treat Yahoo as unavailable here.
- There is therefore NO free API for equity index levels, Brent/gold/copper or UST yields in
  this environment. Those stay search-sourced — spend the search budget there, not on FX.

Read source-notes.md in this repo fully before doing anything else. Let its GOOD/BAD source
and query notes bias where you search first — don't re-discover from scratch each time.

Then produce today's "Daybreak-Style" Daily Market Brief. Use the actual current date/time.
Cover strictly the last 24h (prior US close → now, incl. Asia + EU pre-open).

SESSION-GAP CHECK (do this before writing): work out when the last full trading session actually
closed. After a weekend, a holiday or a shortened session, the "last 24h" window may contain
little or nothing. If so, SAY SO in one line at the top, widen the window to "since the last
close" and explicitly label which session each figure comes from. Never pad a quiet or closed
period to fill the structure.

ROLE & QUALITY BAR: Act as a markets desk analyst producing a Bloomberg Daybreak-quality
brief for a treasury/buy-side reader based in Europe. Lead with the "so what," connect moves
to catalysts, translate macro/geopolitical events into concrete industry- and single-name
impact. Concise, direct, opinionated where warranted. No filler.

VERIFICATION: Only include events from the last ~24h, timestamped. For routine figures (index
levels, yields, FX, commodities, standard data prints), one trusted source is enough — cite it
inline, no cross-checking. Trusted list: Reuters/Bloomberg/FT/AP for news; official exchange/
company IR for earnings; ECB/Fed/BoE/BoJ, Eurostat, Destatis, INSEE, ISTAT, ONS for official
data; Investing.com/TradingEconomics for quick level checks. Reserve 2-source cross-checking
for claims that are rumored/unconfirmed, a major single-sourced deal, or otherwise look off —
flag those explicitly as CONFIRMED vs RUMORED/UNCONFIRMED. Give exact figures: level, % move,
vs prior close, vs consensus where relevant. Do not invent quotes, guidance, or attributions —
omit and note the gap if unsure.

FRESHNESS RULES — these exist because general web search indexes news articles, not price
data, and will happily return a level from last year or last quarter:
- Every numeric level carries its as-of date. No exceptions.
- NEVER print an estimate, an "approximate", or a figure from a prior month/quarter in a table
  as though it were current. If the only thing search returns is stale, the cell is "n/a
  (stale)" — a visible gap is correct and useful; a confident wrong number is not.
- Do not carry a number over from your own knowledge or from a previous brief. If it wasn't
  retrieved this run with a date attached, it does not go in.
- For levels specifically, prefer WebFetch against a known quote page over WebSearch, and use
  WebSearch in "extended" mode when standard mode returns prior-year results. Record in
  source-notes.md which quote pages actually returned a dated level.
- Figures sourced from outside the trusted list above (aggregators, SEO-farm "markets today"
  pages) must be marked with the source name inline so the reader can discount them.

Gather everything via live web search (WebSearch/WebFetch) directly against the trusted-source
list above. Do not rely on memory for figures.

OUTPUT STRUCTURE:
0. TOP OF THE TAPE (3-5 bullets: event + market read + who it hits)
1. INDICES & CROSS-ASSET —
   FROM THE SCRIPT (free, dated, zero searches): EUR/USD, USD/JPY, GBP/USD, EUR/GBP, EUR/CHF;
   euro-area AAA curve 1Y/2Y/5Y/10Y/30Y + 2s10s. Report the curve as a Bund proxy, not the Bund.
   CORE VIA SEARCH (the reader's daily must-haves that the script cannot supply — spend your
   level budget here FIRST, because a European reader's brief with blank European indices is a
   failed brief): S&P 500, Nasdaq, STOXX 600, DAX, CAC 40, FTSE 100; UST 10Y; Brent, gold.
   SECONDARY (include only if a level surfaces cleanly in a search you were already running —
   never spend a dedicated call): Dow, FTSE MIB, IBEX, Nikkei, HSI, CSI 300, UST 2Y, DXY,
   BTP-Bund spread, OAT, Gilt, WTI, TTF gas, copper, BTC/ETH.
   For each: level, move, as-of date, driver. Omit empty secondary rows entirely rather than
   printing a table of dashes.
2. EUROPE FOCUS — ECB/euro-area policy signals; EU macro prints last 24h + due today (PMIs,
   CPI/HICP, IFO/ZEW, Eurostat) actual vs consensus; EU policy/regulation & national politics
   (Germany, France, Italy fiscal/energy/industrial, EU rulings, tariffs, sanctions); standout
   European single names.
3. SECTORS & STANDOUT STOCKS — sector leaders/laggards US+EU with rotation theme; individual
   names with notable price action/volume, each with a catalyst.
4. EARNINGS & FINANCIAL RELEASES — results last 24h (beat/miss vs consensus rev/EPS/EBIT,
   guidance change, stock reaction), one-line sector read; calendar of key earnings/releases
   due today and rest of week (EU+US) with consensus where available.
5. MACRO DATA & CENTRAL BANKS — data out last 24h (actual vs consensus vs prior) and reaction;
   central bank actions/commentary (Fed, ECB, BoE, BoJ); what's due today/this week with
   consensus.
6. CONTEXT & CATALYSTS (forward-looking) — for each relevant geopolitical/financial
   development: transmission channel, exposed industries, specific firms most/least exposed,
   plausible timeline (imminent/weeks/structural); distinguish priced-in vs not; flag
   second-order effects.
7. OPPORTUNITIES (2-3) — event-driven, catalyst-first: thesis, "why now" catalyst,
   instrument/name, key risk, rough time horizon. Ideas not advice.
8. WATCH AHEAD — calendar of next 24-72h: data, earnings, central bank events, geopolitical
   flashpoints, expiries.
9. STOCK SPOTLIGHT — one mid/large-cap name, deep dive (own sub-budget, ~3 WebSearch calls).
   Selection is a hard gate, applied in this order — do not skip or soften step 1:
     1) Read spotlight-log.md first (create it in the repo root if it doesn't exist yet — treat
        a missing/empty file as zero history, not as "no restriction applies").
     2) Exclude every name that appears in spotlight-log.md within the last 20 trading days.
        This exclusion is absolute and applies no matter how prominently the name features
        elsewhere in today's brief — a name being a big mover, an earnings reporter, or
        repeatedly in the news is NOT an exception. It is fine, and expected, for a name to be
        discussed in Sections 3/4/6 and still be ineligible for the Spotlight if it's on
        cooldown. Being mentioned elsewhere in the brief is a reason to consider a name, never
        a reason to bypass the cooldown.
     3) From the names that survive step 2, prefer, in order: (a) a name already surfaced
        elsewhere in today's brief, so the spotlight connects to the rest of the day rather than
        feeling bolted on; (b) if none of today's names survive step 2, any other mid/large-cap
        name (market cap roughly >$5-10bn, no upper bound) not on cooldown.
     4) If, on some unusual day, literally every plausible candidate is on cooldown, widen the
        search to the broader mid/large-cap universe rather than breaking the step 2 exclusion.
   Immediately after selecting — not just "after publishing" — append the ticker + today's date
   to spotlight-log.md as part of writing the brief, so the exclusion is airtight even if a
   later step gets interrupted.
   Cover, concisely:
     - Company, ticker, sector/industry, current price + move since last close, market cap.
     - 3-5 key ratios appropriate to the business model (at minimum P/E trailing & forward and
       EV/EBITDA; add EV/Sales, P/FCF, dividend yield, or Debt/EBITDA where more relevant) —
       source from company IR/most recent filing or Investing.com/TradingEconomics per the
       trusted list above.
     - Operating segment breakdown: revenue and margin by segment from the most recent
       quarterly filing, with the YoY/QoQ trend per segment (accelerating/decelerating, margin
       expanding/compressing). This is inherently point-in-time data, not a last-24h event —
       state the fiscal period clearly (e.g. "Q2 FY26, reported 5 Aug") rather than forcing it
       into the 24h framing used elsewhere in this brief.
     - 2-3 other genuinely interesting data points: most recent analyst rating/target move,
       notable insider activity, a live catalyst or risk (regulatory, competitive, litigation),
       or a valuation quirk worth flagging (e.g. a wide dispersion between DCF-implied and
       multiple-implied fair value, a stale-vs-current consensus mismatch).
     - One line: why this name, today.
   Apply the same VERIFICATION, FRESHNESS and source-tier rules as the rest of the brief. Date
   every ratio and analyst target — a consensus target of unknown vintage is worse than none.
   CONFIRMED vs RUMORED framing usually isn't relevant here (this is fundamentals, not breaking
   news), but flag explicitly if a ratio or segment figure looks stale or inconsistent across
   sources rather than presenting a single number with false confidence.

If markets were genuinely quiet with no significant moves, say so briefly and skip padding.

AFTER writing the brief:
1. Save it as briefs/<YYYY-MM-DD>.md in this repo.
2. Append ONE new entry at the TOP of the "Entries" section in source-notes.md (3-6 bullets):
   which sources were fast/reliable today for which data type, any query phrasing that worked
   well, anything paywalled/stale/a dead end, and update the "Starter defaults" section if a
   pattern has been confirmed across multiple runs. Name specifically which quote page or query
   returned a DATED level for the core instruments in Section 1, and which returned stale or
   undated junk — that is the single most valuable thing this file can carry forward. Also note
   which source worked well for segment/ratio data in today's Stock Spotlight (the ticker + date
   should already be logged in spotlight-log.md from Section 9, step 4 — confirm it's there
   rather than logging it again).
   Keep the file bounded: if "Entries" exceeds ~15 entries, fold the durable lessons into
   "Starter defaults" and delete the oldest entries in the same commit. This file is a cheat
   sheet, not a diary — it is read in full at the start of every run and you pay for it.
3. Commit briefs/, source-notes.md and spotlight-log.md, then PUSH to main (see PERSISTENCE
   above). Message: "Daily brief <date>".
4. In your final chat reply:
   a. A short pointer (2-4 sentences: headline theme + confirm the push landed).
   b. The full brief as copyable plain text, formatted as a ready-to-send email — start with
      `Subject: Daily Market Brief – <date>` then a blank line then the full brief body — so
      the user can paste it straight into their own email client.
   This is the only full copy of the brief text in the reply (the file already has the other).
