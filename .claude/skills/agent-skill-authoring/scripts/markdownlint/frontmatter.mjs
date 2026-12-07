import { basename } from "node:path";

import { isAlias, isMap, isScalar, LineCounter, parseDocument } from "yaml";

const DESCRIPTION_MAX_BYTES = 1024;

/** validate actual YAML and required discovery scalars without expanding alias graphs. */
export function readFrontmatter(document, onError = () => {}) {
  const fields = {};
  const block = document.frontmatter;
  if (!block) {
    onError({ lineNumber: 1, detail: "Missing or unclosed leading YAML frontmatter block" });
    return fields;
  }
  const lineCounter = new LineCounter();
  const yaml = parseDocument(block.source, {
    version: "1.2", schema: "core", strict: true, uniqueKeys: true, keepSourceTokens: true, lineCounter,
  });
  let errorCount = 0;
  const report = (detail, offset = 0) => {
    errorCount++;
    onError({ lineNumber: lineCounter.linePos(offset).line + 1, detail });
  };
  if (yaml.errors.length) {
    for (const error of yaml.errors) report(`Invalid YAML (${error.code}): ${error.message.split("\n")[0]}`, error.pos[0]);
    return fields;
  }
  if (!isMap(yaml.contents)) {
    report("Frontmatter must be a mapping");
    return fields;
  }
  for (const key of ["name", "description"]) {
    const errorsBefore = errorCount;
    const pair = yaml.contents.items.find((pair) => isScalar(pair.key) && pair.key.value === key);
    if (!pair) { report(`Missing required ${key}`); continue; }
    const value = pair.value;
    const offset = value?.range?.[0] ?? pair.key.range[0];
    if (isAlias(value) || value?.anchor || value?.tag) {
      report(`${key}: aliases, anchors and explicit tags are not supported`, offset);
      continue;
    }
    if (!isScalar(value) || typeof value.value !== "string") {
      report(`${key}: must be a nonempty string, not null, numeric, mapping or sequence`, offset);
      continue;
    }
    if (value.type === "BLOCK_LITERAL" || value.type === "BLOCK_FOLDED" || /[\r\n]/.test(value.srcToken?.source ?? "")) {
      report(`${key}: block and multiline scalars are not supported`, offset);
      continue;
    }
    if (value.type === "PLAIN" && value.srcToken.end?.find(token => token.type !== "space")?.type === "comment") {
      report(`${key}: inline comment truncates a plain scalar; quote the value`, offset);
      continue;
    }
    if (!value.value.trim()) { report(`${key}: must be a nonempty string`, offset); continue; }
    if (key === "name") {
      if (!/^[a-z0-9]+(-[a-z0-9]+)*$/.test(value.value)) report("name: must be kebab-case", offset);
      if (value.value.length > 64) report("name: exceeds 64 characters", offset);
      if (value.value !== basename(document.skillDir)) report(`name: does not match directory ${basename(document.skillDir)}`, offset);
    } else if (Buffer.byteLength(value.value, "utf8") > DESCRIPTION_MAX_BYTES) {
      report(`description: exceeds ${DESCRIPTION_MAX_BYTES.toLocaleString("en-US")} decoded UTF-8 bytes`, offset);
    }
    fields[key] = { value: value.value, lineNumber: lineCounter.linePos(offset).line + 1, valid: errorCount === errorsBefore };
  }
  return fields;
}
