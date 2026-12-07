import { lstat, readFile, readdir, realpath, stat } from "node:fs/promises";
import { isAbsolute, join, relative, resolve, sep } from "node:path";

import { captureLinkContext, createParser } from "./links.mjs";

/** split only a leading, explicitly closed YAML block, retaining original offsets. */
function frontmatter(raw) {
  const lines = raw.match(/[^\r\n]*(?:\r\n|\r|\n|$)/g).filter(Boolean);
  if (!/^\uFEFF?---[ \t]*(?:\r\n|\r|\n)$/.test(lines[0] ?? "")) return null;
  let end = lines.findIndex((line, i) => i > 0 && /^---[ \t]*(?:\r\n|\r|\n)?$/.test(line));
  if (end === -1) return null;
  const boundary = lines.slice(0, end + 1).join("").length;
  return {
    source: lines.slice(1, end).join(""),
    body: raw.slice(boundary),
    bodyOffset: end + 1,
  };
}

/**
 * capture explicit skill/collection inputs and optional focused files.
 * files inside declared roots select a partial document set; other files get standard checks only.
 * @throws on empty inputs, missing parents, unreadable files, invalid UTF-8, directory cycles or escaping reference directories
 */
export async function createContext({ skills = [], collections = [], files = [] } = {}) {
  const individualRoots = skills.map(resolvePath);
  const collectionRoots = collections.map(resolvePath);
  const roots = [...individualRoots, ...collectionRoots];
  const skillDirs = new Set(individualRoots);
  const collectionMembers = [];
  for (const root of new Set(collectionRoots)) {
    const entries = await readdir(root);
    const parents = [];
    for (const entry of entries.sort()) {
      const path = join(root, entry);
      if ((await stat(path)).isDirectory()) {
        skillDirs.add(path);
        parents.push(join(path, "SKILL.md"));
      }
    }
    if (!parents.length) throw new Error(`Empty skill collection: ${root}`);
    collectionMembers.push({ root, parents });
  }
  const documents = new Map();
  const identities = new Map();
  const parser = createParser();
  const canonicalRoots = new Map();
  const snapshots = new Map();
  async function readSnapshot(identity) {
    if (!snapshots.has(identity)) {
      snapshots.set(identity, readFile(identity).then((bytes) => ({
        bytes, raw: new TextDecoder("utf-8", { fatal: true, ignoreBOM: true }).decode(bytes),
      })));
    }
    return snapshots.get(identity);
  }
  function parseBody(body) {
    const normalized = body.replace(/\r\n?/g, "\n");
    return parser.parse(normalized.endsWith("\n") ? normalized : `${normalized}\n`, {});
  }

  /** capture the bytes once; the parser-only newline prevents loss of empty final container lines. */
  async function add(path, kind, skillDir) {
    if (documents.has(path)) return;
    const identity = await realpath(path);
    const { bytes, raw } = await readSnapshot(identity).catch((error) => {
      if (error.code === "ERR_ENCODING_INVALID_ENCODED_DATA") {
        throw new Error(`Invalid UTF-8 in ${path}`, { cause: error });
      }
      throw error;
    });
    const block = kind === "skill" ? frontmatter(raw) : null;

    documents.set(path, {
      path, kind, skillDir, raw, bytes, frontmatter: block,
      bodyOffset: block?.bodyOffset ?? 0,
      tokens: parseBody(block?.body ?? raw),
    });
    if (!identities.has(identity) || kind === "skill") identities.set(identity, path);
  }

  /** follow internal directory links only; file aliases keep their explicit inventory kind. */
  async function references(dir, skillDir, skillRoot, ancestors = new Set()) {
    const actual = await realpath(dir);
    const target = relative(skillRoot, actual);
    if (target === ".." || target.startsWith(`..${sep}`) || isAbsolute(target)) {
      throw new Error(`Reference directory escapes skill root: ${dir}`);
    }
    if (ancestors.has(actual)) throw new Error(`Reference directory cycle: ${dir}`);
    const next = new Set([...ancestors, actual]);
    for (const name of (await readdir(dir)).sort()) {
      const path = join(dir, name);
      const entry = await stat(path);
      if (entry.isDirectory()) await references(path, skillDir, skillRoot, next);
      else if (entry.isFile() && name.endsWith(".md")) await add(path, "reference", skillDir);
    }
  }

  for (const dir of skillDirs) {
    if (!(await stat(dir)).isDirectory()) throw new Error(`Not a skill directory: ${dir}`);
    canonicalRoots.set(dir, await realpath(dir));
    await add(join(dir, "SKILL.md"), "skill", dir);
    const refDir = join(dir, "references");
    let info;
    try { info = await lstat(refDir); }
    catch (error) { if (error.code !== "ENOENT") throw error; }
    if (info) {
      if (info.isSymbolicLink()) info = await stat(refDir);
      if (!info.isDirectory()) throw new Error(`Not a references directory: ${refDir}`);
      await references(refDir, dir, canonicalRoots.get(dir));
    }
  }
  const declared = new Map(documents);
  const selected = [];
  for (const file of files.map(resolvePath)) {
    const path = documents.has(file) ? file : identities.get(await realpath(file)) ?? file;
    selected.push(path);
    if (!documents.has(path)) {
      if (!path.endsWith(".md")) throw new Error(`Not a Markdown file: ${path}`);
      await add(path, "markdown", null);
    }
  }
  if (selected.length) {
    for (const path of documents.keys()) if (!selected.includes(path)) documents.delete(path);
  }
  if (!documents.size) throw new Error("No documents selected; provide explicit skill or collection roots or files.");
  const linkContext = await captureLinkContext({ documents, declared, identities, canonicalRoots, readSnapshot, parseBody });
  return { roots, individualRoots, collectionMembers, skillDirs: [...skillDirs], documents, declared, partial: selected.length > 0, ...linkContext };
}

const resolvePath = (path) => resolve(path);
