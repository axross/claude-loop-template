# Diagnose a skill refresh

## The Lockfile

`skills-lock.json` is the install lockfile — analogous to `package-lock.json`. It records each distributable skill's `source`, `sourceType`, and a `computedHash` of the installed content, and is committed so the installed state is reproducible and drift is detectable. Repository-local skills never appear in it.

Since `skills@1.5.22`, the CLI writes a `local` `source` as a path relative to the lockfile's own directory — `/`-separated, so it stays portable across checkouts and platforms — rather than as an absolute path. It falls back to an absolute one only where no relative path exists, as when the source sits on a different filesystem root. Refreshing any single skill rewrites every `local` entry's `source` through that same normalization, not only the one refreshed, so a targeted refresh can change path spellings for skills you did not edit. A CLI older than 1.5.22 still writes the absolute form, so a checkout's lockfile can carry either form depending on which version last ran the install.

Verified against the [`v1.5.22` release notes](https://github.com/vercel-labs/skills/releases/tag/v1.5.22), published 2026-08-05.

Re-installing from an owned local source after editing it is not a pin update. Pinning a skill source is separate from which CLI version a project runs: a refresh under a different CLI version can rewrite entries the project did not mean to change. Where the project has recorded no version, the plain `npx skills` form stays canonical.

**Guidelines:**

- MUST commit `skills-lock.json` and regenerate it by running the install command, never by hand-editing.
- MUST treat a `computedHash` change with no corresponding source edit as install drift to investigate, not to blindly commit.
- MAY pin a non-local installed skill source to a revision.
- MUST NOT update a pin on a non-local skill source automatically; a pin refresh is a deliberate, scoped change that re-checks recorded deviations.
- SHOULD treat a CLI "update available" result as information, not as a reason to refresh.
- SHOULD run the CLI at the version the project recorded for its lockfile, in place of the bare `npx skills` in the install commands, and record that version where contributors will find it; where none is recorded and the bare form aborts with `could not determine executable to run`, retry once with an explicit version specifier (`npx --yes skills@latest …`).
- SHOULD treat a diff confined to equivalent spellings of `local` `source` paths, with unchanged hashes, as path normalization. Resolve each path from the lockfile directory to confirm it still identifies the same source. Check which CLI version last ran the install if the spellings alternate.

## Installed-Copy Drift Check

The bundled Node script compares each distributable source directory with its installed copy, file by file and byte for byte. Run it before a later install can overwrite an unexpected edit.

**Example:**

```bash
# Substitute the skill root the host reads (.claude/skills, .agents/skills, …).
node skills/agent-skill-management/scripts/check-installed-copies.mjs skills .claude/skills
```

Supply the actual source and installation roots. The check reports missing, extra or changed files, missing installations, and installed skills without a source or a `--local <name>` declaration. Repeat `--local` for each repository-local skill. The checker ignores the lockfile, which records the last installation and cannot reveal later edits on disk.

It exits 0 when every installed copy matches, 1 on drift, and 2 on a bad invocation or a root that is not a directory.

**Guidelines:**

- MUST run this check after any change to a distributable skill, and treat exit 1 as a forgotten reinstall or a hand-edited copy rather than as a reason to edit the installed tree.
- MUST name both roots explicitly at every call site, including the project's own gate, since the check cannot infer a layout it was not told.
- MUST register every repository-local skill through `--local` (or the set inside a project's own copy) rather than letting a sourceless installed skill pass, or a DELETED source becomes indistinguishable from a deliberate one.
- SHOULD wire it into the project's merge gate: it is offline and deterministic, which is exactly what a gate needs.
