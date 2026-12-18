import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';
import { readWorkflow } from '../../scripts/workflow-reader.mjs';

/**
 * guards the propose-actions-relock composite: it downloads the artifact that the relock-actions-lock
 * composite uploads and runs one script with the optional `github-token` input, which reaches the script step's
 * `GH_TOKEN` and nothing else. it uses only a first-party action besides that script. it also pins the
 * environment of its script step against that script's own `--list-env`, its outputs, and that the workflow that
 * calls it passes only inputs it declares. a pull request can edit this spec, so it flags an accidental change only.
 */
const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..', '..', '..');
const NAME = 'propose-actions-relock';
const ACTION_PATH = `.github/actions/${NAME}/action.yml`;
const PROPOSE_SCRIPT = `.github/actions/${NAME}/propose-actions-relock.sh`;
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
  const propose = step(action, 'Propose Relock Pull Request');

  it('downloads the artifact that the relock composite uploads, into the directory the script reads', () => {
    assert.deepEqual(
      action.runs.steps.map((candidate) => candidate.name),
      ['Download Relock Result', 'Propose Relock Pull Request'],
    );
    assert.equal(download.uses, 'actions/download-artifact@v8');
    assert.equal(download.with.name, upload.with.name);
    assert.equal(download.with.path, parseBashRun(propose.run).argument);
  });

  it('runs only a first-party action and one script, under bash', () => {
    assert.deepEqual(
      action.runs.steps.flatMap((candidate) => (candidate.uses === undefined ? [] : [candidate.uses])),
      FIRST_PARTY_ACTIONS,
    );
    assert.equal(propose.shell, 'bash');
    assert.equal(parseBashRun(propose.run).path, '"$GITHUB_ACTION_PATH/propose-actions-relock.sh"');
  });

  it('gives the optional github-token input to the propose script and to nothing else', () => {
    assert.equal(action.inputs['github-token'].required, 'false', 'the token is optional: without it the script prints a notice');
    assert.equal(text.split('inputs.github-token').length - 1, 1, 'inputs.github-token must appear exactly once');
    assert.deepEqual(propose.env, { GH_TOKEN: '${{ inputs.github-token }}' });
    assert.ok(!text.includes('secrets.'), 'the composite references a secret');
    assert.ok(!text.includes('github.token'), 'the composite uses the job token');
  });

  it('outputs what the propose step records, and the step is identified for them', () => {
    assert.equal(propose.id, 'propose');
    assert.deepEqual(Object.fromEntries(Object.entries(action.outputs).map(([key, value]) => [key, value.value])), {
      outcome: '${{ steps.propose.outputs.outcome }}',
      'pull-request': '${{ steps.propose.outputs.pull-request }}',
    });
  });

  it('declares every variable that the propose script reads from the workflow', () => {
    assert.deepEqual(Object.keys(propose.env ?? {}).sort(), listEnv(PROPOSE_SCRIPT).sort());
  });

  it('keeps the default proposal branch actions-relock for the default branch', () => {
    assert.match(readFileSync(join(ROOT, PROPOSE_SCRIPT), 'utf8'), /^default_proposal_branch=actions-relock$/m);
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
