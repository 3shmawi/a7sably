/**
 * Extract JSON object from LLM response (strip markdown code fences if present).
 */

export function parseJsonFromResponse(raw: string): unknown {
  let s = raw.trim();

  // Remove optional markdown code block
  const jsonBlockMatch = /^```(?:json)?\s*([\s\S]*?)```\s*$/m.exec(s);
  if (jsonBlockMatch) {
    s = jsonBlockMatch[1].trim();
  }

  return JSON.parse(s) as unknown;
}
