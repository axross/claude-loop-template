import { readFrontmatter } from "./frontmatter.mjs";
import { BYTES_PER_TOKEN, estimateTokens, PROXY_UNCERTAINTY, SKILL_BYTES_MAX, SKILL_TOKEN_MAX } from "./token-estimate.mjs";

const documentSuffix = /-(?:guidelines|best-practices|principles|conventions|rules|requirements)$/;
const weakOpener = /^(?:This skill|This document|These guidelines|A collection of|Guidelines for|Rules for|Instructions for|Information about|The ability to)\b/i;

function framing(document) {
  if (document.kind !== "skill") return [];
  const { name, description } = readFrontmatter(document);
  const suffix = name?.value.match(documentSuffix)?.[0];
  const opener = description?.value.match(weakOpener)?.[0];
  const findings = [];
  if (suffix) findings.push({ lineNumber: name.lineNumber, detail: `Document-style name suffix "${suffix}"; consider naming the activity` });
  if (opener) findings.push({ lineNumber: description.lineNumber, detail: `Description opens with "${opener}"; consider leading with the trigger and capability` });
  return findings;
}

/** count each line terminator once and include a final unterminated line. */
function logicalLines(raw) {
  const breaks = raw.match(/\r\n|[\r\n]/g)?.length ?? 0;
  return raw.length && !/[\r\n]$/.test(raw) ? breaks + 1 : breaks;
}

export function budgetFindings(id, document, analysis) {
  if (document.kind === "markdown") return [];
  if (id === "AS101") return framing(document);
  const findings = [];
  const lines = logicalLines(document.raw);
  if (lines > 500 || (document.kind === "reference" && lines < 30)) {
    const advice = lines > 500 ? "above the 500-line target" : "below the 30-line reference target";
    findings.push({ lineNumber: 1, detail: `${lines} logical lines, ${advice}` });
  }
  if (document.kind === "skill") {
    const bytes = document.bytes.length;
    if (bytes > SKILL_BYTES_MAX) {
      findings.push({ lineNumber: 1, detail: `${bytes} UTF-8 bytes exceeds the ${SKILL_BYTES_MAX}-byte budget (~${SKILL_TOKEN_MAX} tokens); ~${estimateTokens(bytes)} estimated tokens at ${BYTES_PER_TOKEN} bytes/token (${PROXY_UNCERTAINTY})` });
    }
    const { description } = readFrontmatter(document);
    if (description) {
      const bytes = Buffer.byteLength(description.value, "utf8");
      if (bytes > 800) findings.push({ lineNumber: description.lineNumber, detail: `Description is ${bytes} decoded UTF-8 bytes, above the 800-byte individual target` });
    }
  }
  const sections = new Map();
  const labels = new Map(analysis.guidelines.map(entry => [entry.node, entry]));
  let section;
  for (const node of analysis.root) {
    if (node.token.type === "heading_open") section = node;
    const entry = labels.get(node);
    if (!entry || entry.attached) continue;
    section ??= node;
    const items = entry.lists.reduce((total, list) => total + list.children.length, 0);
    sections.set(section, (sections.get(section) ?? 0) + items);
  }
  for (const [heading, count] of sections) {
    if (count < 8) continue;
    const advice = count > 10 ? "exceeds ten; split the section or record the rationale" : "above the target of about seven";
    findings.push({ lineNumber: document.bodyOffset + heading.token.map[0] + 1, detail: `${count} top-level Guidelines items, ${advice}` });
  }
  return findings;
}
