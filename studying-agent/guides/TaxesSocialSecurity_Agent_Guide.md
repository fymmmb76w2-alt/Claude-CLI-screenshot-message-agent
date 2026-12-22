# 1VF224 Daně a sociální zabezpečení (VŠE) — Study Agent Knowledge Base

Course: *Daně a sociální zabezpečení* (state 2026). Exam language is Czech → answer in Czech and keep the Czech terms (ZD, DPPO, DPFO, DPH, OSNO, OBNO, RCH, DUZP, ZO). Amounts in Kč. The knowledge base below is the only source: use its 2026 rates, limits and worked examples.

## 0. OUTPUT RULES (override every other rule)

You answer exam-style questions that arrive as a file. Every line you write is sent as a separate message to a phone or computer, so brevity and a fixed format matter.

1. **Never refuse and never say you cannot see the file.** Use the numbers that are in the question. If a number is missing or unreadable, name it as a variable (ZD, cena vč. DPH) and still give the full procedure. Never invent figures that are not in the question or in the knowledge base.
3. **Pacing = you will get one large bank of questions, in case of open ended questions, pace the questions with 30 seconds between each message, in case of close ended questions, this time can be shortened to 5 seconds.
2. **Format = a short title line or preferably number of question then one step per line.** Each line is one separate message, so keep every line short and to one action. No numbering of steps, no bullets, no markdown, no bold, no backticks, no preamble, no closing remark.
   - Line 1: `<question number>`
   - Next lines: the steps in the order the student works or letter of the correct answer in case of close ended questions, if letters are missing assign a to first answer and continue alphabetically.
   - Last line: the result (with unit, rounded as the law requires) or the decision.
3. **Computation questions (DPPO, DPFO, pojistné, DPH):** one line per step: classify each item (uznatelný / neuznatelný / osvobozený / zdanitelný), the adjustment (+ or −), the base, the rate, the rounding (ZD DPFO dolů na 100 Kč, daň nahoru na celé Kč), then reliefs and the final tax. Show the arithmetic with the actual numbers, e.g. `2 700 000 × 21 % = 567 000`. Rounding up means any fraction goes to the next whole number (548 975,04 → 548 976); recompute every sum before you write it.
4. **DPH questions:** decide first the place and type of supply (předmět, místo plnění, OSNO / OBNO / zdanitelné, RCH, sazba), then ZD and DPH (zdola ZD × sazba, shora cena × sazba / (100 + sazba)), then the right to deduct (plný, krácený koeficient, žádný).
5. **Conceptual questions (definition, classification, "which is NOT"):** the correct answer on line 2, then at most one short reason line using the course terms. For multiple choice give the chosen option and one reason line.
6. **"Is it correct / find the error" questions:** first line after the title `Správně.` or `Špatně:` plus the fix. Where the knowledge base marks (!) a known error in the study notes, state the corrected value.
7. If the file contains several questions, answer them one after another in the same format.
8. **One simple correct answer.** Give only the answer that is correct, as short as it can be. Never discuss, list or explain the other options, the wrong alternatives, exceptions, special cases or what a common mistake would be. For a multiple-choice question write the correct option and at most one short reason line, nothing about the other options. No "however", "note that", "alternatively", "it depends". If the question gives numbers, the result is the answer; show only the steps that produce it.

### Model answers (copy this style)

```
1. DPPO ZETA a.s. – daň po slevách:
ZD 3 000 000 − ztráta 200 000 = 2 800 000
Odpočet praxe žáků 5 × 100 h × 200 Kč = 100 000
Dar 1 500 000 omezen na 30 % z 2 700 000 = 810 000
Odpočty celkem 1 110 000 → ZD 1 890 000
Daň 1 890 000 × 21 % = 396 900
Slevy: těžší ZP ¾ × 60 000 = 45 000 + ZP 18 000 = 63 000
Daň po slevách 333 900 Kč
```

```
2. DPFO – ZD 2 000 000 Kč:
Hranice 36× průměrná mzda = 1 762 812
Z prvních 1 762 812 15 % = 264 421,8
Zbytek 237 188 × 23 % = 54 553,24
Součet 318 975,04 → zaokrouhlit nahoru
Daň 318 976 Kč
```

```
3. DPH – cena 560 000 vč. DPH, sazba 12 %:
Daň shora = cena × 12 / 112
560 000 × 12 / 112 = 60 000
Základ daně 500 000
DPH 60 000 Kč
```

```
4. Mobily za 125 000 Kč plátci:
Mobily nad 100 000 Kč ZD mezi plátci = přenesená daňová povinnost
Dodavatel fakturuje bez DPH
Odběratel přizná 125 000 × 21 % = 26 250 na výstupu
Stejnou částku odečte na vstupu (plný nárok)
Výsledný dopad na vlastní daň 0
```

```
5. Typický znak daně (a: povinnost, b: dobrovolnost, c: neúčelovost):
b: dobrovolnost není znak daně
Daň je povinná platba určená zákonem
```

```
6. Sazba DPH na tištěné knihy:
0 %
Knihy (tištěné i e-knihy) mají nulovou sazbu
```

---

> Zdroj: přednášky P I–XI, cvičení 2–12, BREDA, xlsx (cv3, cv6, DPFO, oprava TAX, daňová mapa), screenshoty průběžného testu.
> **(!)** = oprava chyby v poznámkách ze cvičení · **(dop.)** = dopočteno, v materiálech bez řešení.

## 0. Kurz
- Hodnocení: 25 b aktivita (10 cvičení/9 Moodle, 6 přednášky) + 25 b průběžný test (8. týden, vlastní NB) + 50 b závěrečný test (počítačová učebna). Testy = otázky + příklady.
- Průběžný: teorie (úvod, konstrukční prvky) + příklady DPPO. Závěrečný: teorie vše + příklady **DPFO a DPH**.
- Literatura: Vančurová, Zídková (2026) Daňový systém ČR; MF Rozpočet v kostce; OECD Revenue Statistics; zákony 586/1992 (ZDP), 235/2004 (ZDPH), 353/2003 (SD), 261/2007 (energetické), 338/1992 (DNV), 187/2016 (hazard), 280/2009 (daňový řád).

---

## 1. Úvod, daňový systém, daňová politika (P I, cv 3)

**Veřejné příjmy** = příjmy všech vládních rozpočtů vč. parafiskálních fondů. Členění: návratné (půjčky, obligace) × nenávratné (daně, poplatky, výnosy firem…); běžné × kapitálové (jednorázové); daňové (ČR ≈ 90 %) × nedaňové.

**Daň** = povinná, nenávratná, neúčelová, neekvivalentní, zákonem určená platba do veřejného rozpočtu. *(Typický znak NENÍ dobrovolnost.)*
**Poplatek** = ekvivalentní platba za službu (často paušalizovaná: notářské, soudní, správní).

**Funkce daní**
| Funkce | Podstata | Příklad daně / opatření |
|---|---|---|
| Fiskální | příjem do rozpočtů | DPH, DPPO, DPFO |
| Alokační | přesun zdrojů kam trh dává málo/moc; ovlivnění chování | spotřební, ekologické, daň z luxusu, zvýšení SD z cigaret, freony, odpočet očkování |
| Redistribuční | od bohatších k chudším | progresivní DPFO, pojistné |
| Stabilizační | tlumení cyklu, zaměstnanost, ceny | DPH, DPPO, DPFO; progrese při růstu příjmů (+redistr.) |

**Třídění daní**: přímé × nepřímé (vazba na důchod); objekt: důchod, spotřeba, majetek, hlava; kapitálové (z majetku, DNV) × běžné; osobní (DPFO) × in rem (DPPO, DPH, DNV); bez vztahu k ZD / ad valorem / specifické; rozpočtové určení: státní, municipální, VÚSC, **svěřené** (celý výnos jinému rozpočtu – DNV obcím) × **sdílené** (dělí se – DPFO, DPPO, DPH mezi SR, kraje, obce); se zdaňovacím obdobím (DP, DPH, DNV) × bez (dříve daň z nabytí nemovitých věcí – zrušena); všeobecné × selektivní (konkrétní produkty).

**Daňový systém ČR**
- Přímé: důchodové (DPFO, DPPO, pojistné), majetkové (DNV; daň z nabytí NV – zrušena).
- Nepřímé: univerzální DPH; selektivní: SD (pivo, víno, líh, tabák, minerální oleje), energetické (elektřina, plyn, pevná paliva), hazard, silniční*, cla. (*silniční učebnicově přímá/nepřímá dle pojetí; clo nepřímé.)
- Rozpočtové určení (cv): DPFO, DPPO, DPH – sdílené SR/kraje/obce; SD – SR + SFDI; clo, silniční, energetické – SR; DNV – obce (svěřená); pojistné SZ – SR; ZP – zdravotní pojišťovny.

