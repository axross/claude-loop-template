import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';
import { readWorkflow } from '../../scripts/workflow-reader.mjs';

/**
 * guards the report-actions-relock composite: it downloads the artifact that the relock-actions-lock
 * composite uploads, only when something changed, and runs one script with the job's `github.token`, which
 * appears once, in that step's `env`. it has no input for a token. it uses only a first-party action besides
 * that script. it also pins the environment of its script step against that script's own `--list-env`, and that
 * the workflow that calls it passes only inputs it declares and every required one. a pull request can edit this
 * spec, so it flags an accidental change only.
 */
const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..', '..', '..');
const NAME = 'report-actions-relock';
const ACTION_PATH = `.github/actions/${NAME}/action.yml`;
const REPORT_SCRIPT = `.github/actions/${NAME}/report-actions-relock.sh`;
const RELOCK_ACTION_PATH = '.github/actions/relock-actions-lock/action.yml';
const FIRST_PARTY_ACTIONS = ['actions/download-artifact@v8'];
const CALLERS = ['actions-relock'];

function loadYaml(path) {
  return structuredClone(readWorkflow(join(ROOT, path)));
}

/** every step of the named workflows that calls this composite. */
function calls() {
  return CALLERS.flatMap((workflow) =>
    Object.values(loadYaml(`.github/workflows/${workflow}.yaml`).jobs).flatMap((job) =>
      (job.steps ?? []).filter((step) => step.uses === `$/.github/actions/${NAME}`),
    ),
  );
}

/** the one step of a composite with the given name. */
function step(action, name) {
  const matches = action.runs.steps.filter((candidate) => candidate.name === name);
  assert.equal(matches.length, 1, `expected exactly one step named "${name}"`);
  return matches[0];
}

/** the script path and its one argument of a step's `run:`, which must be a single `bash <path> <dir>` line. */
function parseBashRun(run) {
  assert.equal(typeof run, 'string');
  const words = run.trim().split(/\s+/);
  assert.equal(words.length, 3, `run is not "bash <script> <directory>": ${run}`);
  assert.equal(words[0], 'bash');
  return { path: words[1], argument: words[2] };
}

function listEnv(path) {
  const result = spawnSync('bash', [join(ROOT, path), '--list-env'], { encoding: 'utf8' });
  assert.equal(result.status, 0, result.stderr);
  return result.stdout.split('\n').filter(Boolean);
}

describe(NAME, () => {
  const text = readFileSync(join(ROOT, ACTION_PATH), 'utf8');
  const action = loadYaml(ACTION_PATH);
  const upload = step(loadYaml(RELOCK_ACTION_PATH), 'Upload Relock Result');
  const download = step(action, 'Download Relock Result');
  const report = step(action, 'Report Moved Action Refs');

  it('downloads the artifact that the relock composite uploads, only when something changed', () => {
    assert.deepEqual(
      action.runs.steps.map((candidate) => candidate.name),
      ['Download Relock Result', 'Report Moved Action Refs'],
    );
    // no artifact exists when nothing changed, so the composite downloads it only then
    assert.equal(download.if, "inputs.changed == 'true'");
    assert.equal(download.uses, 'actions/download-artifact@v8');
    assert.equal(download.with.name, upload.with.name);
    assert.equal(download.with.path, parseBashRun(report.run).argument);
  });

  it('runs only a first-party action and one script, under bash', () => {
    assert.deepEqual(
      action.runs.steps.flatMap((candidate) => (candidate.uses === undefined ? [] : [candidate.uses])),
      FIRST_PARTY_ACTIONS,
    );
    assert.equal(report.shell, 'bash');
    assert.equal(parseBashRun(report.run).path, '"$GITHUB_ACTION_PATH/report-actions-relock.sh"');
  });

  it('has no token input and gives the job token to the report script and to nothing else', () => {
    assert.ok(!Object.keys(action.inputs).some((input) => /token|secret/i.test(input)), 'a token or secret input');
    assert.equal(text.split('github.token').length - 1, 1, 'github.token must appear exactly once');
    assert.equal(report.env.GH_TOKEN, '${{ github.token }}');
    assert.ok(!text.includes('secrets.'), 'the composite references a secret');
  });

  it('declares every variable that the report script reads, and maps each input into one', () => {
    assert.deepEqual(Object.keys(action.inputs), ['changed', 'propose-result', 'propose-outcome', 'propose-pull-request', 'assignee']);
    assert.equal(action.inputs.changed.required, 'true');
    assert.deepEqual(Object.keys(report.env).sort(), listEnv(REPORT_SCRIPT).sort());
    for (const input of Object.keys(action.inputs)) {
      assert.equal(
        report.env[input.toUpperCase().replaceAll('-', '_')],
        `\${{ inputs.${input} }}`,
        `the env does not map the input ${input} to its variable`,
      );
    }
  });

  it('calls no local action through $/, which needs a newer runner inside an action manifest', () => {
    assert.ok(!text.includes('$/'), 'the composite uses $/');
  });

  it('puts every input in env, never in a run line', () => {
    for (const candidate of action.runs.steps) {
      if (candidate.run !== undefined) assert.ok(!candidate.run.includes('${{'), `${candidate.name} inlines an expression`);
    }
  });

  it('is called by a workflow that passes only declared inputs and every required one', () => {
    const used = calls();

    assert.ok(used.length > 0, `no workflow step calls ${NAME}`);
    for (const call of used) {
      for (const input of Object.keys(call.with ?? {})) {
        assert.ok(input in (action.inputs ?? {}), `a caller passes the undeclared input ${input}`);
      }
      for (const [input, declaration] of Object.entries(action.inputs ?? {})) {
        if (declaration.required === 'true') assert.ok(input in (call.with ?? {}), `a caller lacks the required input ${input}`);
      }
    }
  });
});
