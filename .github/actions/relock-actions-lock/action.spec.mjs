import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { describe, it } from 'node:test';
import { fileURLToPath } from 'node:url';
import { readWorkflow } from '../../scripts/workflow-reader.mjs';

/**
 * guards the relock-actions-lock composite: it relocks with the locked `github/gh-actions-lock` verify
 * action, collects the result and uploads the relocked lockfile as the artifact that the propose and report
 * composites read. it takes no input and holds no secret and no write
 * token (the verify action reads with the job's read-only token). it also pins the environment of its
 * script step against that script's own `--list-env`, and that the workflow that calls it passes only inputs
 * it declares. a pull request can edit this spec, so it flags an accidental change only.
 */
const ROOT = join(dirname(fileURLToPath(import.meta.url)), '..', '..', '..');
const NAME = 'relock-actions-lock';
const ACTION_PATH = `.github/actions/${NAME}/action.yml`;
const COLLECT_SCRIPT = `.github/actions/${NAME}/collect-actions-relock.sh`;
const VERIFY_ACTION = 'github/gh-actions-lock@verify/v0.5.1';
const SECRET = 'ACTIONS_RELOCK_TOKEN';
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

/** the one step of the composite with the given name. */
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

  it('relocks with the locked verify action, with no onboarding and no narrowing', () => {
    assert.deepEqual(
      action.runs.steps.map((candidate) => candidate.name),
      ['Relock Workflow Dependencies', 'Collect Relock Result', 'Upload Relock Result'],
    );
    assert.deepEqual(action.runs.steps[0], {
      name: 'Relock Workflow Dependencies',
      uses: VERIFY_ACTION,
      with: { args: '--relock --no-onboard --no-narrow' },
    });
  });

  it('takes no input and contains no secret and no token', () => {
    assert.equal(action.inputs, undefined);
    assert.ok(!text.includes('secrets.'), 'the composite references a secret');
    assert.ok(!text.includes('github.token'), 'the composite passes the job token to a step');
    assert.ok(!text.includes(SECRET));
  });

  it('hands the relocked lockfile over as one artifact, only when something changed, and outputs whether it did', () => {
    const collect = step(action, 'Collect Relock Result');
    const upload = step(action, 'Upload Relock Result');

    assert.equal(collect.id, 'collect');
    assert.equal(parseBashRun(collect.run).path, '"$GITHUB_ACTION_PATH/collect-actions-relock.sh"');
    assert.equal(upload.if, "steps.collect.outputs.changed == 'true'");
    assert.equal(upload.uses, 'actions/upload-artifact@v7');
    assert.equal(upload.with.name, 'actions-relock');
    assert.equal(upload.with.path, parseBashRun(collect.run).argument);
    assert.equal(upload.with['if-no-files-found'], 'error');
    // a re-run of the jobs after a failed propose uploads under the same name again
    assert.equal(upload.with.overwrite, 'true');
    assert.deepEqual(Object.keys(action.outputs), ['changed']);
    assert.equal(action.outputs.changed.value, '${{ steps.collect.outputs.changed }}');
  });

  it('declares every variable that the collect script reads, and runs it under bash', () => {
    const collect = step(action, 'Collect Relock Result');

    assert.equal(collect.shell, 'bash');
    assert.deepEqual(Object.keys(collect.env ?? {}).sort(), listEnv(COLLECT_SCRIPT).sort());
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
