import fs from "node:fs";
import { basename, posix, sep } from "node:path";

import { main } from "markdownlint-cli2";
import { lint } from "markdownlint-cli2/markdownlint/promise";

import { measureCorpus } from "./corpus.mjs";
import { createConfiguration } from "./rules.mjs";

/** hide automatic configuration discovery; explicit snapshots never fall back to disk content. */
function protectedFilesystem() {
  return {
    ...fs,
    promises: {
      ...fs.promises,
      async access(path, ...args) {
        if (/^\.markdownlint(?:-cli2)?\.(?:jsonc?|ya?ml|[cm]js)$/.test(basename(path))) {
          throw Object.assign(new Error("Configuration discovery disabled"), { code: "ENOENT" });
        }
        return fs.promises.access(path, ...args);
      },
    },
  };
}

/**
 * execute standard and protected custom checks against one explicit snapshot set.
 * exits: 0 including advisories, 1 for violations, 2 for infrastructure/coverage failure.
 * additional custom rules and ruleConfig extend execution; bundled mandatory rules stay enabled at error severity.
 * @returns {Promise<{code:number, scope:string, roots:string[], documents:string[], rules:string[], findings:object[], collections:object[], failures:string[], auditMissingGuidelines:boolean}>}
 */
export async function runValidation(context, input = {}) {
  const findings = [];
  let collections = [];
  const failures = [];
  let documents = [];
  let ruleIds = [];
  let ruleConfig;
  let partial = Boolean(context?.partial);
  try {
    if (input === null) throw new Error("Validation options must not be null");
    let standardConfig, additionalRules, selectedRules;
    ({ standardConfig = { default: true }, additionalRules = [], ruleConfig = {}, rules: selectedRules } = input);
    partial ||= selectedRules !== undefined;
    if (selectedRules !== undefined && (!Array.isArray(selectedRules) || !selectedRules.length)) {
      throw new Error("Custom rule selection must be a nonempty array");
    }
    if (!standardConfig || typeof standardConfig !== "object" || Array.isArray(standardConfig)) {
      throw new Error("Standard configuration must be a JSON rule object");
    }
    if (Object.hasOwn(standardConfig, "extends")) {
      throw new Error("Standard configuration contains extends. Put the inherited rule settings directly in the JSON rule object.");
    }
    if (!(context?.documents instanceof Map)) throw new Error("Missing or invalid source context");
    if (input.corpus === true && selectedRules !== undefined) throw new Error("Corpus measurement requires a full collection run without focused rule selection");
    documents = [...context.documents.keys()];
    for (const [path, document] of context.documents) {
      if (document.path !== path || typeof document.raw !== "string" || !["skill", "reference", "markdown"].includes(document.kind)) {
        throw new Error(`Invalid source context: ${path}`);
      }
    }
    if (input.corpus === true) {
      const report = measureCorpus(context);
      collections = report.collections;
      findings.push(...report.findings);
      failures.push(...report.failures);
    }
    if (!documents.length) throw new Error("Missing or empty source context");
    const strings = Object.fromEntries(documents.map((path) => [path, context.documents.get(path).raw]));
    for (const authored of [true, false]) {
      const paths = documents.filter((path) => (context.documents.get(path).kind !== "markdown") === authored);
      if (!paths.length) continue;
      // put MD051 last even if the caller used its ID first and a tag or alias later.
      const config = authored ? Object.fromEntries([...Object.entries(standardConfig).filter(([key]) => key !== "MD051"), ["MD051", false]]) : standardConfig;
      const inputs = Object.fromEntries(paths.map((path) => [path, strings[path]]));
      const standard = await lint({ strings: inputs, config, handleRuleFailures: false });
      if (Object.keys(standard).length !== paths.length || paths.some((path) => !Object.hasOwn(standard, path))) {
        throw new Error("Standard-rule document coverage gap");
      }
      for (const [path, errors] of Object.entries(standard)) {
        for (const error of errors) {
          // inline standard-rule directives can re-enable MD051; AS012 owns its diagnostics here.
          if (!authored || error.ruleNames[0] !== "MD051") findings.push({ path, ...error });
        }
      }
    }
    const directory = process.cwd();
    const identities = new Map(documents.map((path) => [path.split(sep).join("/"), path]));
    const formatterIdentities = new Map([...identities].map(([name, path]) => [posix.relative(directory.split(sep).join("/"), name), path]));
    const options = createConfiguration(context, {
      rules: selectedRules, auditMissingGuidelines: ruleConfig.AS006?.auditMissingGuidelines === true,
    });
    const bundledConfig = options.config;
    const available = [...options.customRules, ...additionalRules];
    ruleIds = available.map((rule) => rule.names[0]);
    if (new Set(ruleIds).size !== ruleIds.length) throw new Error("Duplicate custom rule identity");
    if (selectedRules !== undefined) {
      if (selectedRules.some((id) => !ruleIds.includes(id))) throw new Error("Empty or unavailable custom rule selection");
      ruleIds = [...new Set(selectedRules)];
    }
    const completed = new Set();
    options.customRules = available.filter((rule) => ruleIds.includes(rule.names[0])).map((rule) => ({
      ...rule,
      asynchronous: true,
      async function(params, onError) {
        const name = identities.get(params.name);
        try {
          await rule.function({ ...params, name }, onError);
          completed.add(`${name}\0${rule.names[0]}`);
        } catch (error) {
          failures.push(`${rule.names[0]} runtime failure in ${name ?? params.name}: ${error?.message ?? error}`);
        }
      },
    }));
    options.config = {
      default: false,
      ...Object.fromEntries(ruleIds.map((id) => {
        if (id === "AS006") return [id, { auditMissingGuidelines: ruleConfig.AS006?.auditMissingGuidelines === true }];
        return [id, Object.hasOwn(bundledConfig, id) ? bundledConfig[id] : ruleConfig[id] ?? true];
      })),
    };
    const diagnostics = [];
    const code = await main({
      directory, argv: [], noGlobs: true, noImport: true,
      fs: protectedFilesystem(), nonFileContents: Object.fromEntries([...identities].map(([name, path]) => [name, strings[path]])), optionsOverride: {
        ...options,
        outputFormatters: [[({ results }) => {
          for (const error of results) {
            const path = formatterIdentities.get(error.fileName);
            if (!path) throw new Error(`Custom-rule diagnostic identity gap: ${error.fileName}`);
            findings.push({ ...error, path });
          }
        }]],
      },
      logMessage() {}, logError(message) { diagnostics.push(message); },
    });
    if (code > 1) failures.push(`CLI2 execution failed: ${diagnostics.join("; ")}`);
    for (const path of documents) {
      for (const id of ruleIds) {
        if (!completed.has(`${path}\0${id}`)) failures.push(`Custom-rule coverage gap: ${path} ${id}`);
      }
    }
  } catch (error) {
    failures.push(`Validation infrastructure failure: ${error?.message ?? error}`);
  }
  return {
    code: failures.length ? 2 : findings.some((finding) => finding.severity !== "warning") ? 1 : 0,
    scope: partial ? "partial" : "W1-full", roots: context?.roots ?? [], documents, rules: ruleIds, findings, collections, failures,
    auditMissingGuidelines: ruleIds.includes("AS006") && ruleConfig?.AS006?.auditMissingGuidelines === true,
  };
}
