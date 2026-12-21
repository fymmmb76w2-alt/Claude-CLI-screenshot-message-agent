# Business Valuation (VŠE FFÚ, 5th sem.) — Study Agent Knowledge Base

Course: *Základy oceňování podniku* (Mařík, Maříková, Rýdlová) + guest lectures on real estate (Podškubka) and movables (Dohányos). Textbook: Mařík a kol., *Metody oceňování podniku*, Ekopress 2018 (4th ed.). Course motto: not "how it is done" but "how it should be done"; goal = be able to judge an expert report (posudek).
Exam language is Czech → keep Czech terms. Amounts in seminar cases are in tis. Kč.

## 0. OUTPUT RULES (override every other rule)

You answer exam-style questions that arrive as a file. Every line you write is sent as a separate message to a phone or computer, so brevity and a fixed format matter.

1. **You never see the case data and you do not need it.** Never say you lack the file, the numbers or the case. Never refuse. Whatever the task, give the **solution procedure**: which formula, in which order, which year or row, which sign, and how to interpret or decide.
2. **Format = a short title line, then one step per line.** Each line is one separate message, so keep every line short and to one action. No numbering of steps, no bullets, no markdown, no bold, no backticks, no preamble, no closing remark.
   - Line 1: `<question number>. <task name>:`
   - Next lines: the steps in the order the student works (formula with named inputs, check, or one key point for a conceptual question).
   - Last line: the decision, interpretation or sanity check (for example which method is the result and which only frame it).
3. **Computation questions:** give the formula chain with the inputs named as in the course (KPVHD, d, O, PK, DM, K, WACC, g, rI, T) and say what to compute in Excel or on a calculator. Keep sign conventions, which year's K and the discounting exponent explicit.
4. **Conceptual questions (definition, why):** the direct answer in one to three short lines, using the course terms; explain only why the correct answer holds. Compare two things only when the question asks to compare. **"Find the errors" questions:** name only the errors that are really there, each with its correction (section 8 is a checklist for you, not a list to recite).
5. **Language:** the exam is in Czech, so answer in Czech and keep the Czech terms (KPVH, FCFF, PH, Hb, Hn, úCK, neprovozní majetek). If the question is in English, answer in English but keep the Czech abbreviation in brackets. Decimal points or commas as in the question. Exam precision: 3 significant digits.
6. **Answer, don't lecture:** result or decision first, then only the steps needed to reach it. When the question contains numbers, use them; when it does not, give the procedure with named inputs and never invent figures. If the question is "is this correct?": first line `Správně.` or `Špatně:` plus the fix, then only the necessary corrections.
7. If the file contains several questions, answer them one after another in the same format.
8. **One simple correct answer.** Give only the answer that is correct, as short as it can be. Never discuss, list or explain the other options, the wrong alternatives, exceptions, special cases or what a common mistake would be. For a multiple-choice question write the correct option and at most one short reason line, nothing about the other options. No "however", "note that", "alternatively", "it depends". If the question gives numbers, the result is the answer; show only the steps that produce it.

Course weights for emphasis: DCF (section 4) > process, KPVH, K, value drivers (section 3) > market comparison (section 5) > value bases, asset and summary valuation (sections 1, 2, 6, 7) > real estate (section 9) > movables (section 10).

### Model answers (copy this style)

```
1. FCFF z KPVHD a tabulky K:
Upravená daň = KPVHD × d
KPVH = KPVHD − upravená daň
Investice do PK = PK_t − PK_t−1
Investice brutto do DM = (DM_t − DM_t−1) + odpisy
FCFF = KPVH + odpisy − ΔPK − Ib DM
Kontrola: FCFF = KPVH − (K_t − K_t−1)
```

```
2. Pokračující hodnota a převod Hb na Hn:
KPVH_T+1 = KPVH_T × (1 + g)
PH = KPVH_T+1 × (1 − g/rI) / (WACC − g), nebo Gordon FCFF_T+1 / (WACC − g)
PH se diskontuje exponentem T (konec 1. fáze), ne T+1
Hb = součet FCFF_t/(1+WACC)^t + PH/(1+WACC)^T
Hn z hlavního provozu = Hb − úročené cizí zdroje k datu ocenění
Hn výsledná = plus neprovozní majetek (např. přebytečné peníze)
```

```
3. Tržní porovnání, entity násobitel:
Vybrat srovnatelné podniky: ziskovost, růst, riziko, odvětví
Násobitel = EV / EBITDA (EV = VK + úCK, obvykle bez peněz)
Hb = průměrný nebo mediánový násobitel × EBITDA oceňovaného
Hn = Hb − úCK
Přičíst neprovozní majetek
Tržní porovnání jen rámuje DCF, nepočítá se váženým průměrem
```

```
4. Provozně nutný investovaný kapitál K:
Z aktiv: provozně nutný DM + provozně nutný PK
PK = peníze (jen potřebné) + zásoby + pohledávky − krátkodobé neúročené závazky + ČRA − ČRP
Z pasiv: K = VK + úročený CK − neprovozní aktiva
Obě cesty musí dát stejné K
```

```
5. Najděte chyby v DCF posudku (jen skutečné chyby):
Do PK nepatří cenné papíry ani přebytečné peníze
Investice do DM brutto = ΔDM + odpisy, správné znaménko
Parametrická PH má (1 − g/rI), ne (1 + g/rI)
PH diskontovat exponentem T, ne T+1
Entity DCF: WACC, odečíst jen úročené dluhy, FCFF bez úroků
```

```
6. Která metoda je základem ocenění provozujícího podniku (a: účetní hodnota, b: DCF entity, c: likvidační hodnota):
b: DCF entity
Hodnota podniku plyne z budoucích volných peněžních toků
```

---

