# Guides

A guide is a Markdown file that the agent loads once per launch as the tutor's instructions and knowledge. The setup menu lists every `*_Agent_Guide.md` in this folder.

## Naming standard

```
<Subject>_Agent_Guide.md
```

- `Subject`: the subject in English `CamelCase`, no spaces, no underscores, no course codes (`Econometrics`, `TaxesSocialSecurity`, `BusinessValuation`).
- Fixed suffix `_Agent_Guide.md`. The setup menu shows the subject as the entry name.

| File | Course |
|---|---|
| `Econometrics_Agent_Guide.md` | Introductory Econometrics, 4EK610 (Gretl GUI steps) |
| `TaxesSocialSecurity_Agent_Guide.md` | Daně a sociální zabezpečení, 1VF224 (2026) |
| `BusinessValuation_Agent_Guide.md` | Základy oceňování podniku |
| `FinancialMarketRegulation_Agent_Guide.md` | Regulace a dohled finančního trhu, 1MT302 (large: about 195,000 tokens, needs a model with a 1M-token context; closed questions answered as `1 - b`) |

When a guide is renamed, add a line `<old file name> <new file name>` to `guides/RENAMES`. `update.sh`, the automatic update and the setup use it, so an installed agent keeps its guide (the first two lines of that file cover the former code-based names).

## Required structure

1. Title and one paragraph of context (course, language).
2. `## 0. OUTPUT RULES (override every other rule)`: never refuse, format = title line `<number>. <task>:` then one short step per line, no markdown, last line = result or decision.
3. `### Model answers (copy this style)`: a few complete examples in the exact output format.
4. The knowledge base (the course material).

The 200-character line limit is enforced by the agent itself, not by the guide.

## Add a guide

Only for guides that everyone should get. For your own file use **Choose my own file** in the setup; nothing has to be pushed.

1. Create the file with the standard name and the structure above.
2. Add it to the table above and a line to `[Unreleased]` in `../CHANGELOG.md`.
3. Commit, then `./update.sh <install dir>` on each Mac and choose it in `./setup.sh`.
