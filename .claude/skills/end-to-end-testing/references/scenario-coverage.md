# E2E Scenario Coverage

Start with the user or client affected by the change. Choose an action whose failure would matter to them, and name the result that shows it worked. For a card-list filter, the visitor should see the matching card and see the other card disappear. A test that only opens the list misses that outcome.

Without a catalog, find or write the test that asserts the outcome and [run its file](./commands.md#running-e2e-tests). Scenario coverage is optional and recommended for tracking gaps. Projects that adopt it use the catalog, tags, and coverage gate together. Start with the [example catalog](../assets/scenarios.example.md) and choose a row by the affected area and priority.

## A Card-Filter Journey

The `cards.browse` row describes a visitor browsing and filtering the card list. Its test in `e2e/tests/routes/cards/page.test.ts` uses a fixture with two cards, Atlas (a map) and Ember (a spell).

```ts
import { expect, test } from "@playwright/test";

test(
  "Filtering to maps shows only the map card",
  {
    tag: ["@scenario:cards.browse", "@area:cards", "@priority:must", "@smoke"],
  },
  async ({ page }) => {
    const cards = page.getByTestId("cards");
    const atlas = cards.getByTestId("atlas-card");
    const ember = cards.getByTestId("ember-card");

    await test.step("Browse the card list", async () => {
      await page.goto("/cards");
      await expect(atlas).toBeVisible();
      await expect(ember).toBeVisible();
    });

    await test.step("Filter to maps", async () => {
      await cards.getByTestId("type-filter").selectOption("map");
      await expect(ember).toBeHidden();
      await expect(atlas).toBeVisible();
    });
  },
);
```

Use the scenario tag to [run the asserting test](./commands.md#running-e2e-tests).

## Why Measure Journey Coverage?

Line coverage counts code that a test executes even when it checks no outcome. Collecting it requires an instrumented build and adds time to each run. A catalog shows intended journeys that lack a passing test using results the suite already produces. An incomplete catalog inflates the percentage, so review the journey list alongside the code and gate critical journeys first.

## Mechanism

Three pieces, joined by a stable scenario id:

- **Catalog** — a human-authored journey list (for example `e2e/scenarios.md`) with one row per journey: a stable dotted id (e.g. `cards.browse`), a title, an area, and a priority of `must` | `should` | `may`. This list is the coverage _denominator_.
- **Tags** — each test declares which journeys it asserts through whatever tag mechanism the runner offers: a `@scenario:<id>` join tag (a test may carry several), plus optional `@area:<area>` / `@priority:<priority>` facet tags for filtered runs and grouped reporting, and an `@smoke` selection tag marking the fast pre-gate subset. Adapt the syntax to the runner.
- **Reporter/gate** — the project's coverage tool joins each row to passing results by its scenario tag. It reports `covered/total` overall and per priority, lists uncovered journeys, and enforces the phased gate below. Read tags from both `tags` and `title`. Normalize runner-specific scenario tags to `@scenario:<id>`.

**How tags attach across runners** (the join is the same; only the syntax differs):

| Runner        | Where the tag lives                                         |
| ------------- | ----------------------------------------------------------- |
| Playwright    | the `tag` option: `test("…", { tag: ["@scenario:id"] }, …)` |
| Vitest / Jest | appended to the test title: `it("… @scenario:id", …)`       |
| Maestro       | the flow config `tags:` list: `- scenario:id`               |

**Guidelines:**

- MUST author the catalog as a human-reviewable file, not a list in code, so journey completeness is judged in review.
- MUST add a catalog row when a change introduces a new user-facing journey, in the same change as the test that asserts it.
- MUST tag the test that **asserts** the journey's outcome — never a test that merely passes through the journey on its way elsewhere; executed ≠ asserted, and a tag on a pass-through test overstates coverage.
- MUST NOT rename a scenario id without updating every tag that references it in the same change — the id is the contract between catalog and tests.
- MUST keep facet tags (area, priority) consistent with the tagged scenario's catalog row, so filtered runs and grouped reports stay trustworthy; the gate flags a facet that disagrees with any scenario the test tags.
- SHOULD carry an `@area` / `@priority` facet only when it matches every scenario the test asserts — a test spanning scenarios from different areas or priorities should carry the `@scenario` tags alone (or be split), so the facet check stays meaningful.
- SHOULD keep genuinely-untested journeys in the catalog with an honest priority so the report shows real gaps; tests for those gaps can follow. When the journey itself is retired, remove its row and tags together.
- MUST count a scenario as covered only when a **passing** test carries its tag; a failing or skipped test contributes no coverage.

## Phased Gate

Gating in phases lets the metric land before coverage is complete: pin the critical journeys first, grow breadth without blocking every merge.

**Guidelines:**

- MUST hard-gate `must`-priority scenarios at 100% first: a `must` row with no passing asserting test blocks.
- MUST fail the run on structural tag errors — an unknown scenario id, or a facet tag that disagrees with the catalog — in every phase; a silently mis-joined tag corrupts the metric.
- SHOULD keep `should` / `may` coverage report-only until the `must` gate is stable, then tighten deliberately.
- SHOULD keep the default e2e run threshold-free (report plus structural errors only) so it stays fast, and enforce the `must` gate in a dedicated coverage command or CI job.
- MUST NOT treat a green coverage gate as e2e verification on its own — the gate checks tag bookkeeping; only the test run proves the journeys pass.

## Where the Gate Lives

The reporter can be an out-of-band script that reads the runner's machine-readable report, or an in-suite meta-test that runs inside the suite itself. Either works; pick the one that fits the runner.

**Guidelines:**

- SHOULD split the gate into a runner-agnostic core that parses the catalog and a normalized `{ title, tags, status }` results array, plus a thin per-runner adapter that maps the runner's own report into that array — so switching runners replaces the adapter and leaves the join and gate logic untouched.
- MAY instead implement the gate as an in-suite meta-test when that is simpler for the runner. It can check declared tags against the catalog from source files. Counting a row as covered still requires the asserting test's passing result.
- SHOULD keep the gate fast and free of the system under test (pure file/report bookkeeping) so it can run anywhere, including where the app cannot be launched.