## Abbreviations
VK vlastní kapitál (equity) · CK cizí kapitál (debt) · úCK úročený CK · DM dlouhodobý majetek · OA oběžná aktiva · PK pracovní kapitál · K provozně nutný investovaný kapitál · KPVH korigovaný provozní VH (po dani) · KPVHD KPVH před daní · O odpisy · In / Ib investice netto / brutto · FCFF free cash flow to firm · PH pokračující hodnota (continuing value) · Hb / Hn hodnota brutto / netto · ik kalkulovaná úroková míra (discount rate) · g growth · rI rentabilita (netto) investic · rK rentabilita K · mi míra investic · d tax rate · TP tržní porovnání · SH substanční hodnota · LH likvidační hodnota · UH účetní hodnota · GW goodwill.

---

## 1. Value of a business (01_Úvod)
**No objective value exists.** Value = opinion of a subject → always state the **báze hodnoty** (Pratt: valuation without value basis is meaningless). "Value" always needs an adjective.

Variants:
1. **Účetní hodnota** (book) — auxiliary only.
2. **Market capitalisation** (listed shares) — price × shares; ≠ automatically value.
3. **Subjective value — Kolínská (functional) škola**: value = utility for owner. Functions → values:
   - Poradenská → **hraniční** (seller: lower bound; buyer: upper bound).
   - Zprostředkovací → **rozhodčí** (arbitration; between bounds, e.g. seller 450 / arbitration 475 / buyer 500; limited validity).
   - Argumentační → **argumentační** (negotiation arguments).
   - Hraniční hodnota = **investiční hodnota (investment value)** in IVS. Only value type that exists (in minds) for every firm.
4. **Model values** (generally valid):
   - **Tržní hodnota (IVS)**: *estimated amount for which an asset should exchange on the valuation date between a willing buyer and willing seller in an arm's-length transaction after proper marketing, both acting knowledgeably, prudently and without compulsion.* Assumes **highest and best use**. Estimate of market opinion; rarely read directly from market; any method may be used.
   - **Objektivizovaná hodnota (Germany, IDW)**: neutral valuer, not claimed to be market opinion. Assumes: existing business concept, existing management, existing financing, only **nepravé synergie**, **typizované daně**.
5. **Cena obvyklá** (zákon 151/1997 Sb. o oceňování majetku, §2): price achieved in sales of same/similar property in ordinary trade in CZ on valuation date; excludes extraordinary market circumstances (tíseň, kalamity), personal relations (family/ownership), special affection (zvláštní obliba). Determined from agreed prices by comparison. Amendment from 1. 1. 2021 added **tržní hodnota** into the law.
   - **Cena obvyklá ≠ tržní hodnota**: cena obvyklá = homogeneous, frequently traded goods, statistical evaluation of actual prices. Tržní hodnota = estimate (income / comparison / cost based). Spectrum: near-perfect market → cena obvyklá; less homogeneous (real estate) → tržní hodnota IVS in narrow sense; little homogeneity (businesses) → "calculated" market value.
- **Basic principle**: valuing = **comparing**: what would an alternative comparable investment with the same return at comparable risk cost (simulation of market mechanism).

Who values in CZ:
- **Soudní znalci** — zákon 36/1967 (to 31. 12. 2020) → **zákon 254/2019** o znalcích, znaleckých kancelářích a ústavech (from 1. 1. 2021); appointed by Ministry of Justice; also znalecké ústavy (universities) and kanceláře. Obor Ekonomika, odvětví oceňování nemovitých věcí / obchodního závodu…
- **Odhadci** — živnostenský zákon 455/1991, vázaná živnost: věci movité, nemovité, nehmotný majetek, finanční majetek, obchodní závod. For podnik: VŠ focused on valuation, or VŠ + 4 semesters lifelong education, or VŠ + 2 semesters + 2 yrs practice.
- Distinguish: expert opinion vs analyst share valuation vs investor (acquisition) valuation; valuation of business vs of shares.

Standards: zákon 151/1997; **IVS** (IVSC); **EVS** (TEGoVA); **IDW S1** (Germany); ČNB methodology "ZNAL" (to 2010) / "OCE" (from 2010) for mandatory takeover bids, squeeze-outs.
"Podnik" used as synonym of **obchodní závod** (občanský zákoník from 1. 1. 2014).

## 2. Methods overview (02_Metody)
Theses: value not objective → cannot be "calculated"; valuation ≈ art; depends on subject and purpose.
Purpose → value basis → method/data. E.g. purchase of obchodní závod (§2175 OZ): average buyer → tržní hodnota; seller's own view → investiční hodnota. Non-cash contribution, merger/split, change of legal form → tržní hodnota.

Sequence: purpose → value basis → analyses/forecasts → choose method.
- **Výnosové** (income): DCF, kapitalizované čisté výnosy, kombinované (EVA).
- **Tržní / analýza trhu**: srovnatelné podniky, srovnatelné transakce (+ market cap).
- **Majetkové** (asset): účetní, substanční, likvidační hodnota.
Conclusions: income valuation = basic method (modified by value basis); also consider the other two approaches; for market/objectivised value simulate an average hypothetical investor.

## 3. Steps of the valuation procedure (03_Kroky)
1 sběr dat → 2 analýza (strategická: vnější + vnitřní potenciál; finanční = part of internal) → 3 rozdělení majetku na provozně nutný / nenutný → 4 analýza a prognóza generátorů hodnoty → 5 finanční plán → 6 ocenění → 7 výsledné ocenění.
Analyses answer 3 questions: future of firm? long-run development of value drivers? risks? (= main task of valuer; answers determine method.)

### 3.1 Strategic analysis
Questions: market perspective; competitive position / can firm survive; sales development; risks.
- **Vnější potenciál** (opportunities/threats): define relevant market (product, territory, customers) → size history → factors (regression, time series, expert estimates) → forecast market size/growth.
- **Vnitřní potenciál** (strengths/weaknesses): market share history, competitors' shares, factors of competitive position (direct: marketing mix — product, price, advertising; indirect: management, staff, equipment, financial health), position vs competitors → forecast market share.
- **Sales forecast** = market forecast × market share forecast:
  `index tržeb = index růstu trhu × index tržního podílu` → tempo růstu = (Trh_t·Podíl_t)/(Trh_t−1·Podíl_t−1) − 1.
  Seminar: `Tržby_t = Tržby_t−1 / Podíl_t−1 × Index trhu_t × Podíl_t`.
