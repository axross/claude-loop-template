import { lstat, readdir, readlink, realpath, stat } from "node:fs/promises";
import { dirname, isAbsolute, join, relative, resolve, sep } from "node:path";

import MarkdownIt from "markdown-it";

/** inline tokens lack source maps, and rendered text loses newlines inside link titles and code. */
export function createParser() {
  const parser = new MarkdownIt({ html: true });
  parser.inline.State = class extends MarkdownIt.StateInline {
    sourceLine(token) {
      this.line ??= 0;
      this.nextNewline ??= this.src.indexOf("\n");
      while (this.nextNewline >= 0 && this.nextNewline < this.pos) {
        this.line++;
        this.nextNewline = this.src.indexOf("\n", this.nextNewline + 1);
      }
      token.map = [this.line, this.line + 1];
      return token;
    }
    pushPending() {
      // plain text is flushed when a break or another inline construct begins.
      return this.sourceLine(super.pushPending());
    }
    push(type, tag, nesting) {
      return this.sourceLine(super.push(type, tag, nesting));
    }
  };
  return parser;
}

function localDestination(document, href, lineNumber) {
  if (!href || href.startsWith("//")) return null;
  if (/^[a-z]:(?:\/(?!\/)|%2f|%5c)/i.test(href)) {
    return { href, lineNumber, boundaryError: "Windows drive-absolute file destination is outside the skill" };
  }
  if (/^[a-z][a-z0-9+.-]*:/i.test(href)) return null;
  const hash = href.indexOf("#");
  const resource = hash < 0 ? href : href.slice(0, hash);
  const fragment = hash < 0 ? "" : href.slice(hash + 1);
  const spelling = resource.split("?", 1)[0];
  const link = { href, lineNumber, fragment, sameDocument: spelling === "" };
  try {
    const decoded = decodeURIComponent(spelling);
    link.requiresDirectory = /\/(?:\.{1,2})?$/.test(decoded.replaceAll(sep, "/"));
    link.path = spelling ? resolve(dirname(document.path), decoded) : document.path;
  } catch (error) {
    if (!(error instanceof URIError)) throw error;
    link.boundaryError = "Invalid UTF-8 in file destination";
    return link;
  }
  if (spelling && !/^(?:\.\/|\.\.\/)/.test(spelling)) {
    link.boundaryError = "File destination must start with ./ or ../";
  }
  return link;
}

function localLinks(document) {
  const links = [];
  let start = 0;
  for (const token of document.tokens) {
    // table cells inherit their row's line; paragraphs and headings have their own map.
    if (token.map) start = token.map[0];
    if (token.type !== "inline") continue;
    for (const child of token.children) {
      const image = child.type === "image";
      if (!image && child.type !== "link_open") continue;
      const href = child.attrGet(image ? "src" : "href");
      // native MD051 handles bare hyperlinks and reference definitions, but skips inline images.
      if (href?.startsWith("#") && (!image || child.meta?.label)) continue;
      const line = document.bodyOffset + start + child.map[0] + 1;
      const link = localDestination(document, href, line);
      if (link) links.push({ ...link, image });
    }
  }
  return links;
}

function headingAnchors(tokens) {
  const anchors = new Set();
  const nextSuffix = new Map();
  for (let i = 0; i < tokens.length; i++) {
    if (tokens[i].type !== "heading_open") continue;
    const text = tokens[i + 1].children
      .filter((child) => child.type === "text" || child.type === "code_inline")
      .map((child) => child.content).join("");
    const base = text.toLowerCase().replace(/[^\p{L}\p{M}\p{N} _-]/gu, "").replaceAll(" ", "-");
    let slug = base;
    let suffix = nextSuffix.get(base) ?? 1;
    while (anchors.has(slug)) slug = `${base}-${suffix++}`;
    anchors.add(slug);
    nextSuffix.set(base, suffix);
  }
  return anchors;
}

function contains(root, path) {
  const delta = relative(root, path);
  return delta !== ".." && !delta.startsWith(`..${sep}`) && !isAbsolute(delta);
}

/** resolve a missing tail through its nearest existing ancestor, following dangling aliases explicitly. */
async function canonicalBoundary(root, path, followed = new Set()) {
  for (let ancestor = path; ; ancestor = dirname(ancestor)) {
    try {
      const actual = await realpath(ancestor);
      if (!contains(root, actual)) return { error: "Canonical destination escapes skill root" };
      return ancestor === path ? { actual } : {};
    } catch (error) {
      if (!["ENOENT", "ENOTDIR"].includes(error.code)) {
        if (error.code || error instanceof TypeError) return { error: `Cannot establish file boundary (${error.code ?? error.message})` };
        throw error;
      }
    }
    try {
      if ((await lstat(ancestor)).isSymbolicLink()) {
        if (followed.has(ancestor)) return { error: "Cannot establish boundary of cyclic symlink" };
        followed.add(ancestor);
        const target = resolve(dirname(ancestor), await readlink(ancestor), relative(ancestor, path));
        const boundary = await canonicalBoundary(root, target, followed);
        // a reconstructed target can prove containment, but the original path failed realpath.
        return boundary.error ? boundary : {};
      }
    } catch (error) {
      if (!["ENOENT", "ENOTDIR"].includes(error.code)) return { error: `Cannot establish file boundary (${error.code})` };
    }
    if (ancestor === dirname(ancestor)) throw new Error(`Missing filesystem root for ${path}`);
  }
}