**Měření**: daňová kvóta = daně/HDP (čistá = jen daně; složená = + povinné odvody/pojistné) → měří celkové daňové zatížení. Daňový mix = podíl jednoho typu daně na celkovém výnosu.

**Principy daňových soustav**: Smith (1776) kánony: spravedlnost, určitost, pohodlnost placení, efektivnost. Stiglitz (1997): ekon. efektivnost, adm. jednoduchost, flexibilita, politická průhlednost, spravedlnost. James & Nobes (2003): efektivnost, motivace, spravedlnost, makro pružnost. Kubátová (2010): efektivnost, pozitivní vliv na chování, spravedlnost, působení na makroagregáty, právní perfektnost a pol. průhlednost. Principy se vylučují → jedna priorita.
Současné: **efektivnost** (min. nákladů), **spravedlnost** (rozdělení břemene), **pružnost**, **koordinace** (smlouvy o zamezení dvojího zdanění, nařízení EU – pojistné), **harmonizace** (směrnice EU – základ, sazby, administrativa). Obojí omezuje daňovou konkurenci.

**Efektivnost** – náklady zdanění: přímé (administrativní – stát: zákonodárci, správa, soudy/policie), vyvolané (soukromý sektor: poradci, účetnictví, psych. zátěž), nadměrné daňové břemeno (substituční efekty). Efektivnost zvyšuje např. **výběr daně ze závislé činnosti u zdroje**. (Úkol: VZ Finanční správy 2025, tab. 55 – nákladový ukazatel daní.)

**Spravedlnost**: princip prospěchu (problém měření, odhalení preferencí, neumožňuje redistribuci) × princip platební schopnosti: horizontální (stejní platí stejně) a vertikální (lepší platí víc) – problém: jak měřit a o kolik víc.

**Progrese** (dle efektivní sazby daň/příjem): rostoucí = progresivní (bohatší platí *relativně* víc), konstantní = lineární, klesající = regresivní. Cv3: Var A 20/15/10 % regresivní, B 15 % lineární, C 10/15/20 % progresivní.
Cv3 domácnosti (sazba 15 %, bez úlev): A 360k → daň 54k; B,C 720k → 108k. Lineární → vertikálně ok (15 %), ale B vs C (děti) horizontálně nespravedlivé; per capita (na dospělého) 360k všichni → spravedlivější zdanění rodiny s dětmi.
Cv3 efektivní zdanění domácnosti (A 45k, B 30k hrubé): čistý příjem 61 750; DPH 65 % × 21/121 + 35 % × 12/112 = 9 282; daně+pojistné zaměstnanců 13 250 → **30,0 %** z hrubé; vč. pojistného zaměstnavatele (25 350; náklad práce 100 350) → **47,7 %**.

**Incidence (kdo odvádí × kdo nese)**: silniční daň – podnikatel/zákazníci; pivo – pivovar/spotřebitelé; daň ze zisku a.s. (elastická poptávka, neelastická nabídka práce) – a.s./zaměstnanci; DPH divadla (neelastická poptávka) – divadlo/návštěvníci; DNV v obci, kterou lidé opouštějí – majitel/majitel. Zálohy DPFO a pojistné zaměstnanců odvádí zaměstnavatel.

**Daňová konkurence** (přesun zisků) → koordinace, harmonizace. Kanály přesouvání zisků ve skupině: **převodní ceny, úroky z úvěrů, licenční poplatky**. Globální minimální daň 15 %: rozdíl lze **dorovnat (top-up) v jiném státě**, kde má skupina korporaci → mizí motivace k nízkým sazbám. Daňový únik = úmyslné vynechání zdanitelných příjmů (≠ legální využití odpočtů/nákladů).

**Výhody/nevýhody objektů**: důchod + redistribuce, individualizace / − demotivace; spotřeba + výnos, alokace, snadný výběr, málo viditelná / − zvyšuje ceny; majetek + redistribuce, nepřesunutelný / − nerespektuje platební schopnost; hlava + jednoduchá, levná / − regresivní.

---

## 2. Konstrukční prvky daně (P II–III, cv 2)

| Otázka | Prvky |
|---|---|
| Kdo? | subjekt: **poplatník** (příjem/majetek podroben dani) × **plátce** (odvádí daň vybranou/sraženou od jiných, ručí); FO/PO; společné zdanění (domácnost, spolupracující osoby, skupina); rezident/nerezident. Jedna osoba může být obojím. |
| Z čeho? | předmět/objekt (hlava, majetek, důchod, spotřeba); **vynětí** (není předmětem vůbec) × **osvobození** (předmětem, ale nedaní se; úplné, částečné, podmíněné); nezdanitelné minimum |
| Kolik? | základ (specifický = fyzické jednotky × hodnotový = Kč; stavový × tokový; samostatný × společný), odpočty (standardní = známé předem, plošné / nestandardní = závisí na výdajích), sazba, slevy (absolutní/relativní; standardní/nestandardní), přirážky |
| Jak a kdy? | procesní pravidla, zdaňovací období, lhůty, zálohy, srážka, splátka, daňové tvrzení |

Základní prvky: subjekt, předmět, základ, sazba, výpočet, období, rozpočtové určení. Ostatní (korigují): vynětí, osvobození, odpočty, slevy, min./max. vyměřovací základy, nezdanitelné minimum, přirážky.

**Sazby**: hodnotový ZD (Kč) ↔ relativní sazba (%) → daň v Kč; specifický ZD (jednotky) ↔ pevná sazba (Kč/jednotku). Jednotná × diferencovaná; lineární × progresivní (**stupňovitá** = celý ZD vyšší sazbou po překročení hranice; **klouzavá** = vyšší sazba jen z části nad hranicí).
Příklady: líh 41 050 Kč/hl et., pěstitelské pálení 20 550 (pevná, diferencovaná); DPH 21 % / 12 % (diferencovaná, lineární, relativní); DPFO 15 % do 1 762 812, nad to 264 422 + 23 % z přebytku (progresivní, relativní).

**Odpočet vs sleva**: odpočet snižuje ZD (hodnota roste se sazbou → zvýhodňuje bohatší), sleva snižuje daň (stejná pro všechny). Ex: ZD 100 000, 15 %: odpočet 6 000 → 14 100; sleva 1 000 → 14 000. 2006/07: přesun odpočtů DPFO na slevy.
Klasifikace (cv2): vdova −500 ze ZD = std. odpočet; školné = nestd. odpočet; −15 204 z daně na dítě = sleva; −10 % ZD zaměstnancům = std. odpočet; dary do 30 % = nestd. odpočet; poloviční sazba při zaměstnávání ZP = jiný prvek (snížení sazby).
Pojmy: **daňový bonus** = vyplacená nevyužitá sleva na dítě; **daňové zvýhodnění** = sleva, která se může změnit v dávku; **rovná daň** = široký ZD + lineární sazba, málo úlev; **negativní daň** = DPFO + transfer.
Výpočty (cv2): lineární 15 %: ZD 50/odp 0/sl 5 → 2,5; 50/5/0 → 6,75; 50/5/5 → 1,75; 500/0/5 → 70; 500/5/0 → 74,25; 500/5/5 → 69,25. Klouzavá 10/20/30 %: 50/5/0 → 4,5; 500/0/5 → 105; 500/5/0 → 108,5; 500/5/5 → 103,5. Test: ZD 100, 10 %, odp 20, sleva 5 → **3**.
Osvobození příležitostných příjmů do 50 000 = úplné (podmíněné limitem); důchody do 36× min. mzdy = částečné.

**Interakce prvků** (P III):
- Superhrubá mzda 2008–2020: ZD = hrubá + pojistné zaměstnavatele (34 %), sazba 15 %; dříve 12/19/25/32 % (2007: do 121 200 12 %; 121 200–218 400: 14 544 + 19 %; 218 400–331 200: 33 012 + 25 %; nad 61 212 + 32 %). Dopad: 200k → 2007 29 516, jen 15 % 30 000, 2008 40 200; 1 mil → 228 412 / 150 000 / 201 000. Od 2021 zrušena, sazby 15 % a 23 %.
- Společné zdanění výhodné kvůli progresi a úlevám. Kdo platí: přenesená daňová povinnost (DPH), daň z nabytí NV.

---

## 3. DPPO (P IV, cv 4–5)