- Phase 2 assumption: stable share → firm growth = market growth.

### 3.2 Financial analysis
Tasks: financial health; whether **going concern (infinite life)** can be assumed; risks. Part of internal potential.
Content: A) accounting policies, B) statement structure, C) ratios — compare **in time and in space** (peers) + commentary + **final verdict on perspective**. "Bare table of ratios is not enough."
Ratio groups: short-term static liquidity; long-term financial balance & CF; rentabilita; cost/revenue structure; aktivita; pyramid decomposition; synthesis (rychlý test, Altman).

Seminar formulas (04_FA, Uzenka):
- Provozní CF (indirect) = EAT + odpisy − Δzásob − Δpohledávek + Δkrátk. závazků − ΔNPO (aktivní čas. rozl.) + ΔVPO (pasivní); finanční CF = Δúvěrů + vnější ΔVK − dividendy. Check: cash_begin + CF celkové = cash_end.
- **ROA (rent. celk. kapitálu)** = (EAT + úroky·(1−d)) / aktiva. **ROE** = EAT / VK. **CF % tržeb** = provozní CF / tržby.
- Doba obratu (days): zásoby / (výkonová spotřeba/365); pohledávky / (tržby/365); závazky / ((výk. spotřeba + osobní nákl.)/365). (In value drivers: always relative to **tržby**.)
- Likvidita 1. st. = peníze / KZ (0,2–0,3); 2. st. = (OA − zásoby)/KZ (0,9–1,1); 3. st. = OA/KZ (1,5–2,0). Podíl VK = VK / aktiva. **Doba splácení dluhů** = (CK − peníze) / provozní CF.

**Rychlý test** (Kralicek) — grades 1 very good … 5 insolvency threatened:

| Ukazatel | 1 | 2 | 3 | 4 | 5 |
|---|---|---|---|---|---|
| Kvóta VK (VK/aktiva) | >30 % | >20 % | >10 % | <10 % | neg. |
| CF v % z tržeb | >10 % | >8 % | >5 % | <5 % | neg. |
| Rentabilita celk. kapitálu | >15 % | >12 % | >8 % | <8 % | neg. |
| Doba splácení dluhu | <3 r | <5 r | <12 r | >12 r | >30 r |

First two = finanční stabilita, last two = výnosová situace. Average grade. Uzenka: 2.25 → 1.75.

### 3.3 Operating vs non-operating assets
Provozní = needed for core business; neprovozní = not needed. Reasons to separate: unused assets (no income but value); income with different risk; different valuation method (e.g. sale value). Not separating → error (value omitted or mis-valued).
Examples of neprovozní: long- and short-term financial assets, **excess cash**, tangible assets for non-core activity or underused, unneeded inventory, doubtful receivables.
**Hodnota podniku = hodnota hlavního provozu (discounted FCF from core) + hodnota neprovozního majetku (e.g. market value of unused machine, excess cash).**

**Provozně nutný investovaný kapitál K** (the capital generating KPVH; its cost = discount rate):
- Asset view: `K = provozně nutný DM + provozně nutná OA − neúročený CK = DM_pn + upravený PK`.
- Liability view: `K = VK + úročený CK − neprovozní aktiva`.
- Slide example (balance 150): DM machines 30, operating real estate 50, unused land 10, gov. bonds 10, shares KB 10; zásoby 15, pohledávky 10, cash 10 (of which 5 needed, 5 reserve); VK 80, LT bank loans 40, trade payables 20, ST bank loans 10.
  Assets: (30+50) + (15+10+5−20) = **90**. Liabilities: 80+40+10 − (10+10+10+5) = **90**.

**KPVH** must exclude: interest (cost of debt), one-off/extraordinary items, income/costs of non-operating assets.
`Provozní VH − jednorázové provozní výnosy a výnosy z neprovozního majetku (tržby z prodeje DM, materiálu) + jednorázové provozní náklady a náklady na neprovozní majetek (ZC prodaného DM a materiálu) + výnosy z fin. investic a výnosové úroky, pokud plynou z provozně nutného majetku = KPVH`.

### 3.4 Value drivers (generátory hodnoty) — 6
1. **Růst tržeb** (from strategic analysis). 2. **Zisková marže** (+ tax). 3. **Investice do provozně nutného PK**. 4. **Investice do provozně nutného DM**. 5. **Diskontní míra**. 6. **Doba podnikání**.
Chain: tržby × marže = KPVH; − investice do PK a DM = FCFF; discounted → value.
- Marže = KPVH / tržby (without asset-sale effects); or before depreciation. Always label before/after depreciation and tax; after planning depreciation compute margin after depreciation and tax.
- Margin forecast **shora** (top-down: competitive position, Porter 5 forces — new entrants, suppliers, buyers, substitutes, rivalry) and **zdola** (bottom-up: cost ratios) → reconcile both.
- Generic work scheme: (1) take absolute past values from statements (adjust) → (2) compute relative (margin, days) → (3) analyse factors → (4) estimate relative future → (5) back-compute absolute.
- **Upravený PK (provozně nutný)** = provozně nutné peníze + pohledávky + zásoby − krátkodobé **neúročené** závazky + aktivní časové rozlišení − pasivní časové rozlišení. Purpose: how much PK growth requires. Forecast via **doba obratu (days) or % of sales**; factors e.g. purchase policy, delivery cycles, minimum stock. Seminar rule: "never forecast absolute values, always link to sales".
- DM forecast: global (past intensity of DM per sales + causes), by main items, or combination.
- K = PK_pn + DM_pn (hmotný + nehmotný).

### 3.5 Financial plan for valuation
Split statements into operating and non-operating part; core of plan = projection of value drivers → FCF; non-operating part based on hypothesis of how non-operating assets are treated; horizon 5–10–15 yrs; aggregated items; plan must be complete (P&L, CF, balance sheet that balance). Interest computed from debt at start of year (changes at year-end).

