import { basename } from "node:path";

import { parseFragment } from "parse5";

import { bodyChecks, firstParagraph, KEYWORD, keyword } from "./body.mjs";

const HEDGE = /^(generally|usually|typically|ideally|probably|possibly|perhaps|maybe|often|sometimes|normally)\b/i;
const OBJECTLESS = /^(handle|manage|support)(?:\s+(?:it|this|that|things|appropriately|properly|correctly|as needed))*\s*[.!?]?$/i;
const GESTURE = /(?<!ing\s)\bthe\s+(?:flags?|limits?|files?|rules?|options?|settings?|approaches|details?|caveats?|conditions?|requirements?|thresholds?|caps?)(?![\w-])/i;
const VERSION_PIN = /(?:^|[\s(])(@?[a-z0-9][a-z0-9.@/-]*[a-z0-9]\s+\d+\.\d+\.\d+)\b|\b(SDK\s+\d+|version\s+\d+)\b|(?:^|[\s(])(v\d+(?:\.\d+)*)\b/i;
const WEB_URL = /https?:\/\/[^\s)>\]"']+/gi;

function inline(node) {
  return node?.children.find(child => child.token.type === "inline")?.token.children ?? [];
}

// keep literals opaque: punctuation on either side must not form a new phrase.
// each record retains the physical source line, including after multiline markup.
function proseLines(tokens, captureCitations = false) {
  const lines = new Map();
  let literal = 0;
  let linkLabel = false;
  for (const token of tokens) {
    const at = token.map?.[0] ?? 0;
    if (!lines.has(at)) lines.set(at, { text: "", urls: [] });
    const line = lines.get(at);
    if (token.type === "html_inline") {
      if (/^<(?:code|kbd|samp|pre)(?=[\s>])/i.test(token.content)) { literal++; line.text += "…"; }
      if (/^<\/(?:code|kbd|samp|pre)\s*>/i.test(token.content) && literal) literal--;
    }
    if (literal) continue;
    if (captureCitations && token.type === "link_open") {
      line.urls.push({ index: line.text.length, href: token.attrGet("href") });
      // mark the opening bracket even for an empty label.
      line.text += "\uFFFC";
      linkLabel = true;
    }
    if (token.type === "link_close") linkLabel = false;
    if (token.type === "text") {
      // quotes in the link label do not quote the surrounding prose or its destination.
      line.text += linkLabel ? token.content.replace(/["'“”‘’]/g, "′") : token.content;
    }
    if (token.type === "code_inline" || token.type === "image") line.text += "…";
  }
  return lines;
}

function paragraphText(node) {
  return [...proseLines(inline(node)).values()].map(line => line.text).join(" ").trim();
}

/** visit authored containers; content inside a quote or a marked example is illustrative. */
function* authored(nodes, excluded = new Set(), inheritedLine = 0) {
  for (const node of nodes) {
    if (node.token.type === "blockquote_open" || excluded.has(node)) continue;
    const start = node.token.map?.[0] ?? inheritedLine;
    yield { node, start };
    yield* authored(node.children, excluded, start);
  }
}

function shortProse(fence) {
  if (!/^text(?:\s|$)/i.test(fence.info.trim())) return false;
  const lines = fence.content.trimEnd().split("\n");
  // exclude common shell snippets even when they contain ordinary words.
  if (lines.some(line => /^(?:npm|npx|pnpm|yarn|git|node|python3?|curl|cd|ls|mkdir)\s/.test(line))) return false;
  return lines.length <= 3 && lines.every(line =>
    /^\p{L}/u.test(line) && /\p{L}\s+\p{L}/u.test(line) && !/[{}=|]|(?:^|\s)--\w|[\\/]/.test(line)
  );
}

function placement(body, options, report) {
  if (!(options.auditMissingGuidelines && options.rules.has("AS006"))) {
    for (const list of body.ruleLists) report(list, "RFC-keyword list outside a Guidelines block; check its placement");
  }
  for (const { node } of authored(body.root)) {
    if (node.token.type === "fence" && shortProse(node.token)) {
      report(node, "Short prose candidate in a text fence; consider a blockquote if this is a prose example");
    }
  }
  for (const group of body.guidelines) {
    if (group.attached) continue;
    for (const list of group.lists) for (const item of list.children) {
      let lines = 0;
      for (const paragraph of item.children.filter(node => node.token.type === "paragraph_open")) {
        lines += [...proseLines(inline(paragraph)).values()].filter(line => line.text.trim()).length;
      }
      if (lines > 3) report(item, `Guideline bullet spans ${lines} source prose lines; review the one-to-three-line target`);
    }
  }
}

function wording(body, report) {
  for (const group of body.guidelines) {
    if (group.attached) continue;
    for (const list of group.lists) for (const item of list.children) {
      const paragraph = firstParagraph(item);
      if (keyword(paragraph, { excludeMentions: true, includeHeadings: true })) {
        const match = paragraphText(paragraph).match(KEYWORD);
        const action = match?.[2] ?? "";
        const hedge = action.match(HEDGE);
        if (hedge) report(paragraph, `Keyword-adjacent hedge: "${match[1]} ${hedge[0]}"`);
        if (OBJECTLESS.test(action)) report(paragraph, `Vague action without a concrete object: "${action}"`);
      }
      for (const { node } of authored(item.children)) {
        if (node.token.type !== "list_item_open") continue;
        const nested = firstParagraph(node);
        if (keyword(nested, { requireBody: true, excludeMentions: true, includeHeadings: true })) {
          report(nested, `Nested normative item may hide a separate rule: "${paragraphText(nested).slice(0, 72)}"`);
        }
      }
    }
  }
}

function namesSomething(text, tokens) {
  if (tokens.some(token => token.type === "code_inline" || token.type === "link_open")) return true;
  return text.split(/\s+/).some((word, index) =>
    /[a-z]\w*[A-Z]|^[A-Z]{2,}/.test(word) || index > 0 && /^[A-Z][a-z]/.test(word)
  );
}

function bareSeeAlso(tokens, text) {
  if (!/^See also\b/i.test(text) || !tokens.some(token => token.type === "link_open")) return false;
  // a title like "Guide for authors" names the destination; its "for" is no routing condition.
  let inLink = false;
  const outside = tokens.filter(token => {
    if (token.type === "link_open") inLink = true;
    if (token.type === "link_close") inLink = false;
    return !inLink;
  });
  const condition = [...proseLines(outside).values()].map(line => line.text).join(" ");
  return !/\b(?:if|when|for|whenever|before|after|unless)\s+\S/i.test(condition);
}

function routing(document, body, context, options, report) {
  if (document.kind === "reference") {
    const { flat, reachable } = context.inventory.get(document.path);
    const name = basename(document.path);
    if (flat && reachable && !/^[a-z0-9]+(?:-[a-z0-9]+)*\.md$/.test(name)) {
      report(null, `Reference basename "${name}" is outside the ASCII kebab-case convention`);
    }
  }
  const owned = new Set();
  if (document.kind === "skill" && options.rules.has("AS007")) bodyChecks.AS007(body, node => owned.add(node));
  if (document.kind === "skill" && options.rules.has("AS008")) for (const node of body.attached) owned.add(node);
  for (const route of body.routes) {
    if (owned.has(route.node)) continue;
    for (const list of route.lists) for (const item of list.children) {
      const paragraph = firstParagraph(item);
      if (!paragraph || owned.has(paragraph)) continue;
      const text = paragraphText(paragraph);
      const gesture = text.match(GESTURE);
      if (gesture && !/\bby name\b/i.test(text) && !namesSomething(text, inline(paragraph))) {
        report(paragraph, `Routing item gestures at "${gesture[0]}" without naming its subject`);
      }
    }
  }
  const excluded = new Set([...owned, ...body.groups.flatMap(group => [group.node, ...group.blocks])]);
  for (const { node } of authored(body.root, excluded)) {
    if (node.token.type !== "paragraph_open") continue;
    const tokens = inline(node);
    const text = paragraphText(node);
    if (bareSeeAlso(tokens, text)) {
      report(node, `Bare "See also" reference without a routing condition: "${text.slice(0, 72)}"`);
    }
  }
}

function webHostname(value) {
  if (!/^https?:\/\//i.test(value)) return null;
  try {
    return new URL(value).hostname;
  } catch {
    return null;
  }
}

function escapeHtml(text) {
  return text.replaceAll("&", "&amp;").replaceAll("\n", "&#10;").replaceAll("<", "&lt;").replaceAll(">", "&gt;").replaceAll('"', "&quot;");
}

/** retain original line boundaries when projecting captured Markdown prose and raw HTML into one fragment. */
function citationMarkup(token) {
  if (token.type === "html_block") return token.content.trimEnd().split("\n");
  const lines = [];
  for (const child of token.children) {
    let html;
    switch (child.type) {
      case "html_inline": html = child.content; break;
      case "link_open": html = `<a href="${escapeHtml(child.attrGet("href"))}">`; break;
      case "link_close": html = "</a>"; break;
      case "text": html = escapeHtml(child.content); break;
      case "code_inline":
      case "image": html = "…"; break;
      default: continue;
    }
    const at = child.map?.[0] ?? 0;
    for (const [i, part] of html.split("\n").entries()) lines[at + i] = (lines[at + i] ?? "") + part;
  }
  return lines;
}

const OMIT_HTML = new Set(["blockquote", "q", "code", "kbd", "pre", "samp", "script", "style", "template", "noscript", "textarea", "iframe", "title"]);

/** exclude markup that is illustrative, inert, or explicitly hidden in the captured fragment. */
function excludedElement(node) {
  return OMIT_HTML.has(node.tagName) || node.attrs?.some(({ name, value }) =>
    name === "hidden" || name === "inert" || name === "aria-hidden" && value.trim().toLowerCase() === "true" ||
    name === "style" && /(?:^|;)\s*(?:display\s*:\s*none|visibility\s*:\s*(?:hidden|collapse))\s*(?:!important\s*)?(?:;|$)/i.test(value)
  );
}

function citationGroups(body, examples) {
  const blocks = [...authored(body.root, examples)].filter(({ node }) => ["inline", "html_block"].includes(node.token.type));
  const hasHtml = blocks.some(({ node: { token } }) =>
    token.type === "html_block" || token.children.some(child => child.type === "html_inline")
  );
  if (!hasHtml) {
    return blocks.map(({ node, start }) => new Map(
      [...proseLines(node.token.children, true)].map(([offset, line]) => [start + offset, line])
    ));
  }
  const html = [];
  const origins = [];
  const groups = [];
  for (const { node, start } of blocks) {
    const group = new Map();
    groups.push(group);
    for (const [offset, part] of citationMarkup(node.token).entries()) {
      html.push(part ?? "");
      origins.push({ group, at: start + offset });
    }
  }

  // the DOM determines visibility across block boundaries; each generated line maps to one authored prose group.
  function source(line) {
    const origin = origins[line - 1];
    if (!origin) return null;
    const { group, at } = origin;
    if (!group.has(at)) group.set(at, { text: "", urls: [] });
    return group.get(at);
  }

  const markup = html.join("\n");
  const pending = [{ node: parseFragment(markup, { sourceCodeLocationInfo: true }), label: false }];
  while (pending.length) {
    const { node, label } = pending.pop();
    if (excludedElement(node)) continue;
    const location = node.sourceCodeLocation;
    const start = location?.startLine;
    if (node.nodeName === "#text" && location) {
      let parts = node.value.split("\n");
      if (parts.length !== location.endLine - start + 1) {
        // a decoded character reference such as &#10; is still on its original physical line.
        parts = markup.slice(location.startOffset, location.endOffset).split("\n").map(raw =>
          parseFragment(raw.replaceAll("<", "&lt;")).childNodes[0]?.value ?? ""
        );
      }
      for (const [i, part] of parts.entries()) {
        const line = source(start + i);
        if (line) line.text += label ? part.replace(/["'“”‘’]/g, "′") : part;
      }
    }
    if (node.tagName === "a" && start) {
      const href = node.attrs.find(attr => attr.name === "href");
      if (href) {
        const line = source(start);
        line.urls.push({ index: line.text.length, href: href.value.trim() });
        line.text += "\uFFFC";
      }
    }
    for (let i = (node.childNodes?.length ?? 0) - 1; i >= 0; i--) {
      pending.push({ node: node.childNodes[i], label: label || node.tagName === "a" });
    }
  }
  return groups;
}

function* citationLines(group) {
  const lines = [...group].sort(([left], [right]) => left - right);
  // mask paired quotations across physical lines, preserving the indices of link openers.
  const text = lines.map(([, line]) => line.text.replace(/[\r\n]/g, " ")).join("\n");
  const unquoted = text.replace(/(?<=[\p{L}\p{N}])['’](?=[\p{L}\p{N}])/gu, "′").replace(/"[^"]*"|“[^“”]*”|(?<![\p{L}\p{N}_])'[^']*'|‘[^‘’]*’/gu,
    quote => quote.replace(/[^\n]/g, " ")).split("\n");
  for (const [i, [at, line]] of lines.entries()) {
    const prose = unquoted[i];
    const urls = line.urls.filter(link => prose[link.index] === "\uFFFC").map(link => link.href);
    const visible = prose.replaceAll("\uFFFC", "").trim();
    const hosts = [...urls, ...(visible.match(WEB_URL) ?? [])].map(webHostname).filter(Boolean);
    yield { at, text: visible, hosts };
  }
}

function citations(body, report) {
  const examples = new Set(body.groups.flatMap(group => [group.node, ...group.blocks]));
  const verified = new Map();
  const citedLines = new Set();
  let vendorCited = false;
  let pin;
  for (const group of citationGroups(body, examples)) {
    for (const { at, text, hosts } of citationLines(group)) {
      if (hosts.length) citedLines.add(at);
      vendorCited ||= hosts.some(host => !/^(?:www\.)?(?:rfc-editor\.org|datatracker\.ietf\.org)$/i.test(host));
      if (/^Verified against\b/i.test(text)) {
        if (!verified.has(at)) verified.set(at, text);
      } else if (!pin) {
        const match = text.match(VERSION_PIN);
        if (match) pin = { at, text: match[0].trim() };
      }
    }
  }
  // table cells are separate inline nodes on one physical source line.
  const missing = [...verified].filter(([at]) => !citedLines.has(at));
  for (const [at, text] of missing) {
    report(null, `Verification states "${text.slice(0, 72)}" without an upstream URL on its line`, at);
  }
  if (pin && !vendorCited && !missing.length) report(null, `Version pin "${pin.text}" with no upstream documentation URL in the document`, pin.at);
}

/** advisory matches remain candidates for author judgment, tied to original source coordinates. */
export function proseFindings(id, document, body, context, options) {
  const findings = [];
  function report(node, detail, start = node?.token.map?.[0] ?? 0) {
    findings.push({ lineNumber: document.bodyOffset + start + 1, detail });
  }
  switch (id) {
    case "AS103": placement(body, options, report); break;
    case "AS104": wording(body, report); break;
    case "AS105": routing(document, body, context, options, report); break;
    case "AS106": citations(body, report); break;
    default: throw new Error(`Unknown prose advisory: ${id}`);
  }
  return findings;
}