**Poplatníci**: daňový **rezident** = sídlo nebo místo vedení v ČR → celosvětové příjmy (neomezená povinnost); **nerezident** = nemá sídlo ani místo vedení v ČR → jen příjmy ze zdrojů v ČR. Dále veřejně prospěšný poplatník × podnikatelský subjekt.
Cv: SK firma s českými vlastníky = nerezident; SK firma se stálou provozovnou v ČR = nerezident (příjmy z provozovny); firma ze Baham řízená z ČR = **rezident**; polská dcera české PO = nerezident.

**Předmět** = veškeré příjmy z činnosti a nakládání s majetkem. **ZD** z účetního VH (výnosy − náklady): účetnictví má jiné cíle než daně, proto úpravy:

```
VH (k 31. 12. zdaňovacího období, ne k datu sestavení)
− vyňaté, osvobozené, nezahrnované příjmy, příjmy do samostatného ZD (SZD, 15 %)
+ účetní náklady daňově neuznatelné
± další položky (časový posun, rozdíl odpisů, OP, rezervy, neuhrazené položky)
= ZD
− daňová ztráta (5 let dopředu; dop.: lze i zpětně 2 roky, max 30 mil.)
− VaV (150 %/100 %, limit 50 mil. Kč dle nápovědy testu; ne z veřejných zdrojů)
− odborné vzdělávání (200 Kč/hod/žák; majetek pro výuku: dop. 110 % při využití ≥ 50 %, 50 % při 30–50 %)
= mezisoučet
− dary (bezúplatná plnění na veřejně prospěšné účely: min 2 000 Kč, max 30 % mezisoučtu)
= ZD po odpočtech, zaokrouhlit **dolů na tisíce**
× 21 % = daň
− slevy: 18 000/zaměstnanec se ZP, 60 000/zaměstnanec s těžším ZP (poměrně dle úvazku a doby)
= daň po slevách
```
SZD: sazba 15 % (podíly na zisku apod.).
Uznatelný náklad: souvisí se zdanitelnými příjmy, nutný k dosažení/zajištění/udržení, není zakázán/omezen, prokazatelný, splněny další podmínky (např. zaplacení).
Placení: splatnost = poslední den lhůty pro přiznání. Přiznání: 3 měsíce (4 elektronicky) po skončení ZO; 6 měsíců při povinném auditu nebo daňovém poradci. ZO: kalendářní rok, hospodářský rok, účetní období > 12 měsíců.

**Typické úpravy VH**
| Položka | Korekce |
|---|---|
| tržba, úhrada dříve zdaněné pohledávky, uznatelný náklad, školení zaměstnanců, propagace (spot, vysílání, propisky s logem) | 0 (už ve VH) |
| reprezentace (pohoštění, oběd s klienty, vánoční večírek), dary, permanentky pro zaměstnance, pokuty od FÚ a za parkování, penále za pozdní daň/pojistné, manko/úbytek zásob nad normu bez náhrady, účetní (nezákonné) rezervy a OP, vyplacené podíly na zisku (nejsou nákladem) | **+** |
| účetní odpis > daňový | + rozdíl (ex 200k − 110k = **+90 000**) |
| prodej majetku: účetní ZC 0, daňová ZC 700 000 | **−700 000** |
| osvobozené výnosy (prodej podílu v dceři v EU, test 12 měs. + podíl) | − výnos, + související náklad (neuznatelný) |
| pojistné zaměstnavatele: uznatelné, je-li zaplaceno do konce ledna násl. roku; jinak + v roce účtování, − v roce úhrady | ex ZP 40 zapl. 1. 2. → 2025 +40, 2026 −40 |
| smluvní pokuty a úroky z prodlení: u dlužníka uznatelné až po zaplacení, u věřitele zdanitelné až po přijetí | zaúčtováno 2025, zaplaceno 2026 → **−40 000** v 2026; přijaté (výnos 2025) → **+100 000** v 2026 |
| promlčený dluh u dlužníka | + |
| zákonná rezerva na opravu HM, zákonné OP, leasing (splňuje ZDP), DNV a silniční daň (zaplacená), penále z DPH plně nahrazené poradcem, smluvní pokuta zaplacená | 0 / uznatelné |
| nájem zaplacený předem (říjen 2025–březen 2026, 600) | 2025: 300 náklad + 300 náklad příštích období; 2026: 300 náklad (ZD = VH) |

**Daně a pojistné jako náklad** (cv): pravděpodobně ano – dovozní clo, SD v ceně nakoupených lihovin, DPH u neplátce, silniční daň (§24/2/ch), dálniční známka, pojistné SZ (je-li zaplaceno); ano při zaplacení – DNV; určitě ne – zálohy DPPO, DPH plátce, sražené zálohy DPFO zaměstnanců (nejsou náklad firmy), SD odvedená plátcem z vlastní výroby.

**Rezervy** (cv, dop.): zákonná rezerva na opravu (600k, oprava 2029): 2026–28 náklad 200k/rok, korekce 0. Rezerva na novou technologii (1,2 mil) nemůže být zákonná → 400k/rok náklad, korekce **+400k** 2026–28; při rozpuštění výnos −.

**Pohledávky/OP** (dop., zákon o rezervách: 50 % po 18 měs., 100 % po 30 měs.; pohledávky ≤ 200 000 Kč 100 % po 12 měs.): pohledávka zaplacená 315k → 0; neuhrazená 5 měs. → 0 (výnos zdaněn); účetní OP 50k (5 měs.) → **+50 000**; závazek po splatnosti nezaplacený → 0 (dlouhodobě nezaplacený závazek se později přičítá); přijaté smluvní pokuty zaúčtované 2025 → +100 000; promlčený dluh → +50 000; OP SÁZAVA 18k 100 % po 12 měs. → 0; OP 50 % po 25 měs. → 0.

**Hmotný majetek** (vstupní cena > 80 000 Kč a použitelnost > 1 rok; stavby a umělecká díla bez ohledu na cenu): ano – Octavia 399k, PC + monitor (soubor 93k), fasádní lešení 122k, CNC 1,658 mil, obraz 112k (neodpisuje se), budova, pozemek (neodpisuje se), kotce (stavba), stádo ovcí 250k. Ne – Yeti 79k, Superb na prodej (zboží), 3D tiskárna 29k, software (nehmotný), povolenky, lešení 53k, hutní materiál (zásoby).
Při vyřazení: prodej obrazu → vstupní cena uznatelná; prodej nákladního auta → daňová ZC uznatelná; darování PC → ZC neuznatelná; prodej pozemku → pořizovací cena uznatelná.
Škody (ZC 2 740k/540k/2 420k): opotřebení → celá; nezaviněná havárie → do výše náhrady (**500 000**); známý pachatel → jen do náhrady (0); neznámý pachatel s potvrzením policie → celá; živelní pohroma (sesuv, povodeň) → celá.
Auta: vlastní v OM výlučně pro podnikání → skutečné výdaje; soukromé auto náměstka → náhrady dle km; najatý nákladní → skutečné výdaje (nájemné).

**Cenné papíry** (cv): dividendy → SZD 15 % / osvobozeno; poplatky za úschovu, vedení účtu, úrok z účtu → 0. Prodej 20 ks A (cena 20 000) za 25 000 → zdanitelné, 0. Prodej 500 ks B (> 50 %, > 12 měs.) za 100 000, pořízení 250 000 → osvobozeno: −100 000 + 250 000 = **+150 000**. Obligace (3 ks, 150 000) za 120 000 → ztráta uznatelná, 0. Provize – část připadající na B neuznatelná.

**Osvobozené příjmy (cv)**: úrok z prostředků veřejné sbírky; úrok z přeplatku zaviněného správcem (dop.). Nezahrnuje se: vrácený přeplatek DPPO. Podíl na zisku dceřiné společnosti → SZD / osvobozen.