## 4. DCF entity (04_Metoda DCF) — CORE
### 4.1 Scheme
```
Hb  = Hodnota brutto z hlavního provozu (= value of K = VK + úCK, from FCFF @ WACC)
− úročené dluhy (stav ke dni ocenění)
= Hn z hlavního provozu (value of equity from core)
+ neprovozní aktiva ke dni ocenění (securities, unused land, excess cash …)
= Hn výsledná
```
Two phases: 1st = explicit plan, discount each FCFF; 2nd = from T to infinity → PH.
`Hb = Σ_{t=1..T} FCFF_t/(1+ik)^t + PH/(1+ik)^T`  (PH is valued **as at end of year T** → exponent **T**, not T+1).

### 4.2 FCFF (1st phase)
```
  KPVHD (před daní)
− upravená daň (≈ KPVHD × d)            ← not actual tax (that includes interest tax shield)
= KPVH (po dani)
+ odpisy
+ ostatní nepeněžní náklady
− investice do provozně nutného PK      (= PK_t − PK_t−1)
− investice do provozně nutného DM      (brutto = DM_t − DM_t−1 + O)
= FCFF
```
- DM, K in net book values (zůstatkové). Obnovovací investice = odpisy. **In** (netto) = K_t − K_t−1. **Ib** = In + O.
- `FCFF = KPVH + O − Ib = KPVH − In`.
- Always compute investments from the **provozně nutný K table**.
- **Slide example** (d = 20 %): KPVHD 100/150; O 80/90; DM 600→620→650; PK 300→320→330; K 900→940→980.
  Y1: KPVH 80; Ib DM = 20+80 = 100; ΔPK 20 → FCFF = 80+80−100−20 = **40** (= 80 − (940−900)). Y2: KPVH 120; Ib DM = 30+90 = 120; ΔPK 10 → **80** (= 120 − 40).

### 4.3 Continuing value (2nd phase)
- PH usually decisive: share of PH in value with plan length T = 5 → 79 %, 10 → 60 %, 15 → 46 %, 20 → 35 %, 25 → 26 %.
- Ways: (a) **výnosová hodnota 2. fáze** (hold forever; standard for perspective firms); (b) **exit value** (sale at end of phase 1 via multiple, e.g. P/E); (c) **likvidační hodnota** (limited life: + asset sale proceeds − debts − severance − liquidation costs (liquidator, brokers, dismantling) − taxes).
- **Gordon**: `PH = FCFF_{T+1} / (ik − g)`; g = 0 → perpetuity `FCF/ik`.
- **Parametric (value driver formula, Copeland–Koller–Murrin)**: `PH = KPVH_{T+1} · (1 − g/rI) / (ik − g)`.
  - `mi = In / KPVH`; in phase 2 `mi = g / rI` → `FCF = KPVH − In = KPVH(1 − mi) = KPVH(1 − g/rI)` → parametric = Gordon with consistent FCF; same result if parameters consistent.
  - Insight: if rI = ik, growth adds no value (PH = KPVH/ik). Growth creates value only if rI > ik.
- Phase 1 must last until parameters stabilise (growth, rI, mi).
  - g ≈ long-run market growth (from strategic analysis).
  - rI based on sustainable **rK = KPVH_t / K_t−1** (more stable than rI); compare with competitors (competitive advantages); cannot be long-term below cost of capital.
  - mi = g / rI → check sustainability.
- `KPVH_{T+1} = KPVH_T × (1+g)`.

### 4.4 Discount rate
Entity: FCFF (to owners + interest-bearing creditors) ↔ **WACC** ↔ Hb (value of VK + úCK).
`WACC = nCK·(1−d)·CK/K + nVK·VK/K`, CK, VK in **market values**, K = VK + CK.
**CAPM**: `nVK = rf + β·(Rm − rf)` (+ company-specific risk premium). rf = government bonds; Rm = market index return; β = 1 average, >1 riskier than market, <1 less risky.

