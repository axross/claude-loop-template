import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";
import { describe, it } from "node:test";
import { readWorkflow } from "../workflow-reader.mjs";

const workflow = structuredClone(readWorkflow(".github/workflows/actions-relock.yaml"));
const { relock, propose, report } = workflow.jobs;
const COMPOSITES = ["relock-actions-lock", "propose-actions-relock", "report-actions-relock"];
const SECRET = "ACTIONS_RELOCK_TOKEN";
const SCRIPTS = [
  ".github/actions/propose-actions-relock/propose-actions-relock.sh",
  ".github/actions/report-actions-relock/report-actions-relock.sh",
];

describe("Actions Relock workflow", () => {
  it("runs every Friday at 17:00 UTC and on demand, one run at a time", () => {
    assert.deepEqual(workflow.on, {
      schedule: [{ cron: "0 17 * * 5" }],
      workflow_dispatch: null,
    });
    assert.deepEqual(workflow.concurrency, {
      group: "${{ github.workflow }}",
      "cancel-in-progress": "false",
    });
  });

  it("has three jobs on a hosted runner with a 15-minute timeout and the least access each needs", () => {
    assert.deepEqual(Object.keys(workflow.jobs), ["relock", "propose", "report"]);
    assert.deepEqual(workflow.permissions, { contents: "read" });
    for (const job of [relock, propose, report]) {
      assert.equal(job["runs-on"], "ubuntu-latest");
      assert.equal(job["timeout-minutes"], "15");
    }
    assert.deepEqual(relock.permissions, { contents: "read" });
    assert.deepEqual(propose.permissions, { contents: "read" });
    assert.deepEqual(report.permissions, { contents: "read", issues: "write" });
  });

  it("gives the optional secret to the propose job and no other job", () => {
    const jobs = { relock, propose, report };
    const holders = Object.entries(jobs)
      .filter(([, job]) => JSON.stringify(job).includes(SECRET))
      .map(([name]) => name);
    assert.deepEqual(holders, ["propose"]);
    assert.equal(propose.steps.at(-1).with["github-token"], "${{ secrets." + SECRET + " }}");
    for (const [name, job] of Object.entries(jobs)) {
      assert.ok(!/secrets\./.test(JSON.stringify(job).replace("secrets." + SECRET, "")), `${name} reads another secret`);
    }
  });

  it("uses third-party code only through the relock composite, and GitHub's checkout elsewhere", () => {
    const external = (job) =>
      job.steps.flatMap((step) => (step.uses && !step.uses.startsWith("$/") ? [step.uses] : []));
    assert.deepEqual(external(relock), ["actions/checkout@v7"]);
    assert.deepEqual(external(propose), ["actions/checkout@v7"]);
    assert.deepEqual(external(report), ["actions/checkout@v7"]);
    assert.deepEqual(
      relock.steps.map((step) => step.uses),
      ["actions/checkout@v7", "$/.github/actions/relock-actions-lock"],
    );
  });

  it("calls the composites only through $/ and checks out without persisting credentials", () => {
    const used = Object.values(workflow.jobs).flatMap((job) =>
      job.steps.flatMap((step) => (step.uses?.includes(".github/actions") ? [step.uses] : [])),
    );
    assert.deepEqual(used, COMPOSITES.map((name) => `$/.github/actions/${name}`));
    for (const job of Object.values(workflow.jobs)) {
      const checkout = job.steps[0];
      assert.equal(checkout.uses, "actions/checkout@v7");
      assert.deepEqual(checkout.with, { "persist-credentials": "false" });
    }
  });

  it("reports whenever the relock succeeded and the run was not cancelled", () => {
    assert.equal(propose.needs, "relock");
    assert.equal(propose.if, "needs.relock.outputs.changed == 'true'");
    assert.deepEqual(report.needs, ["relock", "propose"]);
    assert.equal(report.if, "${{ !cancelled() && needs.relock.result == 'success' }}");
  });
});

// the anchor of a heading as GitHub makes it: lower case, punctuation dropped, spaces turned into hyphens.
function anchorsOf(path) {
  let fenced = false;
  const anchors = new Set();
  for (const line of readFileSync(path, "utf8").split("\n")) {
    if (/^\s*(```|~~~)/.test(line)) fenced = !fenced;
    const heading = !fenced && line.match(/^#{1,6}\s+(.+?)\s*#*$/);
    if (heading) {
      anchors.add(heading[1].toLowerCase().replace(/[^\p{L}\p{N} _-]/gu, "").replace(/ /g, "-"));
    }
  }
  return anchors;
}

describe("documentation links of the relock scripts", () => {
  for (const script of SCRIPTS) {
    it(`${script} links only to documents and headings that exist`, () => {
      const source = readFileSync(script, "utf8");
      const documents = Object.fromEntries([...source.matchAll(/^(\w+)_document=(\S+)$/gm)].map((m) => [m[1], m[2]]));
      const anchors = Object.fromEntries([...source.matchAll(/^(\w+)_anchor=(\S+)$/gm)].map((m) => [m[1], m[2]]));
      assert.ok(Object.keys(anchors).length > 0, "the script names no anchor");
      for (const [name, document] of Object.entries(documents)) {
        assert.ok(existsSync(document), `${document} does not exist`);
        assert.ok(name in anchors, `${name}_document has no ${name}_anchor`);
      }
      for (const [name, anchor] of Object.entries(anchors)) {
        assert.ok(name in documents, `${name}_anchor has no ${name}_document`);
        assert.ok(anchorsOf(documents[name]).has(anchor), `${documents[name]} has no heading for #${anchor}`);
      }
    });
  }

  it("names the documentation page that the secret notice points at", () => {
    const source = readFileSync(SCRIPTS[0], "utf8");
    const pages = [...source.matchAll(/see (docs\/[\w./-]+\.md)/g)].map((m) => m[1]);
    assert.ok(pages.length > 0);
    for (const page of pages) assert.ok(existsSync(page), `${page} does not exist`);
  });
});