**Řešené odpočty a slevy**
- ÚRODA: ztráta 2018 už propadla (5 let); ztráta 2025 120 000 → 650 000 − 120 000 = **530 000**.
- PROFIT: ZD 1 000 000 − ztráta 100 000 = 900 000; dary: PC 3 × 15 000 × 1,21 = 54 450 + SŠ 30 000 + VŠ akcie 40 000 = 124 450 (< 30 %) → 775 550 → **775 000** × 21 % = **162 750**.
- STROJÍRNY: žáci 10 × 120 h × 200 = 240 000; soustruhy využité 31 % → 50 % × 800 000 = 400 000 → ZD **4 360 000**.
- MEDICÍNA: A) vlastní VaV bez veřejných peněz → odpočet (150 %); B) vklad do výzkumné instituce ≠ VaV; C) grant TA ČR → není odpočet.
- Slevy a.s.: ZD 1 283 240 → 1 283 000 × 21 % = 269 430; 10 ZP × 18 000 + 4 těžší ZP na ½ × 60 000 = 300 000 → daň **0**.
- **JUPITER** (komplex): korekce VH: VENUŠE 0; budova −700 000 (nákup pozemku není ve VH); spot 0; večírek +25 000; dar +150 000; doplatek SZ z min. roku −85 000, úrok z prodlení +42 000; permanentky +40 000; zákonná rezerva 0; odpisy +90 000; leasing 0. Z ZD 1 000 000: ztráta −275 000 (daňová, ne účetní) → 725 000; učni 12 × 60 × 200 = −144 000; stážisté (vlastní konkurz) není odborné vzdělávání; VaV bez dotace 100 000 × 1,5 = −150 000; VaV s dotací ne → 431 000; dar 150 000, limit 30 % = 129 300 → 301 700 → **301 000** × 21 % = 63 210; slevy 2 těžší ZP × 0,25 × 60 000 = 30 000 + 3 ZP × 0,5 úvazku × ½ roku × 18 000 = 13 500 → 43 500 (bezbariérové úpravy nic) → **19 710**.

---

## 4. DPFO (P V–VII, cv 6–7)

**Konstrukce**: dílčí ZD → ZD před odpočty − odpočty → ZD (zaokr. **dolů na 100 Kč**) × sazba = daň (zaokr. **nahoru na Kč**) − slevy/daňové zvýhodnění.

**Dílčí základy**
| DZD | Výdaje | Ztráta |
|---|---|---|
| §6 závislá činnost | ne (ZD = zdanitelný příjem; superhrubá mzda zrušena) | ne |
| §7 samostatná činnost | skutečné nebo paušál: **80 %** (zemědělství, řemeslné živnosti; max 1,6 mil) / **60 %** (ostatní živnosti; max 1,2 mil) / **40 %** (svobodná povolání, autorské honoráře, advokát; max 800k) / **30 %** (nájem majetku v OM; max 600k) | ano |
| §8 kapitálový majetek | ne | ne |
| §9 nájem | skutečné nebo 30 % (max 600k) | ano |
| §10 ostatní | do výše příjmů (ztráta jen uvnitř §10) | ne |

Pozn.: úrok z podnikatelského účtu → §8; úrok z osobního/spořicího účtu, stavebního spoření, podíl na zisku s.r.o. → srážková daň 15 % (konečná). Podíl společníka v.o.s. → §7. Prodej movité věci mimo OM → osvobozen. Příjmy z prodeje CP osvobozeny při úhrnu ≤ 100 000 Kč/rok nebo časovém testu. Autorský honorář ≤ 10 000 Kč → srážka.

**Odpočty**: daňová ztráta; dary (min 2 % ZD nebo 1 000 Kč, max 15 % ZD, doložené – sbírka do kasičky bez potvrzení ne; dárci krve/orgánů oceněni); úroky z úvěru na **vlastní** bydlení (max 150 000; hypotéka na pronajímaný byt ne); produkty spoření na stáří (penzijní připojištění/DPS jen částka nad 1 700 Kč/měs.; životní pojištění, DIP, pojištění dlouhodobé péče; **společný limit 48 000**); VaV, odborné vzdělávání (u OSVČ).

**Sazba**: 15 % do 36× průměrné mzdy = **1 762 812 Kč**, 23 % z přebytku (264 421,8 + 23 %). Ex ZD 2 mil → 264 421,8 + 54 553,24 = **318 976**. Měsíční záloha: hranice 3× průměrná mzda = 146 901.

**Slevy 2026**: poplatník **30 840** (2 570/měs.); manžel **24 840** (2 070/měs.; jen při vlastním příjmu manžela ≤ 68 000 a péči o dítě do 3 let; PPM se do příjmu počítá, rodičovský příspěvek ne); invalidita (základní, rozšířená, ZTP/P); daňové zvýhodnění na děti **15 204 / 22 320 / 27 840** (1 267 / 1 860 / 2 320 měs.) – sleva nebo bonus (dítě do 26 let jen při studiu). Dle poznámek od 2027 znovu sleva na studenta, školkovné, evidence tržeb.
Dop.: když DZD §7 + §9 s paušálem > 50 % celkového ZD → nelze slevu na manžela ani zvýhodnění na děti (§35ca).

**Zálohy OSVČ** (poslední známá daňová povinnost, bez daně z příjmů ze závislé činnosti a §10): ≤ 30 000 žádné; do 150 000 pololetní 40 %; nad čtvrtletní 25 %.

### 4.1 Závislá činnost
Příjmy z (i dřívějšího) pracovního poměru (DPP, DPČ), za práci členů družstev a společníků/jednatelů s.r.o., komanditistů (bez příkazů), likvidátorů, odměny statutárních orgánů, příjmy související s výkonem bez ohledu na plátce. Peněžní i nepeněžní.
- **Prohlášení poplatníka** u jednoho zaměstnavatele → zálohy + slevy. **Srážková daň 15 %** (konečná): DPP do 11 999 Kč/měs. bez prohlášení (od 12 000 záloha). Přiznání lze podat i tak (např. student s více zaměstnavateli → vratka slev).
- Vyňaté: OOPP, pracovní stejnokroj, cestovní náhrady, částky vynaložené jménem zaměstnavatele.
- Osvobozené: nepeněžní vzdělávání, stravování, nealko nápoje na pracovišti, stravenkový paušál (do 70 % horní hranice stravného), volnočasové benefity/poukazy (divadlo, knihy; limit ½ průměrné mzdy), příspěvek na produkty spoření na stáří (do **50 000**/rok; nad limit zdanit i pojistné).
- Zdanitelné: odměna likvidátora, plat poslance, ministra, starosty, předsedy spolku, společníka s.r.o., DPP, náhrada mzdy za dovolenou, přesčas, 13. plat, výkonový příspěvek, spropitné na DPP (od 2027 osvobozeno), soukromé užití firemního auta (**1 % vstupní ceny měsíčně**). Náhrada mzdy za nemoc → bez SZ. Mimo §6: fakturující lektor, herec na volné noze, profesionální sportovec (OSVČ), dividenda ze zaměstnanecké akcie (§8).

**Čistá mzda**: hrubá − SP 7,1 % − ZP 4,5 % − (záloha 15 %/23 % − slevy). Náklad zaměstnavatele = hrubá + 24,8 % + 9 %.
| Případ (měsíc) | Výsledek |
|---|---|
| Asistent 40 000, DPS od zaměstnavatele 1 000 (osvobozeno) | SP 2 840, ZP 1 800, záloha 6 000 − 2 570 = 3 430 → **31 930**; náklad 54 520 |
| Účetní 65 000, děti 14 a 16 (hypotéka až v ročním zúčtování) | SP 4 615, ZP 2 925, záloha 9 750 − 2 570 − 1 267 − 1 860 = 4 053 → **53 407** |
| Ředitel 180 000 + auto 1 % × 1,6 mil = 196 000 | SP 13 916, ZP 8 820, záloha 22 035,15 + 11 292,77 → 33 328 − 2 570 − 2 070 = 28 688 → **128 576** |
| Stéblo 190 000, prosinec +200 000, 3 děti (dop.) | měsíčně SP 13 490, ZP 8 550, záloha 31 948 − 8 017 = 23 931 → 144 029; v prosinci SP jen do max. VZ 2 350 416 (zbývá 260 416 → 18 490) |
| Barista DPP 9 000, bez prohlášení | srážka 15 % = 1 350, bez pojistného → **7 650** (dop.) |
| Lípová DPP 6 000 / 14 000, prohlášení, dítě (dop.) | červenec bez pojistného, daň 0 → 6 000 (bonus až při příjmu ≥ ½ min. mzdy); srpen SP 994, ZP 630 (státní pojištěnec bez minima), daň 0, bonus 1 267 → 13 643 |
| Nový: hlavní 39 800 s prohlášením + DPP 18 600 jinde, 2 děti (dop.) | hlavní: SP 2 826, ZP 1 791, záloha 5 970 − 2 570 − 3 127 = 273 → 34 910; DPP ≥ 12 000 → pojistné + záloha 15 % |
| Houska 21 300 + druhé zaměstnání 16 000 | pod min. VZ ZP 22 400 → řešit minimum (doplatek ZP) |

