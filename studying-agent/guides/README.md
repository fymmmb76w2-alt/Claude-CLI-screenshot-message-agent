# Guides

A guide is a Markdown file that the agent loads once per launch as the tutor's instructions and knowledge. The setup menu lists every `*_Agent_Guide.md` in this folder.

## Naming standard

```
<COURSECODE>_<Subject>_Agent_Guide.md
```

- `COURSECODE`: the school's course code (`4EK610`, `1VF224`), upper case.
- `Subject`: the subject in English `CamelCase` without spaces (`Econometrics`, `TaxesSocialSecurity`).
- Fixed suffix `_Agent_Guide.md`.

| File | Course |
|---|---|
| `4EK610_Econometrics_Agent_Guide.md` | 4EK610 Introductory Econometrics (Gretl GUI steps) |
| `1VF224_TaxesSocialSecurity_Agent_Guide.md` | 1VF224 Daně a sociální zabezpečení (2026) |
| `BusinessValuation_Agent_Guide.md` | Základy oceňování podniku; course code missing: rename with `git mv` to `<CODE>_BusinessValuation_Agent_Guide.md` |

`update.sh` finds a renamed guide by its course code, so an installed agent keeps working after a rename.

## Required structure

1. Title and one paragraph of context (course, language).
2. `## 0. OUTPUT RULES (override every other rule)`: never refuse, format = title line `<number>. <task>:` then one short step per line, no markdown, last line = result or decision.
3. `### Model answers (copy this style)`: a few complete examples in the exact output format.
4. The knowledge base (the course material).

The 200-character line limit is enforced by the agent itself, not by the guide.

## Add a guide

1. Create the file with the standard name and the structure above.
2. Add it to the table above and a line to `[Unreleased]` in `../CHANGELOG.md`.
3. Commit, then `./update.sh <install dir>` on each Mac and choose it in `./setup.sh`.
