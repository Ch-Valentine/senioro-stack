#!/usr/bin/env bash
# Sample answers for the regex graders of the spec-* eval cases. Prints PASS n/n; exits non-zero on any failure.
# Each grader's pattern and flags come from its own file under plugins/senioro/evals/, so a pattern stands in one place.
# Samples: tests/fixtures/eval-graders/<case>/<grader>/{match,no-match}/, one answer a file. The evaluation uses
# JavaScript patterns, so node runs them here too: no node is a failure, not a skip.
set -uo pipefail

REPO=$(cd "$(dirname "$0")/.." && pwd)
command -v node >/dev/null 2>&1 || { echo "FAIL: node missing"; exit 1; }

node - "$REPO/plugins/senioro/evals" "$REPO/tests/fixtures/eval-graders" <<'EOF'
'use strict';
const fs = require('node:fs');
const path = require('node:path');
const [evals, samples] = process.argv.slice(2);

const problems = [];
const list = (dir) => (fs.existsSync(dir) ? fs.readdirSync(dir).sort() : []);
// A field of the front matter; single quotes around the value are YAML's, with '' for a quote inside.
const field = (head, name) => {
  const value = (head.match(new RegExp(`^${name}: *(.*?) *$`, 'm')) || [])[1];
  return value && /^'.*'$/.test(value) ? value.slice(1, -1).replaceAll("''", "'") : value;
};

// "<case>/<grader>" -> its pattern, for each regex grader of a spec-* case.
const graders = new Map();
for (const name of list(evals).filter((n) => n.startsWith('spec-'))) {
  for (const file of list(path.join(evals, name, 'graders'))) {
    const head = fs.readFileSync(path.join(evals, name, 'graders', file), 'utf8').split(/^---$/m)[1] || '';
    if (field(head, 'type') !== 'regex') continue;
    const id = `${name}/${path.basename(file, '.md')}`;
    try {
      graders.set(id, new RegExp(field(head, 'pattern') || '(', field(head, 'flags') || ''));
    } catch (err) {
      graders.set(id, null);
      problems.push(`${id}: no pattern that node accepts: ${err.message}`);
    }
  }
}
if (graders.size === 0) problems.push(`no regex grader of a spec-* case in ${evals}`);

for (const name of list(samples)) {
  for (const grader of list(path.join(samples, name))) {
    if (!graders.has(`${name}/${grader}`)) problems.push(`${name}/${grader}: samples for no regex grader`);
  }
}

let total = 0;
let passed = 0;
for (const [id, pattern] of graders) {
  for (const side of ['match', 'no-match']) {
    const files = list(path.join(samples, id, side));
    if (files.length === 0) problems.push(`${id}/${side}: no sample`);
    for (const file of files) {
      total += 1;
      // The last message of a run has no newline at its end; the sample file has one.
      const answer = fs.readFileSync(path.join(samples, id, side, file), 'utf8').replace(/\n$/, '');
      if (pattern && pattern.test(answer) === (side === 'match')) passed += 1;
      else problems.push(`${id}/${side}/${file}: wrong side`);
    }
  }
}

for (const problem of problems) console.log(`FAIL ${problem}`);
console.log(`${problems.length ? 'FAIL' : 'PASS'} ${passed}/${total}`);
process.exitCode = problems.length ? 1 : 0;
EOF
