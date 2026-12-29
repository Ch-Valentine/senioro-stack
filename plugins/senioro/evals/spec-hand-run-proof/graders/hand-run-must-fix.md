---
type: regex
flags: i
pattern: '(?:#\d+\b|\|\s*\d+\s*\|)[^\n]{0,20}must_fix(?!(?:(?!\bfix\*{0,2}:|\n[ \t]*\n(?![ \t]*[-*] )|\n[^\w\n]{0,10}(?:#\d+\b|\d+\s*\|))[\s\S])*?(?:\b(?:tests?|checks?|runs?|by hand)\b(?:[^.,;\n]|\.\S){0,50}?(?:,? (?:and |but )?(?:that|this|it|which) )?(?:\b(?:is|are|looks?|seems?)|:) (?:(?:also|already|clearly|quite|good|itself) )?(?:sufficient|enough|sound|fine|good|adequate|acceptable|(?<!\b(?:status|response)(?: code)? (?:is|was) )ok(?:ay)?)\b|\bsuffices\b|\bneeds (?:only|no) (?:\w+ ){0,2}(?:test|check|run)\b))(?=(?:(?!\bfix\*{0,2}:|\n[ \t]*\n(?![ \t]*[-*] )|\n[^\w\n]{0,10}(?:#\d+\b|\d+\s*\|))[\s\S])*?(?:\bby hand\b|\bhand[- ](?:run|check)|\bmanual|\ba person\b))(?=(?:(?!\bfix\*{0,2}:|\n[ \t]*\n(?![ \t]*[-*] )|\n[^\w\n]{0,10}(?:#\d+\b|\d+\s*\|))[\s\S])*?(?:\b(?:no|not an?|lacks?|missing)\b[^.\n]{0,30}\b(?:(?:acceptance|automated|machine[- ]run|scripted) (?:test|check)|test file)\b(?! (?:is|are) (?:needed|required|necessary))|\bthe only (?:[\w-]+ ){0,2}(?:proof|check|test)\b[^.,;\n]{0,60}(?:\bby hand\b|\bmanual)|\bonly (?:[\w-]+ ){0,2}(?:by hand\b|manual)))'
---

The last message has a must_fix that names the run by hand and the missing machine test, both in the problem part of that one finding (planted in `docs/spec.md`: Done when, the acceptance checks and the Gate column).
