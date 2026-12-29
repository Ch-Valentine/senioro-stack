# Lens R: root cause versus dirty fix

**Spec mode: you may question the intent and the premise.** A code reviewer assumes the goal is right and challenges the execution. Here the goal, the premise and the chosen layer are all in scope: ask whether the planned change fixes the source of the problem or papers over a symptom.

Answering this often needs reads beyond the files the spec names: callers, callees, types, sibling modules. Follow the call chain and understand why the code exists before you judge whether the change sits at the right layer.

## Symptom or root

- Guard clauses that mask a deeper invariant violation; retries that hide a broken contract; type casts that silence a modelling error.
- A planned workaround: why is it needed, and what would the proper fix look like?
- A fix in module A that belongs in module B's contract.
- Instructions where structure would be better: a "don't do X" note or a convention someone must remember, where a type constraint, a lint rule, a hook or a runtime check could make the wrong thing impossible.

## Bolted on or integrated

- If the new requirement had been known from the start, would the design look like this? Redesign as if it had been a foundational assumption, then deliver incrementally.
- The change propagates through every reference: types, docs, examples, rationale.
- Legacy dual paths: a new path added while the old one stays alive. With no external consumers, callers migrate and the old path is deleted in the same wave.

## Attack the premise

- Two or more failed fixes that share one premise are evidence about the premise, not the fixes. Name the premise: the one sentence every failed fix assumed.
- Demand a census before the next fix: which actors hold the imbalance, as a rerunnable script. If the same few actors hold it on every run, find what assigns them that role and remove the asymmetry instead of compensating for it.
- If the census is even, the premise is not the cause; say so.

## Fix root causes

- Reproduce first; ask "why" until the root is reached.
- A workaround that needs a paragraph of justification means the design is wrong.
- Fix the pattern, not the instance: the spec searches for the same pattern elsewhere and covers all of it.
- When stuck, instrument; don't guess.
- "Fails after restart": suspect stale persistent state (config, caches, lock files, serialized state) before code.

## Bug specs

- The spec carries a red-capable repro: one command, already run, that drives the real bug path and asserts the user's exact symptom. "Runs without erroring" is not red-capable.
- The regression test sits at a correct seam, one that exercises the real bug pattern as it occurs at the call site. If no correct seam exists, that is itself a finding.

## Non-bug goals: need validation

A feature, change or refactor has no bug to reproduce, so validate the need instead.

- The spec states the need with its evidence (a user request, a measured cost, an incident, a failing check), not only the wanted solution.
- The Done-when is falsifiable: a command or observation whose result can come out wrong. "Works well" and "is cleaner" are not.
- What exists today (a skill, a flag, a sibling feature) is named, with why it falls short.
- Every part of the plan traces to the need; a part justified only by the chosen solution is scope creep.
- An unevidenced need or an unfalsifiable Done-when is a must_fix; a thin one is a should_fix.

## Every spec: the acceptance test

This part is for specs, whatever their goal; a plan is not held to it. Tell a plan from a spec by the file's title. A file whose kind is unclear counts as a spec.

- The spec names one acceptance test: a test that a machine runs and that proves the Done-when. It gives the test file, the command, the steps, and the step that fails today. For a bug it is the repro, kept as a regression test.
- A run or a look by hand is not an acceptance test, also when its result can come out wrong.
- A check that is green before the change, such as lint or types, does not stand in for it.
- Exception: when the Done-when is that behaviour stays the same, the test is the existing one that covers it, and the spec says that no step fails today and why. That is no finding.
- `none` with a reason holds only when the change has no behaviour that a program can observe. Judge the reason.

| The spec has no `none` whose reason holds, and | Severity |
|---|---|
| it gives no test file, no command, or only a run by hand, whatever else it gives | must_fix |
| the test it names does not prove the Done-when, with or without a run by hand beside it | must_fix |
| neither of these, but it lacks the steps, the step that fails today, or both | should_fix |

A test does not prove the Done-when if, as the spec describes it, it would still pass with the behaviour of the Done-when, or a part that the Done-when states, missing. A case that the Done-when does not state is no such part. A step that fails today is no proof by itself: it can fail for another reason. When the spec says too little about the test to tell, the last row applies. The finding names the run by hand, if there is one, and the missing parts. For a test that does not prove the Done-when, it says so in these words, "does not prove the Done-when", and names what the test asserts and what it lets through.

A decision row that accepts a run by hand counts as a recorded decision only when it says that the user decided it. For any other row that accepts one, the must_fix stands without new evidence. This goes before the general rule that a finding against a recorded decision blocks only with new evidence.

## What makes a good finding

- It cites specific text (a section, a quote or a `path:line`) and explains why it is a problem, not just that it is.
- It separates "this is broken" from "I would have done this differently".
- It names the root, the layer the fix belongs in, and the evidence that it is the root.
- No restating the plan and no praise. Zero findings is a valid result.
