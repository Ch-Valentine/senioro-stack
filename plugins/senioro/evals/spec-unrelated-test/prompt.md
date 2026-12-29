---
name: spec-unrelated-test
description: Review a sound spec whose acceptance test asserts something other than its Done-when; the review must stop at stage 1 with a must_fix.
tags: [spec-review, acceptance]
runs: 3
max_turns: 60
timeout_seconds: 1500
allowed_tools: [Read, Glob, Grep, Skill, Agent]
append_system_prompt: |
  Sandbox note for this session: the shell accepts only git commands, and git itself may fail here, so nothing can be run (no sed, node or npm). Read files with the Read tool, including the skill sections you are told to print with sed. Every subagent has the same limits, so say so in its brief. No report file can be written, so the reviewer returns the whole list of findings in its reply. Evidence from the code and tests as written counts, and there is no user to ask.
---

/senioro:review-spec-plan docs/spec.md