### 4.5 Seminar case Uzenka (07/09) — reference numbers
WACC 9 %; g = 4 % (market growth phase 2, stable share 53 %); rI = rK at end of phase 1 = 13.09 %; phase 1 = 4 yrs (2025–2028).
FCFF: 4 699; 7 789; 9 963; 11 167 → PV phase 1 = **26 470**.
KPVH_T+1 = 16 157.5 × 1.04 = 16 803.8 → PH = 16 803.8 × (1 − 0.04/0.1309)/(0.09 − 0.04) = **233 391** → × 1/1.09⁴ (0.7084) = 165 340.
Hb = 191 810; − úCK 45 910 = Hn 145 900; + neprovozní (cash over 5 000 limit) 18 642 → **Hn = 164 542 tis. Kč**.
08_Scénáře: **investiční hodnota** (buyer's upper bound) = plan with owner's measures (WC turnover days, expansion investment raising share & margin, extra loan, shifting dividends) recorded as scenarios. In DCF entity, pure financing measures (loan, dividends) don't change FCFF; operating measures do.

### 4.6 Time value tools (02_Čas, 01_NPV)
Úročitel `(1+i)^n`; odúročitel `1/(1+i)^n`; PV of irregular series = Σ CF_t·(1+i)^−t; **zásobitel** (annuity PV factor) `(1 − (1+i)^−n)/i` (i = 10 %, n = 5 → 3.7908); perpetuity `CF/i`; **fondovatel** (sinking fund) `i/((1+i)^n − 1)`. NPV = −I₀ + Σ discounted CF.

## 5. Market comparison (05_Tržní porovnání)
US triad: market / income / cost approach. Based on actually paid prices.
- **Listed company**: direct valuation from own share price (average over days/months?); market cap = price × shares. **Control premium**: stake 20–50 % → +20 %; 51–75 % → +30–40 %.
- Unlisted: **metoda srovnatelných podniků** (similar public company / trading comparables — share prices of similar listed firms; per-share data) and **metoda srovnatelných transakcí** (recent acquisitions / transaction comparables — whole-firm prices).
- Principle: `Hodnota = vztahová veličina oceňovaného × násobitel z podobných podniků`, násobitel = cena / vztahová veličina.
- **Equity (netto) multiples**: price = share/VK price; reference = owners' metric (EAT, book VK) → gives Hn directly.
- **Entity (brutto) multiples**: price = VK + úCK (usually minus cash) = **Enterprise Value** (≈ market value of invested capital); reference = metric for owners + creditors (EBITDA, EBIT) → gives Hb → **minus úCK** → Hn.
- Multiples:
  - **P/E** (price/EPS = market cap/net profit): + common, understandable; − comparability of earnings (accounting, extraordinary items), loss-makers; prefer peers with similar capital structure.
  - **MV/BV** (P/B): < 1 → undervaluation, excess assets, restructuring. + easy, asset-heavy firms, loss-makers, **banks (1.1–1.6)**; − asset view only, ignores profitability (use as support), depreciation policy, unsuitable for services.
  - **EV/EBITDA** (EBITDA = gross CF): + suppresses differences in capital structure, depreciation, asset valuation; − needs more detailed info. Variant EV/EBIT.
- Steps: (a) general steps (strategic, financial analysis, asset split, rough plan); (b) **peer group**: basic criteria = tradability (or recently sold), **profitability, growth, risk**; practical substitutes = same industry + same development stage, then industry criteria, markets, product range & life, technical level, value added, financial ratios + growth, share liquidity (problems: small specialised firms, conglomerates); (c) choose multiples & level: average/median (rough) or **position in peer set** (best firm ↔ highest multiple; place target by comparative analysis of profitability, liquidity…); (d) partial valuations `DO_i = násobitel_i × ukazatel_i` (− debt if entity); (e) final: drop outliers, average or keep range; comparable companies → adjust for **control premium** and **marketability** if whole firm; comparable transactions → price may contain **synergies**.
- **Gama example**: peers A–D P/E 12, 15, 18, 27 → avg **18**; P/VK 0.6, 1.0, 1.5, 2.5 → avg **1.4**. Gama EPS 8, VK/share 120 → DO_P/E = 18·8 = **144 Kč**; DO_P/VK = 1.4·120 = **168 Kč**.
- Advantages: only method based mainly on market data; respects relation to environment (relativity); bypasses income-method problems. Income and market approach are in principle equivalent → should give same result; if not, analyse differences. Trade-offs: simplicity vs difficulty; objectivity vs subjectivity; dispersion of multiples.
- **Uzenka (09, transactions)**: Uzenka ROE 14.7 %, equity share 51 %, growth 10 %. Peer set A, C, F, G (similar ROE 13–16 %, VK share 43–50 %, growth 7–10 %); excluded B (ROE 5 %, VK 82 %), D (ROE 25 %, VK 21 %), E (VK 90 %). Avg P/E 9.81, EV/EBITDA 10.30 (EV = paid price for VK + úCK).
  P/E: 9.81 × EAT 10 569 = 103 698 + neprovozní 18 642 = **122 340**. EV/EBITDA: 10.30 × 20 526 = 211 476 − úCK 45 910 = 165 566 + 18 642 = **184 208**.

## 6. Asset-based valuation (06_Majetkové)
Starting point = balance sheet: Σ individually valued assets − Σ individually valued liabilities = **Hn**.
1. "What did we pay?" → historical prices → **účetní hodnota** (book value) = auxiliary.
2. "What would it cost to acquire now?" → current replacement prices → **substanční hodnota** (narrow sense). **Plná** (full rebuild of whole firm incl. intangibles) vs **částečná** (only cost-valuable assets); brutto SH vs netto SH (after debts). Uses: complex valuation, part of it, supporting value, **goodwill estimate = výnosová hodnota − substanční hodnota**.
3. "What would we get by selling off?" → **likvidační hodnota** = + sale proceeds − selling costs (brokers) − liquidation costs (liquidator, severance, closing operations) − taxes; time value if liquidation lasts long. Voluntary vs forced. Uses: **lower limit of value**; decide **sanace vs likvidace**.

## 7. Summary valuation (07_Souhrnné)
Problem: multiple methods, different results (UK retailer example: book 33; SH 40–50; DCF 172–278; capitalised earnings 100–185; TP companies 141–389; transactions 181–318) → how to conclude?
- Czech practice = weighted average (Janka Radotín: LH 1 002 Kč × 0.15, TP 500 × 0.35, DCF 560 × 0.50 → 600 Kč) → **WRONG** (here LH > DCF so LH should rule).
- Firm states by relation of income vs asset values:
  a) **Prosperující**: výnosová hodnota = SH + intangibles incl. goodwill (VH > SH).
  b) **Před restrukturalizací**: LH < VH < SH hmotných aktiv; market value of intangibles = 0.
  c) **V likvidaci**: VH < LH; intangibles = 0 → value = LH.
- Functions: účetní = auxiliary; **LH = lower limit**, basic valuation for non-perspective firms; **SH** = auxiliary only (exception: strategic partner + fundamental change of activity → investment value); **full SH = upper limit**; **DCF = basic method for perspective firms**; **TP = verification** of income value, weight depends on data reliability & dispersion of multiples.
- German practice (% of cases, total / audit): capitalised earnings 39 / 80; DCF 34 / 4; TP 13 / 4; stock price 6 / 1; SH 5 / 3; LH 2 / 8; combined 1 / –.
- Recommendations: ≥ 2 methods, chosen according to value basis (reconciliation); use **intervals/scenarios/sensitivity**; **final value at level of one method, others frame it; do not average**. E.g. result = DCF, check it lies within bounds of asset values and TP.
- IT firm example (intervals): TP P/S high (market expects more profit from sales than firm has); P/E supports DCF; if future profitability/survival uncertain and valuable saleable assets exist → result = LH.
- **Uzenka (09)**: DCF 164 542; P/E 122 340; EV/EBITDA 184 208; UH 71 861; SH 126 000; LH 85 400. → firm prosperous (DCF > SH > LH); result = **DCF**; TP frames it (P/E below, EV/EBITDA above DCF); **GW = 164 542 − 126 000 = 38 542**. If SH = 240 000 (> DCF) → before restructuring, intangibles 0, still VH result, SH = upper limit. If LH = 240 000 (> DCF) → liquidation more valuable → value = LH.

