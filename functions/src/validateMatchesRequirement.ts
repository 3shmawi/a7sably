/**
 * Semantic requirement matching: reject schemas that do not implement the user's requirement.
 * Only runs when the requirement strongly indicates a known pattern (e.g. three numbers + average + conditional).
 * To add another pattern: detect keywords in userRequirement, then check parsed fields/computed accordingly.
 */

function normalizeExpr(s: string): string {
  return s.replace(/\s+/g, "").toLowerCase();
}

/** Gate: requirement mentions average + three numbers + conditional + subtract 5 */
function isThreeNumberAverageConditionalPattern(requirement: string): boolean {
  const r = requirement.toLowerCase();
  const hasAverage = /\b(average|avg)\b/.test(r);
  const hasThreeNumbers = /\b(three|3)\s*numbers?\b/.test(r) || /three\s+numbers?/i.test(r);
  const hasConditional =
    /\b(if|when)\b/.test(r) ||
    /\b(bigger|greater)\s*than\b/.test(r) ||
    />\s*100/.test(r) ||
    /\btotal\b.*\b(>|bigger|greater)/.test(r);
  const hasSubtract5 =
    /\b(subtract|minus)\s*5\b/.test(r) || /-\s*5\b/.test(r) || /\bsubtract\s*5\b/.test(r);
  return !!(hasAverage && hasThreeNumbers && hasConditional && hasSubtract5);
}

/** Gate: requirement describes fare/passengers/collected/shortfall/discount (Arabic or English) */
function isFarePassengerShortfallPattern(requirement: string): boolean {
  const r = requirement.toLowerCase();
  const en =
    /\b(fare|passenger|collected|shortfall|discount|driver|expected\s*total|عجز|زيادة|مظبوط)\b/.test(r) ||
    /collected\s*amount|per\s*person|didn't\s*pay|optional\s*discount/i.test(r);
  const ar =
    /أجرة|ركاب|محصل|عجز|خصم|سائق|الإجمالي|المتوقع|مدفعش|زيادة|مظبوط/.test(r);
  return en || ar;
}

/** Heuristic: schema is "average of exactly 2 numbers" (one computed with /2 and one +) */
function isAverageOfTwoSchema(parsed: Record<string, unknown>): boolean {
  const fields = parsed.fields;
  const computed = parsed.computed;
  if (!Array.isArray(fields) || !Array.isArray(computed)) return false;
  const numberFields = fields.filter(
    (f: unknown) =>
      f !== null && typeof f === "object" && !Array.isArray(f) && (f as Record<string, unknown>).type === "number"
  );
  if (numberFields.length !== 2) return false;
  let hasAverageOfTwo = false;
  for (const c of computed) {
    if (c === null || typeof c !== "object" || Array.isArray(c)) continue;
    const expr = (c as Record<string, unknown>).expression;
    const norm = typeof expr === "string" ? normalizeExpr(expr) : "";
    if (norm.includes("/2") && countOccurrences(norm, "+") >= 1) {
      hasAverageOfTwo = true;
      break;
    }
  }
  return hasAverageOfTwo;
}

function countOccurrences(str: string, sub: string): number {
  let count = 0;
  let pos = 0;
  while ((pos = str.indexOf(sub, pos)) !== -1) {
    count++;
    pos += sub.length;
  }
  return count;
}

export function validateMatchesRequirement(
  parsed: unknown,
  userRequirement: string
): { valid: true } | { valid: false; message: string } {
  if (parsed === null || typeof parsed !== "object" || Array.isArray(parsed)) {
    return { valid: true }; // let strictish handle shape
  }

  const req = (userRequirement || "").trim();
  const root = parsed as Record<string, unknown>;

  // Block "average of 2 numbers" when user asked for fare/passenger/shortfall calculator
  if (isFarePassengerShortfallPattern(req) && isAverageOfTwoSchema(root)) {
    return {
      valid: false,
      message:
        "Requirement describes a fare/passenger/collected/shortfall calculator (أجرة، ركاب، محصل، عجز، خصم), but the output is a simple average-of-two-numbers calculator. You must output the requested calculator: fare per person, passenger count, collected amount, optional discount; computed expected total, difference, shortfall, people who didn't pay; resultMessages for shortfall/surplus/exact.",
    };
  }

  if (!isThreeNumberAverageConditionalPattern(req)) {
    return { valid: true };
  }

  const fields = root.fields;
  const computed = root.computed;

  if (!Array.isArray(fields)) {
    return { valid: false, message: "Schema must have fields array for this requirement." };
  }
  const numberFields = fields.filter(
    (f: unknown) =>
      f !== null && typeof f === "object" && !Array.isArray(f) && (f as Record<string, unknown>).type === "number"
  );
  if (numberFields.length !== 3) {
    return {
      valid: false,
      message: `Requirement expects exactly 3 number input fields; got ${numberFields.length}.`,
    };
  }

  if (!Array.isArray(computed) || computed.length === 0) {
    return {
      valid: false,
      message: "Must have at least one computed field (average and final result).",
    };
  }

  // Find average: expression contains "/3" and at least 2 "+"
  let avgId: string | null = null;
  for (const c of computed) {
    if (c === null || typeof c !== "object" || Array.isArray(c)) continue;
    const comp = c as Record<string, unknown>;
    const expr = typeof comp.expression === "string" ? comp.expression : "";
    const norm = normalizeExpr(expr);
    if (norm.includes("/3") && countOccurrences(norm, "+") >= 2) {
      avgId = typeof comp.id === "string" ? comp.id : null;
      break;
    }
  }
  if (avgId === null) {
    return {
      valid: false,
      message:
        "Must have a computed average (expression like (x+y+z)/3).",
    };
  }

  // Final conditional: ternary with avg > 100, (avg - 5), and :avg
  const normAvgId = avgId.toLowerCase();
  let foundFinal = false;
  for (const c of computed) {
    if (c === null || typeof c !== "object" || Array.isArray(c)) continue;
    const comp = c as Record<string, unknown>;
    const expr = typeof comp.expression === "string" ? comp.expression : "";
    const norm = normalizeExpr(expr);
    if (!norm.includes("?") || !norm.includes(":")) continue;
    const hasRef = norm.includes(normAvgId);
    const hasGreater100 = norm.includes(">100");
    const hasMinus5 = norm.includes("-5");
    if (hasRef && hasGreater100 && hasMinus5) {
      foundFinal = true;
      break;
    }
  }
  if (!foundFinal) {
    return {
      valid: false,
      message: `Must have a computed final result: avg > 100 ? (avg - 5) : avg (using your average id '${avgId}'). resultMessages should display this final value.`,
    };
  }

  return { valid: true };
}
