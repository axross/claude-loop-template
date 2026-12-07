import { readFrontmatter } from "./frontmatter.mjs";

/** retain lexical parent names even when collections share a physical directory. */
export function measureCorpus(context) {
  const collections = [];
  const findings = [];
  const failures = [];
  if (!context?.collectionMembers?.length || context.individualRoots?.length !== 0 || context.partial) {
    failures.push("Corpus measurement requires explicit collection roots, without individual skills or focused files.");
    return { collections, findings, failures };
  }

  for (const { root, parents } of context.collectionMembers) {
    let totalDescriptionBytes = 0;
    let measured = 0;
    for (const path of parents) {
      const document = context.documents.get(path);
      if (document?.kind !== "skill" || context.declared.get(path) !== document) {
        failures.push(`Corpus membership incomplete for ${root}: missing captured parent ${path}`);
        continue;
      }
      const { description } = readFrontmatter(document);
      if (!description?.valid) {
        failures.push(`Corpus description unavailable for ${path} in ${root}: missing or invalid description`);
        continue;
      }
      totalDescriptionBytes += Buffer.byteLength(description.value, "utf8");
      measured++;
    }
    if (!parents.length) failures.push(`Empty skill collection: ${root}`);
    if (!measured || measured !== parents.length) continue;
    const meanDescriptionBytes = totalDescriptionBytes / measured;
    collections.push({ root, parents: [...parents], parentCount: measured, totalDescriptionBytes, meanDescriptionBytes });
    if (meanDescriptionBytes > 640) {
      findings.push({
        path: root, ruleNames: ["AS102"], ruleDescription: "Skill size budget", severity: "warning",
        errorDetail: `Mean description size ${meanDescriptionBytes} decoded UTF-8 bytes exceeds the 640-byte target (${totalDescriptionBytes} bytes across ${measured} parents).`,
      });
    }
  }
  return { collections, findings, failures };
}