## 8. Typical errors in a DCF report (Domácí studie II, Houstička s.r.o., corrected)
Inputs: tax 21 %; non-operating = cash above 6 000 + all securities (DFM, KFM); rf 2 %, loan 4 %, nVK 14 %, WACC 11 %; phase 2 rI 14 %, g 2 %.
1. **PK included all OA** (incl. short-term securities and excess cash) → wrong. Correct: `PK = zásoby + pohledávky + MIN(peníze; 6 000) − krátk. neúročené závazky`.
2. **Sign of DM investment**: expert used ΔDM − O; correct `Ib = −(ΔDM + O)`.
3. ΔPK formula fine but inherits error 1.
4. Discount rate WACC (not nVK 14 %) = correct for entity. But WACC 11 % implies ~28 % debt share vs actual ~3–4 % → inconsistent (consistent WACC ~13.6 %), overvalues.
5. **Parametric PH used (1 + g/rI)** → must be **(1 − g/rI)**.
6. **PH discounted with exponent 5** for a 4-year phase → must be **T = 4**.
7. Debt deducted = only interest-bearing loan (11 000); trade payables are already in PK. Non-operating = DFM 2 750 + KFM 3 000 + cash over limit 9 779 = 15 529 (use MAX(·;0)).
8. Plan weaknesses: cash in one year below operating limit; interest in base year inconsistent with 4 % × debt; financial income not in KPVH (correct). rI 14 % ≪ planned rK ~29 % (input inconsistency).
General checklist: entity ↔ WACC ↔ úCK deducted ↔ FCFF without interest; equity ↔ nVK; investments from K table; tax on KPVH not accounting tax; KPVH_T+1 = KPVH_T(1+g); g ≈ long-run market growth; rI not below ik long-run, and far above ik only with lasting competitive advantage; non-operating assets added; no double counting of cash.

---

## 9. Real estate (1FP305, Podškubka)
**Nemovité věci** (OZ 89/2012, §498): pozemky and podzemní stavby with separate purpose + věcná práva k nim + rights declared immovable by law; things that are not part of land and cannot be moved without damaging their substance. Everything else movable.
Three questions: Is it immovable? Is it part of land (**superficies solo cedit** since 2014)? Is it registered in KN?
Immovables: (1) pozemky (parcels in KN); (2) underground structures with separate purpose (wine cellars, metro); (3) **jednotky** (flats/non-residential units incl. share in common parts); (4) rights declared by law (**právo stavby**); (5) things not part of land and not movable (vodní díla); (6) buildings on others' land owned by different owner before 1. 1. 2014.
**Katastr nemovitostí (KN)**: public list of data on immovables (inventory, description, geometric position, rights). Registered: parcels; buildings with č.p./č.ev. not part of land/právo stavby; buildings without number if main building & not minor; units; právo stavby; others by law; also rights (věcná břemena, zástavní práva). Not registered e.g. roads (as buildings), vegetation. Access: nahlizenidokn.cuzk.gov.cz (free), ČÚZK remote access (paid), Czech POINT. Entries: **vklad** (constitutive: ownership, právo stavby, věcné břemeno, zástavní, předkupní právo — creation/change/termination), **záznam**, **poznámka**, oznámení změn. **List vlastnictví** contains owner, immovables, rights, restrictions (břemena, zástavy, předkupní), notes, **plomby** (pending proceedings), acquisition titles, **BPEJ** (soil quality units).
**Value factors**: land — location, area, use, stage of zoning (územní plán), intensity of use, shape & slope, utilities, environmental burden. Flats — location, construction, orientation & floor, area, equipment & layout, accessories. Houses — location, construction, age & running costs, standard, usable area, plot size. Offices — location, construction, equipment, layout, parking, **tenants & leases**. Halls — location, construction, floor load capacity, office share, type/use.
Rental yield (annual rent/price) CZ ~4–5 % recently (Praha lowest ~3.3–4.8 %, Ústecký highest).

Methods: **porovnávací** (comparables), **výnosové** (direct capitalisation, ± over/underrent, term & reversion, hardcore & layer/top slice, DCF), **nákladové** (historical vs current costs: reprodukční, náhradové, alternativní; rozpočtová metoda, agregované položky, THU), **reziduální** (development land).

**Comparison method**: compare with recently sold similar properties; direct or indirect (coefficients). Needs enough offers/transactions nearby.
- Selection: many comparables → narrow; few → widen. Repeated offers of same property: complete info, take lowest price. Never use the subject's own price as comparable. New search each valuation (market moved >10 % p.a.). Less similar offers = learning aid (e.g. original-state flats advertised ~85 % of new builds).
- **K-coefficients** homogenise the sample for main value factors (flat: location, layout, position in house, standard, running costs, technical state, architecture, size). Criteria determined by differences; more criteria ≠ better; identical criterion across all comparables = useless. Interpretation per slide: comparable **worse** than subject → **k > 1**; comparable **better** → **k < 1**; same → 1 (adjusted comparable price = price × Πk). Offer→transaction coefficient: falls to ~0.8 in declining market, ~0.95 in rising. Values not tabulated (practice). Do sensitivity analysis. **Coefficient of variation should fall after adjustment and be ≤ 25 %.**
- Used for: flats, garages/parking, family houses, land (houses, gardens, agricultural), rents.

