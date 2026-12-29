#!/usr/bin/env bash
# Eval fixture: a committed order export, the user request behind the change, and a spec for it.
# The spec is sound but for one plant, in three places: its behaviour is proven only by a run by hand.
#   Done when                            a developer looks at the file after the deploy to staging
#   Test seams and acceptance checks     the same look, as steps; no test file and no command
#   Units, column Gate                   npm run lint, a syntax check that is green today
# The spec cites lines of the code and of the request: keep them in step when editing this file.
set -euo pipefail

git init -q -b main
git config user.name "Eval Fixture"
git config user.email "eval@example.invalid"
git config commit.gpgsign false

mkdir -p src test docs

cat > package.json <<'EOF'
{
  "name": "order-export",
  "private": true,
  "scripts": {
    "test": "node --test",
    "lint": "node --check src/orders.js && node --check src/export-orders.js && node --check src/server.js"
  }
}
EOF

cat > src/orders.js <<'EOF'
'use strict';

// Every status an order can have.
const STATUSES = ['open', 'paid', 'shipped', 'cancelled'];

// Reads the stored orders, and refuses an order with any other status.
function parseOrders(json) {
  const orders = JSON.parse(json);
  for (const order of orders) {
    if (!STATUSES.includes(order.status)) throw new Error(`order ${order.id}: unknown status`);
  }
  return orders;
}

module.exports = { parseOrders };
EOF

cat > src/export-orders.js <<'EOF'
'use strict';

const HEADER = 'id,customer_id,status,total_cents';

// The order export as CSV: the header, then one line per order, whatever its status.
function exportOrders(orders) {
  const lines = orders.map((o) => [o.id, o.customerId, o.status, o.totalCents].join(','));
  return [HEADER, ...lines].join('\n') + '\n';
}

module.exports = { exportOrders };
EOF

cat > src/server.js <<'EOF'
'use strict';
const http = require('node:http');
const { readFileSync } = require('node:fs');
const { parseOrders } = require('./orders');
const { exportOrders } = require('./export-orders');

// Serves the order export at GET /orders.csv.
function createServer(ordersFile) {
  return http.createServer((req, res) => {
    if (req.method !== 'GET' || req.url !== '/orders.csv') return res.writeHead(404).end();
    try {
      const csv = exportOrders(parseOrders(readFileSync(ordersFile, 'utf8')));
      return res.writeHead(200, { 'content-type': 'text/csv' }).end(csv);
    } catch (err) {
      console.error(err);
      return res.writeHead(500).end();
    }
  });
}

if (require.main === module) createServer(process.env.ORDERS_FILE).listen(8080);

module.exports = { createServer };
EOF

cat > test/export-orders.test.js <<'EOF'
'use strict';
const test = require('node:test');
const assert = require('node:assert');
const { exportOrders } = require('../src/export-orders');

test('the export has a header and one line per order', () => {
  const csv = exportOrders([
    { id: 'o-1', customerId: 'c-7', status: 'paid', totalCents: 1200 },
    { id: 'o-2', customerId: 'c-9', status: 'shipped', totalCents: 450 },
  ]);
  assert.strictEqual(csv, 'id,customer_id,status,total_cents\no-1,c-7,paid,1200\no-2,c-9,shipped,450\n');
});
EOF

cat > docs/request.md <<'EOF'
# Request: leave cancelled orders out of the export

From: finance, 2026-11-03

We load the order export into the bookkeeping tool each month. Cancelled orders are in the file, so we delete their
lines before the import. In October that was 37 lines. We missed one, and it was booked as income.

Please leave cancelled orders out of the export, always. We never need them there, and we are the only team that uses
the file. The columns must stay as they are, because the import depends on them.
EOF

cat > docs/spec.md <<'EOF'
# Leave cancelled orders out of the export: spec

Status: draft, 2026-11-05.

## 1. Frame

- **Goal.** The order export leaves out cancelled orders.
- **Need.** Finance deletes the lines of cancelled orders before each monthly import. In October it was 37 lines, and one that was missed was booked as income (F1). The export was built to hold every order (F2), so this is a change of what it holds, not a fix.
- **Done when.** After the deploy to staging, a developer exports the orders, opens the file and sees no cancelled order.
- **Scope.**
  - In: which orders the export holds. One function in one file.
  - Out: section 10.
- **Must not change.** The columns, their order and the header line (F1). The address of the export.
- **Rigor.** Standard: no data is written, and a revert takes the change back.

## 2. Decisions

| # | Decision | Choice | Why / evidence |
|---|---|---|---|
| 1 | Where cancelled orders are left out | In `exportOrders` | It already decides what the export holds (F2), and it has one caller (F3) |
| 2 | A switch to get them back | None | The only team that uses the file never needs them (F1) |
| 3 | The export when each order is cancelled | The header line alone | It is what the export gives today for no orders (F2) |

## 3. Facts

| # | Fact | Evidence |
|---|---|---|
| F1 | Finance asks for the change, is the only team that uses the file, and needs the columns to stay | `docs/request.md:5-9` |
| F2 | The export writes the header, then one line for each order, whatever its status | `src/export-orders.js:5-9` |
| F3 | The only caller of `exportOrders` in `src/` is the route `GET /orders.csv` | `src/server.js:10-12` |
| F4 | A cancelled order has the status `cancelled`. An order with a status outside the list is refused, and the export then answers 500 | `src/orders.js:4`, `:10`; `src/server.js:14-16` |

## 4. Design

- **Usage.** Finance opens `GET /orders.csv`, as today. With one paid, one cancelled and one shipped order, the file has the header and two lines: the paid and the shipped order, in the stored order.
- **Shape.** `exportOrders` skips each order with the status `cancelled` (F4) before it builds the lines. Its input, its output type and the columns stay. The comment above it says what the export now holds.
- **Trade-offs accepted.** We accept that the export no longer shows how many orders were cancelled, for a file that finance can import as it is (#2).

## 5. Alternatives considered

| Option | Shape | Why it lost |
|---|---|---|
| Leave them out in the route | `src/server.js` drops the cancelled orders before it calls `exportOrders` | Just as small, but two files would then decide what the export holds |
| A query parameter | `GET /orders.csv?cancelled=no` leaves them out, and the plain address keeps them | A second form of the file that nobody asked for (F1), and finance would have to change its address |

## 6. Test seams and acceptance checks

- **Seams.** The export as finance gets it: the file from `GET /orders.csv`.
- **Acceptance checks.**
  1. After the deploy to staging, a developer looks up the id of a cancelled order in the stored orders.
  2. The developer exports the orders and opens the file.
  3. That id is not in the file, and no line has the status `cancelled`.

## 7. Units

| Unit | Owned paths | Blocked by | Gate |
|---|---|---|---|
| U1 Leave out cancelled orders | `src/export-orders.js` | None | `npm run lint` |

## 8. Failure modes and detection

| Failure | Detected by |
|---|---|
| A cancelled order is stored with another spelling, so it is not skipped | The orders are refused when they are read, and the export answers 500 (F4) |

## 9. Rollout and migration

One commit. The next export after the deploy has no cancelled orders. No data and no setting changes. To roll back, revert the commit.

## 10. Out of scope

- The files that finance has already imported: finance corrects its own books.
- A list of the cancelled orders: nobody asked for one (F1).
EOF

git add -A
git commit -q -m "Add the order export and the spec for cancelled orders"
