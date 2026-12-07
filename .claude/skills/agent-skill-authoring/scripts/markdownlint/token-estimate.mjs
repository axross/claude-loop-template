export const BYTES_PER_TOKEN = 4.76;
export const SKILL_TOKEN_MAX = 5000;
export const SKILL_BYTES_MAX = Math.round(SKILL_TOKEN_MAX * BYTES_PER_TOKEN);
export const PROXY_UNCERTAINTY =
  "29 source SKILL.md files at 7259ba3 vs o200k_base: signed error −15.71% to +10.30%, mean absolute error 4.54%";

export function estimateTokens(bytes) {
  return Math.round(bytes / BYTES_PER_TOKEN);
}