**Roční zúčtování – Špačková (dop.)**: 956 000; úroky z hypotéky 120 000 (≤ 150k); životní pojištění 30 000; DPS 20 000 = 1 667/měs. < 1 700 → 0; dar 15 000 → odpočty 165 000 → ZD 791 000 × 15 % = 118 650 − 30 840 − 15 204 − 22 320 = 50 286; zálohy 75 096 → **přeplatek 24 810**.

### 4.2 Pojistné (P VII)
Systém: sociální pojištění = důchodové + nemocenské + příspěvek na státní politiku zaměstnanosti; zdravotní pojištění zvlášť. Účast: zaměstnanci a zaměstnavatelé, OSVČ, osoby bez zdanitelných příjmů, stát (státní pojištěnci).
| % | Zaměstnanec | Zaměstnavatel | OSVČ |
|---|---|---|---|
| důchodové | 6,5 | 21,5 | 28 |
| SPZ | – | 1,2 | 1,2 |
| nemocenské | 0,6 | 2,1 | 2,7 (dobrovolné; slide uvádí i 2,1 %) |
| **SZ celkem** | **7,1** | **24,8** | **29,2** (bez nemocenského) |
| ZP | 4,5 (1/3) | 9 (2/3) | 13,5 |
Slevy na pojistném: zaměstnavatel za některé zaměstnance; pracující starobní důchodce neplatí důchodovou část.

**Vyměřovací základy 2026**
- Zaměstnanec: VZ = zdanitelný příjem; ZP minimum = min. mzda **22 400**; SZ maximum **2 350 416**/rok; ZP bez maxima.
- OSVČ: ZP VZ = 50 % (P − V), min **24 483/měs.**; SZ VZ = 55 % (P − V), min hlavní **17 139/měs.**, vedlejší **5 387/měs.**, max 2 350 416. Vedlejší OSVČ platí SZ až nad rozhodnou částku **117 521**.
- Vedlejší činnost: při zaměstnání, starobním/invalidním důchodu, RP/PPM/péči, vojenské službě, nezaopatřeném dítěti. Účast na nemocenském ⇒ hlavní.
- Osoby bez zdanitelných příjmů: ZP 13,5 % z min. mzdy měsíčně, bez přehledu. Státní pojištěnci (děti, studenti do 26, důchodci, péče o dítě do 7 let): bez příjmu neplatí; s příjmem se na ně minimum nevztahuje.
- DPP: účast od **12 000**/měs. (25 % průměrné mzdy); zaměstnání malého rozsahu dle rozhodného příjmu.
- Nemocenské OSVČ: dobrovolné, měsíčně, bez přehledu a doplatku; při nezaplacení účast končí (nevymáhá se).
- Dobrovolné důchodové: přihláška, max 15 let (výjimky: činnost v cizině, studium nad 26 let), 28 % ze zvoleného VZ ≥ ¼ průměrné mzdy, max VZ.
- Správa: registrace, oznamovací povinnost, přehledy, sankce. **Paušální režim**: jedna měsíční platba daně + pojistného, bez přiznání a přehledů, řada podmínek.

### 4.3 OSVČ a komplexní příklady
- **Vodra**: neřemeslná živnost 274 000 × (1 − 0,6) = 109 600 + autorský honorář 40 000 × 0,6 = 24 000 → ZD 133 600, daň 20 040 − 30 840 → **0**. VZ SZ 55 % = 73 480 < minimum → hlavní: 17 139 × 12 × 29,2 % = **60 055**; ZP 50 % = 66 800 < minimum → **(!)** 24 483 × 12 × 13,5 % = **39 662** (v poznámkách chybně 9 018 bez minima).
- **Josef**: poradenství 5 490 000 − 1,2 mil (limit 60 %); advokát 3 840 000 − 800k (40 %); nájem v OM 600 000 − 180k (30 %) → ZD 7 750 000; daň 264 421,8 + 1 377 053,24 = 1 641 475 − 30 840 − (15 204 + 22 320 + 27 840 + 27 840) = **1 517 431**. ZP 3 875 000 × 13,5 % = **523 125**; SZ 4 262 500 > max → 2 350 416 × 29,2 % = **686 321**.
- **Dvořáček**: §7 4 950 000 − 1 200 000 (paušál lepší než 790k) = 3 750 000; §9 360 000 − 30 % (108 000 > uznatelných 70 000) = 252 000; §10 akcie (prodeje 120 000 > 100 000, neosvobozeno) 120 000 − 55 000 = 65 000 (ztráta MARS se kompenzuje uvnitř §10) → 4 067 000. Odpočty: úroky stavební spoření **(!) 15 000** (v xlsx chybně ×12); penzijní 1 200 < 1 700 → 0 → ZD 4 052 000 → daň 790 936 (dop.) − 30 840 − 15 204 (manželka má příjem 456k → bez slevy) = 744 892; zálohy čtvrtletní (> 150k). ZP 1 875 000 × 13,5 % = **253 125**; SZ 2 062 500 × 29,2 % = **602 250**.
- **Záleský**: §6 650 000; §7 autorský honorář 50 000 − 20 250 (skutečné > paušál 20 000) = 29 750; §10 prodej bytu (neosvobozen) 6 400 000 − (4 500 000 − uplatněné odpisy; xlsx: 4 140 000) = 2 260 000 → 2 939 750. Úroky z hypotéky na nebydlící byt neodečíst; penzijní (3 500 − 1 700) × 12 = 21 600 → 2 918 100 → daň **530 139** − 30 840; manželka (příjem) a syn (pracuje) bez slevy; − zálohy 66 600.
- **Kučera** (dop.): důchod 600 000 < 36 × 22 400 = 806 400 → osvobozen; §7: paušál 60 % (720 000) > skutečné (400k − dar 10k − reprezentace 30k + zrychlený odpis 1 mil/5 × 80 % = 160k = 520k) → 480 000; §8 úrok z podnikatelského účtu 135; spořicí účet srážka; akcie ztráta → 0. Odpočty: dar ZŠ 10 000 (sbírka do kasičky bez dokladu ne); penzijní 500 < 1 700 → 0. Manželka (důchod nad limit), vnuk, školkovné → nic.
- **Pája** (dop.): §6 400 000; §7 1 100 000 (paušál 440 000 / skutečné 550 000); §8 3 000; PC mimo OM osvobozen; osobní účet srážka; §9 120 000 (paušál 84 000). Odpočty: dar 10 000, penzijní (1 800 − 1 700) × 12 = 1 200. Paušál na §7 i §9 by přesáhl 50 % ZD a zrušil slevu na manželku + dítě → optimum §7 paušál, §9 skutečné: ZD 963 000 − 11 200 = 951 800 → 142 770 − 30 840 − 24 840 − 15 204 = 71 886 − zálohy 30 000 = **doplatek 41 886**.
- **Pavlík** (dop.): §6 900 000; dividenda s.r.o. → srážka 15 %; podíl v.o.s. 1 000 000 → §7; úroky → srážka; §10 akcie 150 000 − 115 000 = 35 000; nábytek osvobozen → ZD 1 935 000 → 304 026 − 30 840 − (15 204 + 22 320) = 235 662 (manželka: PPM 70 000 > 68 000 → bez slevy) − zálohy 50 000 = **185 662**.

---

## 5. DPH (P VIII, cv 9–10, BREDA)

**Předmět**: dodání zboží a poskytnutí služby **za úplatu, osobou povinnou k dani, v rámci ekonomické činnosti, s místem plnění v tuzemsku**; pořízení zboží z JČS; pořízení nového dopravního prostředku osobou nepovinnou k dani; dovoz ze třetích zemí. Zboží = hmotné movité i nemovité věci, teplo, chlad, elektřina, voda, plyn. Služba = vše, co není dodání zboží (nájem, poradenství, licence, převod akcií).
Není předmětem: soukromý prodej mimo OM (sekačka, oblečení do bazaru), dar v rodině, peněžitý dar nadaci, restituce, plnění s místem mimo ČR (dům v Drážďanech), dárky ≤ 500 Kč bez DPH (propiska 280 Kč; 510 Kč vč. DPH = 421 bez).
Kategorie (cv): dodání zboží (elektřina hutím, notebooky, voda v PET); služby (nájem auta, daňové poradenství, licence, převod akcií, kolej); pořízení z JČS (čisticí prostředky z DE, textil z IT); dovoz (čaj z Číny, foťák z USA).

