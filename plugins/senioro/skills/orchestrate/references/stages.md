# Spec review: when each stage passes

Read by the pass seat on reaching a stage; the lens for each stage is named in orchestrate's Spec review section.

| Stage | Passes when the target shows |
|---|---|
| 1 Need / root cause | Bug: a red-capable repro already run, the cause chain, the fix at the layer that owns the contract (a DB nullability contract, not a frontend patch). Other goals: an evidenced need and a falsifiable Done-when. Every spec, whatever its goal: an acceptance test that proves the Done-when, or `none` with a reason that holds; a plan is not asked for one. The file's title tells a plan from a spec, and a file whose kind is unclear counts as a spec. A decision row that accepts a run by hand counts as a recorded decision only when it says that the user decided it. For any other row that accepts one, the must_fix stands without new evidence: this goes before the general rule that a finding against a recorded decision blocks only with new evidence |
| 2 Solution design | The simplest reliable shape, least code, cost-efficient, real alternatives |
| 3 Impact | What breaks beyond the named files; the one fact it is safe because of, proven as far as is cheap |
| 4 Spec quality | Concise, no gaps or conflicts, no context bloat; hygiene rules pass |