/** without a listing, metadata lookups can distinguish spellings on a searchable directory. */
async function spellingError(directory, name, listings) {
  if (!listings.has(directory)) {
    try {
      listings.set(directory, new Set(await readdir(directory)));
    } catch (error) {
      if (error.code !== "EACCES" && error.code !== "EPERM") throw error;
      listings.set(directory, null);
    }
  }
  const names = listings.get(directory);
  if (names) return names.has(name) ? null : "Markdown target does not exist with that spelling";

  const original = await lstat(join(directory, name), { bigint: true });
  const variants = new Set([name.normalize("NFC"), name.normalize("NFD")]);
  let offset = 0;
  for (const letter of name) {
    for (const variant of [letter.toLowerCase(), letter.toUpperCase()]) {
      if (variant !== letter) variants.add(name.slice(0, offset) + variant + name.slice(offset + letter.length));
    }
    offset += letter.length;
  }
  variants.delete(name);
  for (const variant of variants) {
    try {
      const other = await lstat(join(directory, variant), { bigint: true });
      if (original.dev === other.dev && original.ino === other.ino) {
        return "Cannot verify exact Markdown target spelling without a directory listing";
      }
    } catch (error) {
      if (error.code !== "ENOENT") throw error;
    }
  }
  return null;
}

/** analyze only outgoing links from selected documents. direct targets supply headings, never further links. */
export async function captureLinkContext({ documents, declared, identities, canonicalRoots, readSnapshot, parseBody }) {
  const links = new Map();
  const parentTargets = new Map();
  for (const document of declared.values()) {
    if (document.kind !== "skill" && !documents.has(document.path)) continue;
    const destinations = localLinks(document);
    if (document.kind === "skill") {
      const hyperlinks = destinations.filter((link) => !link.image);
      parentTargets.set(document.path, new Set(hyperlinks.map((link) => link.path)));
    }
    if (documents.has(document.path)) links.set(document.path, destinations);
  }

  const inventory = new Map();
  for (const doc of declared.values()) {
    if (doc.kind !== "reference") continue;
    const parentPath = join(doc.skillDir, "SKILL.md");
    inventory.set(doc.path, {
      path: doc.path, parentPath, flat: dirname(doc.path) === join(doc.skillDir, "references"),
      reachable: parentTargets.get(parentPath).has(doc.path),
    });
  }

  const targets = new Map();
  const directoryNames = new Map();
  async function captureTarget(skillDir, path, actual) {
    if (!actual) return { error: "Markdown target does not exist" };
    let snapshot;
    try {
      // realpath can resolve the wrong spelling on case-insensitive filesystems.
      let directory = skillDir;
      for (const component of relative(skillDir, path).split(sep)) {
        const error = await spellingError(directory, component, directoryNames);
        if (error) return { error };
        directory = join(directory, component);
      }
      const captured = declared.get(path) ?? declared.get(identities.get(actual)) ?? documents.get(path);
      if (captured) return { raw: captured.raw, bytes: captured.bytes, anchors: headingAnchors(captured.tokens) };
      if (!(await stat(actual)).isFile()) return { error: "Markdown target is not a file" };
      snapshot = await readSnapshot(actual);
    } catch (error) {
      if (!error.code) throw error;
      return { error: `Markdown target unavailable (${error.code})` };
    }
    return { ...snapshot, anchors: headingAnchors(parseBody(snapshot.raw)) };
  }

  for (const [path, destinations] of links) {
    const doc = documents.get(path);
    const root = canonicalRoots.get(doc.skillDir);
    const boundaries = new Map();
    for (const link of destinations) {
      if (link.boundaryError) continue;
      if (!contains(doc.skillDir, link.path)) {
        link.boundaryError = "Lexical destination escapes skill root";
        continue;
      }
      if (!link.sameDocument && !boundaries.has(link.path)) {
        boundaries.set(link.path, await canonicalBoundary(root, link.path));
      }
      const boundary = link.sameDocument ? { actual: doc.path } : boundaries.get(link.path);
      if (boundary.error) {
        link.boundaryError = boundary.error;
        continue;
      }
      if (link.requiresDirectory || !link.path.endsWith(".md")) continue;
      if (!targets.has(link.path)) targets.set(link.path, await captureTarget(doc.skillDir, link.path, boundary.actual));
    }
  }

  return { links, inventory, targets };
}