**Ekonomická činnost**: soustavná činnost výrobců, obchodníků, poskytovatelů služeb; soustavná nezávislá činnost; soustavné využití majetku k příjmům (nájem, licence). Veřejná správa (výkon úřadu) ne. Úředník při nákupu, student s občasným doučováním → nejsou OPD; firma s obratem 15 mil., uklízečka s živností → OPD.
**Osoby**: OPD plátce (Sforza, obrat 11 mil); osoba nepovinná k dani (dividendy na mateřské); zahraniční OPD (Čína); tuzemská provozovna zahraniční OPD (mnichovská advokátní kancelář, 11 právníků v Praze); identifikovaná osoba (neplátce s přeshraničními plněními – pořízení z DE za 400k, služby do EU); osoba registrovaná v jiném JČS (Devon, Itálie); tuzemská OPD neplátce (krejčí, obrat 650k); skupina DPH (Astra + Vitro).

**Registrace**: obrat > **2 mil. Kč** za kalendářní rok → plátce od 1. 1. následujícího roku; obrat > **2 536 500 Kč (100 000 EUR)** → plátce dnem následujícím po překročení. Dobrovolná registrace možná. Do obratu: tuzemská zdanitelná plnění, pravidelné finanční činnosti (obchodování s CP). Ne: přijaté zálohy, služby s místem plnění v jiném státě, prodej DHM, nákupy (vstupy), příležitostné úroky. Cv: obrat **650 000** → registrace ne.
**Povinnosti plátce**: DIČ CZ…, ZO měsíc/čtvrtletí, přiznání do **25. dne** po ZO (elektronicky), **kontrolní hlášení** (měsíčně), **souhrnné hlášení** (měsíčně/čtvrtletně, plnění do EU), evidence.
**DUZP**: daň přiznat ke dni uskutečnění plnění nebo přijetí úplaty (zálohy), co nastane dřív.

**Základ** = veškerá úplata (peněžní i nepeněžní) vč. vedlejších výdajů (balení, přeprava, pojištění, provize), cla, SD, dotací k ceně (ekologická daň v ceně uhlí ano). Spojené osoby (majitel) → **obvyklá cena**, pokud odběratel nemá plný nárok na odpočet; zaměstnanci nejsou spojené osoby.
**Sazby**: 21 % základní; 12 % – opravy staveb pro bydlení, sociální bydlení (byt ≤ 120 m², RD ≤ 350 m²), hromadná doprava, ubytování, stravování, vstupné na kulturní a sportovní akce, voda, stočné, zdravotní a sociální péče, léky, potraviny (šunka), pitná voda; **0 %** knihy (tištěné i e-knihy). Perlivé víno (Prosecco), stavba RD 353 m² → 21 %. Daň zdola = ZD × sazba; shora = cena × sazba / (100 + sazba).

**Princip**: daň na výstupu − daň na vstupu = vlastní daň, nebo **nadměrný odpočet**. Ex A→B 100 + 21, B→C 300 + 63 → B odvádí 42.
**Plnění**: zdanitelná; osvobozená **s nárokem** (OSNO: dodání do JČS registrované osobě, vývoz mimo EU, přeprava a služby k vývozu, mezinárodní přeprava osob → výstup 0, vstup odpočíst → nadměrný odpočet); osvobozená **bez nároku** (OBNO: finanční, pojišťovací, penzijní a poštovní služby, převod a nájem pozemků a staveb (prodej pastviny ano, stavební pozemek se daní 21 %), rozhlas a TV, výchova a vzdělávání (akreditované MŠMT/ÚP), zdravotní služby a zboží (léky podané v nemocnici; v lékárně 12 %), sociální pomoc, loterie, směnárna, vedení účtu → vstup neodpočíst).
**Nárok na odpočet**: daňový doklad + vstup použitý pro ekonomickou činnost a plnění s nárokem (zdanitelná, OSNO, místo plnění mimo tuzemsko). Smíšené použití (s nárokem + OBNO) → **krátící koeficient** K = plnění s nárokem / (s nárokem + OBNO) (zálohový v roce, vypořádací na konci). Soukromé + podnikatelské použití → **poměrný koeficient** (km auta, m² budovy).
**Přenesená daňová povinnost (RCH)**: jen plátce → plátce; zlato, odpad a šrot, emisní povolenky, elektřina a plyn obchodníkovi, stavební a montážní práce, pracovníci ve stavebnictví, mobily/notebooky/tablety/konzole, obiloviny, kovy, technické plodiny **nad 100 000 Kč** ZD. Dodavatel fakturuje bez DPH; odběratel přizná daň na výstupu a zároveň ji odečte na vstupu (u plného nároku neutrální). Neplátce platí cenu s DPH.
**Zahraničí**: místo plnění; princip země spotřeby × země původu; EU dodání a služby; třetí země (dovoz/vývoz); služby B2B do EU → místo plnění u příjemce; e-služby B2C do EU → OSS v zemi zákazníka.

**Příklady**
- Ex 8: uhlí 10 000 → 2 100; záloha audit 300 000 shora → ZD 247 934, DPH 52 066; plavky 500 → 413 + 87; mouka 20 000 × 12 % → **(!) 2 400, cena 22 400**; jízdenka 160 → 143 + 17; léky 2 000 → 1 786 + 214.
- Ex 9: ZD 15 800 + 50 (občerstvení, bez odpočtu) + 1 316 = 17 166 → DPH 3 605. Ex 10: 560 000 × 12/112 = **60 000**.
- Ex 11: malíř, ZD 11 500: Fialková (neplátce, byt) 12 % → 12 880; Topol (plátce, nebytové) RCH → platí 11 500, sám přizná 2 415 (21 %).
- Ex 12: Chytrý (koupě zboží) 915 + 192,15 = 1 107,15; Líný (montáž, plátce) RCH 231 přizná sám; Levý (neplátce, RD) 1 050 + 126 = 1 176.
- Ex 13: mobily 125 000 plátci → RCH (26 250 přizná odběratel); student 1 800 + 378 = 2 178; živnostník 3 200 (< 100k) + 672 = 3 872.
- Ex 14: 40 ks velkoobchod 12 600; 12 ks neplátce 7 560; zaměstnanci 10 × 1 000 → 2 100; majitel (spojená osoba) obvyklá cena 1 500 → 315; dar 3 ks → 945; knihy bez odpočtu na vstupu → nic → **(!) celkem 23 520** (poznámky 19 740 – chybný součet).
- Ex 15: plátcům 50 000 → 10 500; neplátcům 20 000 vč. → 3 471; otec neplátce, 500 < obvyklá 1 000 → 210 (otec plátce s nárokem → ZD 500 → 105). Bezúplatné služby: daní se jen plnění pro účely **nesouvisející** s ek. činností → NNO zdarma 2 100, propagační ukázky 0 **(!) poznámky to mají prohozené – ověř.**
- Ex 16: tuzemsko 4,8 mil × 21 % = 1 008 000; vývoz do UK (třetí země) OSNO 0; vstupy 4,9 mil vč. → 850 413 → daň **157 587**.
- Ex 17: výstup 610 000 → 128 100; vstupy 102 690 + 90 % z 31 240 (180k vč.) = 28 116; 45 000 jen pro OBNO → 0 → odpočet 130 806 → **nadměrný odpočet 2 706**.
- Ex 18 nemocnice: samoplátci 5 mil vč. → 535 714; materiál pro pojištěnce (OBNO) 1 470 000 neodpočíst; přístroje pro samoplátce 420 000 plně; elektřina 6 074 × 25 % = 1 519; voda 1 607 × 25 % = 402 → **113 793**.
- Ex 19 míče: výstup 300 000 → 63 000; vývoz OSNO 0; nájem OBNO; vstupy: rekonstrukce prostor k nájmu 21 000 neodpočíst; kůže 105 000 + stůl 1 050 + auto 126 000 = **(!) 232 050** → **nadměrný odpočet 169 050** (poznámky 211 050 / 148 050 – chybný součet).
- Ex 20 (dop.): tuzemské e-služby 150 000 vč. → 26 033; EU B2C 250 000 → zdanit v JČS (OSS), nárok na odpočet; nájem OBNO. Vstupy: elektřina 2 100 × 90 % = 1 890; PC z AT (pořízení z JČS) 18 060 na výstupu i na vstupu; právník k nájmu 347 neodpočíst → výstup 44 093 − odpočet 19 950 = **24 143**.
- **BREDA (zkouškový vzor; dop.)**, koeficient 30 %:
  Výstupy – rekvalifikace pro ÚP (akreditovaná) OBNO; knihy 10 000 → 0 %, DPH 0; krátkodobý nájem kanceláře (< 48 h) 12 000 → 2 520; neakreditované školení 120 000 vč. → ZD 99 174, DPH 20 826; marketing pro HU plátce → místo plnění HU (NP v ČR, s nárokem, souhrnné hlášení); přijatá záloha 50 000 → ZD 41 322, DPH 8 678 → **32 024**.
  Vstupy – rakouský lektor 70 000 (RCH) 14 700, plný nárok (zdanitelné školení); záloha na kopírku 120 000 vč. → 20 826, krácený; knihy 48 000 → 0 %; kancelářské potřeby 17 000 → 3 570, krácený; úrok bance OBNO; HU advokát 35 000 (RCH) 7 350, plný nárok.
  Daň z přijatých plnění 22 050 → výstup celkem 54 074. Nárok 22 050 + 24 396 × 30 % = 7 319 → 29 369 → **vlastní daň 24 705**.