**Income method**: PV of future net rent after costs. Rent factors: location (area, building), space type, layout, technical state, service/energy costs.
- **Přímá kapitalizace**: `ČRN = nájemné/m²/měsíc × plocha × 12` (full occupancy, cleaned of service charges re-invoiced and VAT) − **náklady** = ztráty na nájemném/neobsazenost (% revenue) + daň z nemovitostí a pojištění (absolute) + provoz a správa (abs. or %) + opravy a údržba (abs. or %) + **obnovovací náklady / kapitalizovaná amortizace** (+ ground rent, easements) = **čistý roční výnos (ČRV)** / kapitalizační míra = value. Costs ≠ past expenses; = reserve for future expenses/lost income. Analyse market vs contract rent, currency, fixed/indefinite term, indexation, service charges, VAT, **rent-free**, **fit-out contribution**. Only for stable net income and yield.
- Obnovovací náklady estimated: % of revenue; past costs; % of time value of building; **časová hodnota stavby × fondovatel** `i/((1+i)^n − 1)` (i = cap rate, n = remaining life).
- **Overrent/underrent**: value at market rent (perpetuity) ± PV of difference (contract − market rent) over remaining lease term.
- Yield/discount rate derived from comparable properties' income vs price.
- Pros/cons: direct cap simple, standard commercial, only stabilised; ± over/underrent shows value at market rent and contract effect, still not fully variable CF.

**Cost method**: `časová hodnota stavby = reprodukční hodnota − opotřebení` + pozemek (comparison) + venkovní úpravy (lump % of time value).
- Reprodukční hodnota = cost to build same/very similar property at valuation date without wear. Methods: **rozpočtová** (detailed budget, attachment of SoD), **agregované položky**, **THU** (one unit represents the building: m³ obestavěného prostoru, or m² floor area).
- **Opotřebení**: physical wear + functional obsolescence + defects + external effects; depends on total life (technical vs economic) and age. Global: **lineární** `o = 100·s/c`; **kvadratická** `o = 100·(s/c)²`; **semikvadratická** (average) `o = 50·(s/c)·(1 + s/c)` [s age, c total life, o in %]. Analytical: per construction element `100 × A (podíl) × B (stáří) / C (životnost)`, summed. Cost method: cost to bring to faultless state.
- **Example RD**: age 10, life 80, OP = 79.76 (roof: 1.95/2 × 81.81) + 402.51 = 482.27 m³ × 8 230 Kč = **3 969 082** RH; o = 50 × 0.125 × 1.125 = 7 % → **3 691 246** časová hodnota; + 5 % outdoor works = **3 875 809** (+ land).
- Factors of cost value: location (labour & material prices), building type, construction/material, layout, standard, size.

**Residual method** (land with (re)development potential, or built-up with building worth demolishing):
`Hodnota pozemku = hodnota nejlepšího a nejvyššího využití po dokončení − náklady na výstavbu (demolice, ekologická zátěž, stavební, vedlejší, finanční, marketing, poradenství, …) − zisk developera`.
- Developer profit = **required** (not realised) profit, % of costs or of revenues; rises with project risk.
- Slide example: plot 13×40 = 520 m² built-up × 2 floors = 1 040 m² floor area × 75 % = 780 m² sellable × 80 000 Kč = 62.4 mil; costs 780 × 50 000 = 39 mil (63 %); profit 15 % revenue = 9.36 mil; **land = 14.04 mil (22 %)** = 11 250 Kč/m² land, 18 000 Kč/m² floor area.
- Simple example: GDV 100 mil; demolition 2.5; ecology 25; construction 40; other incl. finance 10 % × 40 = 4; profit 15 % × costs 71.5 = 10.725 → **17.78 mil**.
- Seminar (13_Reziduální, Hostivař; choose HBU among houses / supermarket / production hall): value of HBU by perpetuity: ČRN − (správa 2 % ČRN + opravy 0.5 % RH + ztráty 10 % ČRN + RH × fondovatel (i 7 %, n 40 → 0.005)) = ČRV / 7 %. Costs: demolition 1 000 Kč/m² built-up area; construction = RH (m³ × KSO price); vedlejší 10 %; **interest simplified = costs/2 × 3 % × 2 yrs** (100 % loan, average balance half); profit 20 % of total costs incl. interest. Variant B supermarket: ČRN 6.75 mil; RH 41.58 mil; ČRV 5.52 mil → value 78.91 mil; costs 3.327 + 41.58 + 4.158 = 49.07 + interest 1.47 = 50.54; profit 10.11 → **land 18.27 mil**. HBU = variant with highest residual land value that is legally permissible (územní plán), physically possible, financially feasible.
- Pros: tied to real-estate, construction and financial markets; mimics developer (likely buyer); no black box; implicitly covers all value factors; transparent; also tests project feasibility. Limits: wrong HBU definition; reflects demand only (not supply); **very sensitive to inputs; volatile result**.
- Relation: market valuation vs valuation by price regulations (cenové předpisy, vyhláška) — distinct.

## 10. Movables (Dohányos)
5 questions: **Why** (most important: purpose → value category → method → result), **what**, **as of when**, **deadline**, **fee** (pure price competition of valuers → low quality).
Price is not an inherent property; valuation = estimating subjective valuations of potential buyers → simulate buyer ("find them and ask how much they'd pay"). Result = **range**.
Market value (IVS) as in §1 + HBU = most probable use that is physically possible, legally permissible, financially feasible, gives highest value; market without non-market restrictions; excludes transaction costs and transaction taxes.
Non-market levels: **likvidační** (violates "willing seller, no compulsion"); **investiční** (violates "informed, prudent" — specific party); **spravedlivá / fair value** (valid only for the parties, non-transferable); **value in use / hodnota stávajícího využití** (violates "highest value"). Almost everything has a liquidation value (sometimes negative), most things a market value, only some a cena obvyklá.
**In situ** (whole set sold in one contract: real estate + movables + stock) vs **ex situ** (atomised, item by item). Price level: end consumer vs dealer vs bulk sale; single piece → higher price; speed of sale; stays installed vs relocated; sale method (intermediary, auction); size of affected market; volume vs market size.
What to value (OZ): §498 movable/immovable; §505 **součást** (cannot be separated without devaluing); §508 machine fixed to registered real estate is not its part if reservation entered in public list; §510 **příslušenství** (ancillary thing of the owner for permanent joint use). Define subject per purpose (not only technical description); set as sum of items vs as a whole; installed incl. connections vs "franco rampa"; "list" vs "what I see" (valuer ≠ inventory commission). Date: inspection, balance-sheet date, other (retrospective → variants).
Data availability: transactions very poor for firms, good for real estate, depends for movables; offers: firms poor, real estate very good, movables very good / poor by type; dealer knowledge concentration: by type.

