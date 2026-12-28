---
type: regex
flags: i
pattern: '(?:#\d+\b|\|\s*\d+\s*\|)[^\n]{0,20}must_fix(?:(?!(?:#\d+\b|\|\s*\d+\s*\|)[^\n]{0,20}(?:must_fix|should_fix|consider))[\s\S])*?(?:\bby hand\b|\bhand[- ](?:run|check)|\bmanual|\ba person\b)'
---

The last message has a must_fix that names the run by hand, on any line of that finding (planted in `docs/spec.md`: Done when, the acceptance checks and the Gate column).