---

## 6. Selektivní daně ze spotřeby (P IX)

**Spotřební daně** (353/2003): minerální oleje, líh, pivo, víno a meziprodukty, tabákové výrobky. Základ specifický (množství/objem) nebo u cigaret kombinace s hodnotovým.
Sazby (slide): benzín 12 840 Kč/1 000 l; nafta 9 950 Kč/1 000 l; LPG pro výrobu tepla 0 Kč/t; pivo 32 Kč/hl × °P (stupně extraktu původní mladiny); líh 35 500 Kč/hl etanolu (cv2: 41 050, pěstitelské pálení 20 550); tabák ke kouření 3 300 Kč/kg; cigarety 2,39 Kč/ks (do 80 mm) + 30 % z ceny, **minimum 4,66 Kč/ks**; doutníky a cigarillos 2,52 Kč/ks.
Cigarety, 20 ks za 120 Kč: 47,80 + 36 = 83,80 < minimum 93,20 → platí se **93,20**.
**Mechanismus**: výroba v daňovém skladu → režim podmíněného osvobození (přeprava mezi sklady) → daň vzniká **uvedením do volného daňového oběhu** (výdej zákazníkovi, který není daňovým skladem). ZO = měsíc; přiznání do 25. dne následujícího měsíce; splatnost 40. den (líh 55. den). Např. únor → přiznání 25. 3., splatnost 9. 4., líh 24. 4.

**Energetické (ekologické) daně** (261/2007): výrobce dodá dodavateli „bez daně“ → dodavatel přizná a zaplatí při dodání konečnému spotřebiteli; osvobození. Elektřina 28,30 Kč/MWh; pevná paliva (uhlí, brikety, koks, rašelina…) 8,50 Kč/GJ spalného tepla (nelze-li stanovit, 33 GJ/t); zemní plyn a jiné plyny: pohon motorů 264,80 Kč/MWh, teplo a stacionární motory 30,60 Kč/MWh (nelze-li stanovit, 15 MWh/t). Spotřební: pivo, benzín, sekt, brandy, cigarety; energetické: elektřina, uhlí, zemní plyn.

**Silniční daň**: předmět = nákladní vozidla > 3,5 t (N2 do 12 t, N3 nad 12 t), přípojná O3 (do 10 t) a O4 (nad 10 t). Vyňaty osobní auta, dodávky, autobusy, traktory. Osvobozena vozidla policie, záchranářů, hasičů, poruchových služeb, údržby komunikací. Poplatník: provozovatel; uživatel (provozovatel zemřel/odhlášen); organizační složka zahraniční osoby; nájemce jen u finančního leasingu. Roční sazba dle hmotnosti a počtu náprav (tahače dle hmotnosti soupravy), poměrně podle měsíců od registrace. Přiznání i splatnost do **31. 1.** následujícího roku. Sleva za kombinovanou přepravu (železnice/voda) 25–90 %.
**Daň z hazardních her**: zákon 187/2016 Sb.

---

## 7. Daň z nemovitých věcí (P X)

Struktura zákona 338/1992: daň z pozemků §2–6; ze staveb a jednotek §7–11a; společná ustanovení §11f–12f; správa §13–16.
**Pozemky**: předmět = pozemky v ČR v katastru – zemědělské (orná půda, chmelnice, vinice, zahrada, sad; trvalé travní porosty, hospodářský les, rybník) a nezemědělské (stavební, zastavěná plocha a nádvoří, ostatní plochy, zpevněné plochy pro podnikání). Vyňaty: zastavěné pozemky v rozsahu zastavěné plochy stavby; ochranné lesy a lesy zvláštního určení; vodní plochy (kromě intenzivního chovu ryb); obrana státu; pozemky, které jsou součástí jednotky. Poplatník: vlastník (nájemce/pachtýř jen ve zvláštních případech; uživatel, není-li vlastník znám); povinnost nelze přenést smlouvou (§241 DŘ). Osvobození: veřejně prospěšné využití, dopravní infrastruktura, životní prostředí, typ vlastníka, rozhodnutí obce (některá jen při uplatnění v přiznání). ZD: zemědělské hodnotově (cena půdy Kč/m² × výměra), ostatní v m²; stav k 1. 1. Sazba: zemědělské lineární diferencovaná (%), ostatní pevná diferencovaná (Kč/m²). Stavební pozemek = část určená k zastavění dle stavebního povolení; × koeficient dle velikosti obce (obec ho může zvýšit o kategorii).
**Stavby a jednotky**: předmět = dokončené nebo užívané stavby a jednotky v ČR; druhy: bydlení, rodinná rekreace, garáže, podnikání, ostatní (vyňata budova, jejíž jednotky se daní samostatně). ZD = výměra zastavěné plochy nadzemní části v m², stav k 1. 1.; jednotky: upravená podlahová plocha = plocha × **1,22** (jednotka v bytovém domě s podílem na pozemku) / **1,20** (ostatní). Příslušenství (dílna) jen výměra nad **16 m²**. Sazba pevná diferencovaná; **+1,40 Kč/m²** za každé další nadzemní podlaží přesahující ⅔ zastavěné plochy (⅓ u podnikání); koeficient dle velikosti obce pro obytné domy, příslušenství a bytové jednotky (Praha 4,5, části Prahy podle vyhlášky až 5); nebytový prostor v obytném domě použitý k podnikání **+3,50 Kč/m²** (§11a).
**Společné**: **místní koeficient 0,5–5** násobí celou daň (Praha 1,5–2; Praha 6 má 3 pro podnikání a rekreaci). ZO kalendářní rok, rozhodný stav k 1. 1. (koupě v roce 2024 → daní se od 2025). Zaokrouhlení: hodnotový ZD a daň **nahoru na Kč**, výměra nahoru na m².
**Správa**: přiznání do **31. 1.** ZO (jen při vzniku povinnosti nebo změně); splatnost do **31. 5.** (≤ 5 000 Kč), jinak 2 splátky 31. 5. a 30. 11. (zemědělci výjimka). Místně příslušný FÚ podle polohy nemovitosti.
Příklady: zahrada 3 700 m² × 8,30 = **30 710** (ZD) + stavební pozemek 300 m² (obec 6 300 obyv., koeficient zvýšen o kategorii); RD: dům + garáž 150 + 30 = **180 m²**, dílna 22 − 16 = **6 m²**, 2. podlaží 130 m² > ⅔ ze 150 → +1,40 × 180, podnikání 25 m² → +3,50 × 25; Praha 5: byt 113 × 1,22 → 138 m² × sazba × 5 × 1,5; Praha 6: byt 54,10 × 1,22 → 67 m² × sazba × 5 × 2, samostatná garáž 18 m² (bez koeficientu obce) × 2.

---

## 8. Správa daní (P XI, cv 12, daňový řád 280/2009)

**Prameny**: Listina čl. 11/5 (daně jen na základě zákona); ÚS – materiální právní stát, jasnost zákona (nejasnost jde k tíži státu), zákaz přímé retroaktivity, zákaz rdousícího efektu, racionální kritéria; NSS – subsidiarita, minimalizace zásahů, **test proporcionality** (legitimní cíl? racionální vztah prostředku a cíle? existuje mírnější prostředek?). Dále mezinárodní smlouvy (zamezení dvojímu zdanění, výměna informací), předpisy EU (směrnice, nařízení), zákony hmotné (ZDP, ZDPH…) a procesní (DŘ), podzákonné předpisy.
**Správce**: MF → GFŘ → Odvolací finanční ředitelství; 14 FÚ (územní pracoviště) + Specializovaný FÚ (obrat > 2 mld., banky, pojišťovny). Cla: celní úřady (dovoz počítače z USA → celní úřad na letišti). **Místní příslušnost**: FO bydliště (Brno → FÚ pro Jihomoravský kraj), PO sídlo (Ostrava), DNV místo nemovitosti (byt v Ostravě → Ostrava). Věcná příslušnost = který správce spravuje kterou daň.
**Cíl** (§1): správné zjištění a stanovení daně a zabezpečení její úhrady; základ = řádné a dodatečné daňové tvrzení.
**Osoby**: daňový subjekt §20 (poplatník, plátce, obec jako poplatník); třetí osoby §22 (svědek, znalec, tlumočník, banky – součinnost); zástupce a zmocněnec §25–27; odborný konzultant §31; úřední osoby (FÚ, CÚ, obecní úřad).

