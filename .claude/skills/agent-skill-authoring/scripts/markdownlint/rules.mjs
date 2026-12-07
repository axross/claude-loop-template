import { lint } from "markdownlint-cli2/markdownlint/promise";

import { budgetFindings } from "./advisory-budget.mjs";
import { proseFindings } from "./advisory-prose.mjs";
import { analyzeBody, bodyChecks } from "./body.mjs";
import { readFrontmatter } from "./frontmatter.mjs";

const advisories = {
  AS101: "Skill framing",
  AS102: "Skill size budget",
  AS103: "Guideline placement and prose style",
  AS104: "Normative wording",
  AS105: "Routing concreteness and reference naming",
  AS106: "Upstream citation",
};

/** use untouched markdown-it maps under the context's terminal-newline invariant. */
function fences(document, onError) {
  for (const token of document.tokens) {
    if (token.type !== "fence") continue;
    const contentLines = token.content === "" ? 0 : token.content.split("\n").length - 1;
    if (token.map[1] - token.map[0] !== contentLines + 2) {
      onError({ lineNumber: token.map[0] + document.bodyOffset + 1, detail: "Unclosed fenced code block; explicit closing marker required" });
    }
  }
}

/**
 * bind public custom rules to the captured source context, not normalized params.lines.
 * @throws during execution when a document has no explicit context
 */
export function createRules(context, { rules, auditMissingGuidelines = false } = {}) {
  const bodies = new WeakMap();
  function body(document) {
    if (!bodies.has(document)) bodies.set(document, analyzeBody(document));
    return bodies.get(document);
  }
  const rule = (id, description, check, applicable) => ({
    names: [id], tags: ["agent-skills"], description, parser: "none",
    function(params, onError) {
      const document = context?.documents?.get(params.name);
      if (!document) throw new Error(`Missing source context: ${params.name}`);
      if (applicable(document)) return check(document, onError, params.config);
    },
  });
  const authored = (doc) => doc.kind !== "markdown";
  const bundled = [
    rule("AS001", "Agent skill frontmatter", readFrontmatter, (doc) => doc.kind === "skill"),
    ...Object.entries(bodyChecks).map(([id, check]) => rule(id, {
      AS002: "Skill title", AS003: "RFC interpretation declaration", AS004: "Skill labels",
      AS005: "Guidelines keyword", AS006: "Rule section anatomy", AS007: "Reference route shape",
      AS008: "Reference route content", AS009: "Good/Bad example group",
    }[id], (document, onError, options) => {
      const report = (node, detail) => onError({ lineNumber: (node?.token.map?.[0] ?? 0) + document.bodyOffset + 1, detail });
      const name = id === "AS002" ? readFrontmatter(document).name : undefined;
      check(body(document), report, options, name?.valid ? name.value : undefined);
    }, (doc) => ["AS002", "AS003", "AS007", "AS008"].includes(id) ? doc.kind === "skill" : doc.kind !== "markdown")),
    rule("AS010", "Explicit fence closure", fences, authored),
    rule("AS011", "Skill-local file destination", (doc, onError) => {
      for (const link of context.links.get(doc.path)) {
        if (link.boundaryError) onError({ lineNumber: link.lineNumber, detail: `${link.boundaryError}: ${link.href}` });
      }
    }, authored),
    {
      ...rule("AS012", "Readable Markdown target and fragment", async (doc, onError) => {
        for (const link of context.links.get(doc.path)) {
          if (link.boundaryError || !link.path.endsWith(".md")) continue;
          if (link.requiresDirectory) {
            onError({ lineNumber: link.lineNumber, detail: `Directory spelling cannot identify a Markdown file: ${link.href}` });
            continue;
          }
          const target = context.targets.get(link.path);
          let detail = target.error;
          if (!detail && link.fragment) {
            try {
              if (!target.anchors.has(decodeURIComponent(link.fragment))) detail = "Markdown heading fragment does not exist";
            } catch (error) {
              if (!(error instanceof URIError)) throw error;
              detail = "Invalid UTF-8 in Markdown fragment";
            }
          }
          if (detail) onError({ lineNumber: link.lineNumber, detail: `${detail}: ${link.href}` });
        }
        const native = await lint({
          strings: { [doc.path]: doc.raw }, config: { default: false, MD051: true },
          noInlineConfig: true, handleRuleFailures: false,
        });
        for (const error of native[doc.path]) {
          onError({ lineNumber: error.lineNumber, detail: error.errorDetail ?? error.ruleDescription, context: error.errorContext });
        }
      }, authored),
      asynchronous: true,
    },
    rule("AS013", "Flat reference linked by its parent", (doc, onError) => {
      const entry = context.inventory.get(doc.path);
      if (!entry.flat) onError({ lineNumber: 1, detail: "Nested Markdown reference must be directly under references/" });
      if (!entry.reachable) onError({ lineNumber: 1, detail: "Reference has no parsed link from its parent SKILL.md" });
    }, (doc) => doc.kind === "reference"),
    ...Object.entries(advisories).map(([id, description]) => rule(id, description, (document, onError) => {
      const findings = id === "AS101" || id === "AS102"
        ? budgetFindings(id, document, body(document))
        : proseFindings(id, document, body(document), context, advisoryOptions);
      for (const finding of findings) onError(finding);
    }, id === "AS101" ? (doc) => doc.kind === "skill" : authored)),
  ];
  const advisoryOptions = { rules: new Set(rules ?? bundled.map(rule => rule.names[0])), auditMissingGuidelines };
  return bundled;
}

/** create the protected CLI2 options; these are not a guarantee without runner preflight and coverage. */
export function createConfiguration(context, selection) {
  const customRules = createRules(context, selection);
  return {
    config: { default: false, ...Object.fromEntries(customRules.map(({ names: [id] }) => [id, Object.hasOwn(advisories, id) ? { severity: "warning" } : true])) },
    customRules, frontMatter: "(?!)", noInlineConfig: true,
    fix: false, globs: [], ignores: [], gitignore: false, overrides: [], markdownItPlugins: [],
  };
}