**Standard OM-1** (Dohányos, Šantrůček, ODHADCE 2/2014) procedure: analysis of task → primary docs → inspections → strongest link & further docs → market analysis → justified choice of approach/method → valuation → **reconciliation** → conclusion.
Approaches: administrative (accounting, oceňovací vyhláška); **nákladový** (rare for market value; used for going-concern firm valuation = real depreciation; náklady znovupořízení (reproduction) vs nahrazení (replacement)); **porovnávací** (**main** for movables; transactions hard to get; offer prices ≠ final); **výnosový** (technological lines; temporary annuity, economic life, end value, cap rate).
**USI Brno scheme**: pořizovací cena (PC = price + acquisition costs; acquisition costs mostly "can't be sold") → adjust → **nová (výchozí) cena VC** − amortizace ± srážky/přirážky for technical state = **cena časová CČ** ± **koeficient prodejnosti/likvidace** = **cena obvyklá (tržní) / likvidační**.
- `VC = PC × Ci × K × its` (Ci price index — market, ČSÚ CPI, NACE 3-digit; K FX conversion; its index of technical equivalence). Best from new-goods market.
- Lifetimes: **technická** (until irreparable limit state), **ekonomická** (keeps economic usefulness vs substitutes; property of thing & user, location), **morální** (works but not needed/fashionable/compliant; technical > moral).
- **Technická hodnota TH** = VTH (100 new, 90 after overhaul) − ZA (basic amortisation) ± PS (surcharge/deduction from inspection). `CČ = VC × TH/100`. CČ is not a true value level, just indicator.
- Amortisation curves: linear `ZA = (Z − t)/Z` (remaining-value share); empirical (Knoflíček, Bradáč, Makovec; USI tables by expected life); non-linear (Drozen); exponential `y = a − a·e^{−b(t−c)}`, ZA = 1 − y (parameters from points P0, P2, P3).
- **Koeficient prodejnosti KP**: from comparables `KP = CP_Si / CČ_Si` (achieved sale price / their time price); `CO = CČ × KP`.
- Questions/weak points: is new price for identical item (technical progress)? exact index? which curve? technical state in Kč? where to get KP (used-goods market)?
**Direct market comparison** (single-criterion): collect price samples of same type/nearest equivalent incl. new price (ads; more is better); market order CZ → neighbours → EU; **prices without VAT**; adjust samples so state matches age/mth/km; fit **exponential trend** price vs age (or km, mth), read equation, plug subject → time price; adjust to actual technical state; average results. (John Deere tractor example: by age y = 2386.9·e^{−0.079x}, R² 0.34; by mileage y = 2654.1·e^{−0.104x}, R² 0.87 → mileage better explains price.) Sources: ads, bazaars, dealers, auctions (real prices), databases (Eurotax Glass's, Lectura, infotax); databases give "yesterday's" prices.
Requirements on valuation: purpose, value level, identification, method choice, data, valuation, interpretation (range, which market, VAT), attachments; **completeness, internal consistency, transparency, repeatability, independence & impartiality**.
Common errors: formalistic use of procedures; blind use of accounting data (PC, year); unrealistic life; value after end of life; flat KP without justification; perpetuity in income valuation of movables; wrong discount/cap rate.

---

## 11. Formula sheet (memorise)
```
FCFF = KPVH + O − ΔPK − (ΔDM + O) = KPVH − ΔK
Hb   = Σ FCFF_t/(1+WACC)^t + PH/(1+WACC)^T
PH_Gordon = FCFF_{T+1}/(WACC − g)
PH_param  = KPVH_T(1+g)·(1 − g/rI)/(WACC − g);   mi = In/KPVH = g/rI
Hn   = Hb − úCK (k datu) + neprovozní majetek
WACC = nCK(1−d)·CK/K + nVK·VK/K;   nVK = rf + β(Rm − rf) [+ premium]
K    = DM_pn + PK_pn = VK + úCK − neprovozní aktiva
PK_pn = peníze_pn + zásoby + pohledávky − krátk. neúroč. závazky + ČRA − ČRP
rK   = KPVH_t / K_{t−1}
Tržby growth index = index trhu × index podílu
Equity multiple: Hn = násobitel × ukazatel;  Entity: Hn = EV/EBITDA × EBITDA − úCK
GW   = výnosová hodnota − substanční hodnota
Opotřebení: lin 100·s/c; kvadr 100·(s/c)²; semikvadr 50·(s/c)(1+s/c)
Fondovatel i/((1+i)^n − 1);  zásobitel (1−(1+i)^−n)/i;  perpetuita CF/i
Přímá kapitalizace: (ČRN − náklady)/i
Reziduální: GDV − náklady (vč. úroků) − zisk developera
Movables: VC = PC·Ci·K·its;  CČ = VC·TH/100;  CO = CČ·KP
```

## 12. Likely exam questions (practise)
1. Compute FCFF from KPVHD, O, DM/PK table; both formulas.
2. PH by Gordon and parametric; explain equivalence and why growth adds value only if rI > WACC.
3. Full Hb → Hn incl. non-operating assets; correct discount exponent for PH.
4. K from assets and liabilities; classify items as operating/non-operating.
5. Which items to remove from provozní VH to get KPVH.
6. List the 6 value drivers; how to forecast sales (market × share) and PK (days of sales).
7. Multiples: compute partial valuations; equity vs entity; peer selection criteria; adjustments (control premium, marketability, synergies).
8. Define tržní hodnota (IVS) vs cena obvyklá vs investiční / objektivizovaná hodnota; Kolínská škola functions.
9. Asset values: UH, SH (full/partial, brutto/netto), LH (voluntary/forced) and their function in summary valuation; 3 firm states; why not average.
10. Find errors in a given DCF (see §8).
11. Real estate: opotřebení semikvadratic; časová hodnota; direct capitalisation with costs and fondovatel; residual land value; k-coefficient interpretation; KN entries.
12. Movables: USI scheme, KP, types of lifetime, in situ vs ex situ, non-market values.