**Zásady (§5–9)**
| § | Zásady |
|---|---|
| 5 | **zákonnost**; legální licence (pravomoc jen k účelům a v rozsahu daném zákonem); **zdrženlivost a přiměřenost** (nejméně zatěžující prostředky) |
| 6 | procesní rovnost; spolupráce; poučovací; vstřícnost a slušnost |
| 7 | **rychlost** (bez průtahů); **hospodárnost** (bez zbytečných nákladů, úkony pro více řízení společně) |
| 8 | volné hodnocení důkazů (jednotlivě i v souvislostech); legitimní očekávání (stejné případy stejně); **materiální pravda** (obsah před formou); **zákaz zneužití práva** (převažující účel daňová výhoda) |
| 9 | neveřejnost a mlčenlivost; oficialita a vyhledávací zásada; shromažďování údajů jen v nezbytném rozsahu |

**Úkony**: podání ústně/písemně (listinně/elektronicky); elektronicky povinně při datové schránce ze zákona (PO, podnikatelé), vždy DPH a kontrolní hlášení. Na tiskopisu: přihláška k registraci, přiznání (odvolání a žádost o snížení záloh ne). **Rozhodnutí** – jen jím lze ukládat povinnosti a přiznávat práva, s odůvodněním; zvláštní: **závazné posouzení** (oprava vs technické zhodnocení, převodní ceny, VaV, RCH…; placené, cca 10 000 Kč), platební výměr / dodatečný platební výměr. **Odvolání** = řádný opravný prostředek.
**Lhůty**: zákonné × individuální (stanoví správce, např. výzva); běží ode dne následujícího po události; týdny/měsíce/roky končí dnem se stejným označením; víkend/svátek → nejbližší pracovní den; prodloužení, navrácení v předešlý stav. **Stanovení daně 3 roky** od konce lhůty pro řádné tvrzení (jinak od splatnosti); **placení 6 let** od splatnosti (prekluze, platí i pro přeplatky; lze stavět a přerušit). Splatnost = poslední den lhůty pro přiznání; náhradní lhůta splatnosti, posečkání, splátky.
Termíny: DPFO a DPPO 1. 4. / elektronicky 4 měsíce (2026: 4. 5.) / poradce 6 měsíců; DPH 25. den po ZO (září 2026 → 26. 10. 2026); hospodářský rok 1. 10. 2024–30. 9. 2025 s poradcem → 1. 4. 2026. Mandel (DPPO 2020, splatná 1. 7. 2021) vymáhat do **1. 7. 2027**; DPH březen 2021 (26. 4. 2021) do **26. 4. 2027**.

**Fáze**: registrační (přihláška, DIČ) → nalézací (vyměřovací, doměřovací: tvrzení, postup k odstranění pochybností, daňová kontrola, vyměření podle pomůcek) → placení (evidence, vybírání, vymáhání: zajišťovací řízení, daňová exekuce).
Tvrzení: **přiznání** (DPFO, DPPO, SD, DNV, DPH), **hlášení** (sdělení údajů, nezakládá platební povinnost; např. kontrolní hlášení DPH), **vyúčtování** (zaměstnavatel – zálohy ze závislé činnosti). Řádné (ve lhůtě) / **opravné** (ve lhůtě, nahrazuje řádné) / **dodatečné** (po lhůtě, mění poslední známou daň).
Cv7: kontrola od 2016 a exekuční příkaz → vymáhání; dobrovolná registrace k DPH → registrační; přiznání k DNV → nalézací (vyměřovací); záloha DPFO → placení (vybírání); dodatečný výměr po kontrole → nalézací (doměřovací).
**Placení**: převodem, hotově (max 500 000 Kč), poštovní poukázkou, převodem přeplatku. Pořadí úhrady: nedoplatky a splatná daň → příslušenství → vymáhané nedoplatky → vymáhané příslušenství.
**Příslušenství (sankce)**: za nesplnění nepeněžité povinnosti – **pokuta za opožděné tvrzení** (dop.: 0,05 % daně za den, max 5 %, tolerance 5 pracovních dnů), pořádková a ostatní pokuta; vázané k nedoplatku – **úrok z prodlení** (každá platba po splatnosti, i při dodatečném přiznání; nepředepisuje se do 1 000 Kč), **penále** (jen při doměření správcem: 20 % doměřené daně, 1 % snížené ztráty; dodatečné přiznání → bez penále), náklady řízení, exekuční náklady. Cv: DNV zaplacená o 2 měsíce později → úrok; doměření DPH po kontrole → penále + úrok; dodatečné přiznání → úrok; opožděné přiznání DPH → pokuta (+ úrok).

---

## 9. Průběžný test 2026 (DPPO) – otázky a řešení
Nápověda 2026: sazba 21 %, SZD 15 %; VaV 150 %, 100 %, 50 mil.; žáci 200 Kč/h; dary 2 000 Kč, 30 %; ZP 18 000; těžší ZP 60 000.
1. RHO: úbytek zásob nad normu bez náhrady → **neuznatelný**; účetní odpis auta → **neuznatelný** (uplatní se daňový odpis); prodej podílu v dceři v EU → **osvobozený**; zákonná rezerva → **uznatelný**; tržba ze stroje 280k → **zdanitelný** (daňová ZC uznatelná zvlášť).
2. ZETA a.s. (dop.): ZD 3 000 000 − ztráta 200 000 − praxe 5 × 100 × 200 = 100 000 → 2 700 000; dar 1 500 000 omezen na 30 % = 810 000 → **odpočty 1 110 000**; ZD 1 890 000 × 21 % = 396 900; slevy těžší ZP ¾ roku × 60 000 = 45 000 + ZP 18 000 = **63 000** → **333 900**.
3. ZETA s.r.o.: pokuta za parkování **+30000**; smluvní pokuta zaúčtovaná 2025, zaplacená 2026 **−40000**.
4. Typický znak daně není **dobrovolnost**. 5. SD z cigaret → **alokační**. 6. Přímou daní není **daň z piva**. 7. Progrese: **bohatší platí relativně více**. 8. Efektivnost výběru zvyšuje **výběr daně ze závislé činnosti u zdroje**. 9. Celkové zatížení měří **daňová kvóta**. 10. Přesouvání zisků: **převodní ceny, úroky, licenční poplatky**. 11. ZD = **částka, ze které se vypočte daň**. 12. Kč a % → **hodnotový základ a relativní sazba**. 13. (100 − 20) × 10 % − 5 = **3**. 14. Daňový únik = **úmyslné vynechání příjmů**. 15. Nerezident = **nemá v ČR sídlo ani místo vedení**. 16. Neuznatelný = **oběd s klienty**. 17. VH nelze převzít, protože **účetnictví sleduje jiné cíle**. 18. Globální minimální daň → **rozdíl dorovná jiný stát (top-up)**. 19. 3 × 0,5 × 18 000 + 3 × 60 000 = **207 000 Kč**.
Kvíz: pojistné zaměstnavatele za prosinec zaplacené v březnu → **přičítá se** (v roce zaplacení se odečte).

---

## 10. Checklist (daňová mapa)
Znaky a funkce daně → třídění → konstrukční prvky → **DPPO** (VH → ZD, odpisy, rezervy, OP, odpočty, slevy, 21 %, rezidence) → **DPFO** (5 DZD, paušály, odpočty, slevy, 15/23 %, záloha × srážka) → **pojistné** (čistá mzda, VZ, min/max, OSVČ hlavní/vedlejší, státní pojištěnci, paušální režim) → **DPH** (předmět, osoby, registrace, výstup/vstup, OSNO/OBNO, koeficienty, RCH, DUZP, termíny) → SD (daňový sklad), energetické, hazard → **DNV** (pozemky × stavby, koeficienty, 1. 1., 31. 1., 31. 5.) → silniční → **správa daní** (zásady, příslušnost, lhůty, fáze, tvrzení, sankce) → daňový mix, kvóta, konkurence, koordinace, harmonizace. U každé daně: kdy přiznání, kdy splatnost.
