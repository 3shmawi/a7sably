/**
 * Strict-ish server-side schema validation: shape, enums, unique ids, dependsOn references.
 * Used before semantic requirement matching so malformed JSON is rejected first.
 */

const ID_PATTERN = /^[a-zA-Z_][a-zA-Z0-9_]*$/;
const REQUIRED_ROOT_KEYS = [
  "schemaVersion",
  "formId",
  "title",
  "description",
  "settings",
  "fields",
  "computed",
  "rules",
  "resultMessages",
];

const VALIDATE_ON_VALUES = ["submit", "change", "blur"] as const;
const FIELD_TYPES = ["number", "text", "email", "phone", "date", "dropdown", "checkbox"] as const;
const RULE_SEVERITIES = ["error", "warning", "info"] as const;
const RESULT_MESSAGE_TYPES = ["success", "info", "warning", "error"] as const;

export interface ValidateSchemaStrictishSuccess {
  valid: true;
  ids: { fieldIds: string[]; computedIds: string[]; allIds: string[] };
}

export interface ValidateSchemaStrictishFailure {
  valid: false;
  message: string;
}

export type ValidateSchemaStrictishResult =
  | ValidateSchemaStrictishSuccess
  | ValidateSchemaStrictishFailure;

export function validateSchemaStrictish(obj: unknown): ValidateSchemaStrictishResult {
  if (obj === null || typeof obj !== "object" || Array.isArray(obj)) {
    return { valid: false, message: "Schema must be a JSON object" };
  }

  const root = obj as Record<string, unknown>;

  for (const key of REQUIRED_ROOT_KEYS) {
    if (!(key in root)) {
      return { valid: false, message: `Missing required key: ${key}` };
    }
  }

  if (root.schemaVersion !== 1) {
    return { valid: false, message: "schemaVersion must be 1" };
  }

  if (typeof root.formId !== "string" || root.formId.trim().length === 0) {
    return { valid: false, message: "formId must be a non-empty string" };
  }

  if (!ID_PATTERN.test((root.formId as string).trim())) {
    return { valid: false, message: "formId must match pattern [a-zA-Z_][a-zA-Z0-9_]*" };
  }

  if (typeof root.title !== "string" || root.title.trim().length === 0) {
    return { valid: false, message: "title must be a non-empty string" };
  }

  // settings
  if (typeof root.settings !== "object" || root.settings === null || Array.isArray(root.settings)) {
    return { valid: false, message: "settings must be an object" };
  }
  const settings = root.settings as Record<string, unknown>;
  const validateOn = settings.validateOn;
  if (
    typeof validateOn !== "string" ||
    !(VALIDATE_ON_VALUES as readonly string[]).includes(validateOn)
  ) {
    return {
      valid: false,
      message: `settings.validateOn must be one of: ${VALIDATE_ON_VALUES.join(", ")}`,
    };
  }
  const decimalPrecision = settings.decimalPrecision;
  if (
    typeof decimalPrecision !== "number" ||
    !Number.isInteger(decimalPrecision) ||
    decimalPrecision < 0 ||
    decimalPrecision > 6
  ) {
    return { valid: false, message: "settings.decimalPrecision must be an integer 0-6" };
  }
  const submitButtonText = settings.submitButtonText;
  if (typeof submitButtonText !== "string" || submitButtonText.trim().length === 0) {
    return { valid: false, message: "settings.submitButtonText must be a non-empty string" };
  }

  // fields
  if (!Array.isArray(root.fields) || root.fields.length === 0) {
    return { valid: false, message: "fields must be a non-empty array" };
  }
  const fieldIds: string[] = [];
  const fields = root.fields as Record<string, unknown>[];
  for (let i = 0; i < fields.length; i++) {
    const f = fields[i];
    if (f === null || typeof f !== "object" || Array.isArray(f)) {
      return { valid: false, message: `fields[${i}] must be an object` };
    }
    const id = f.id;
    if (typeof id !== "string" || id.trim().length === 0) {
      return { valid: false, message: `fields[${i}].id must be a non-empty string` };
    }
    if (!ID_PATTERN.test(id)) {
      return { valid: false, message: `fields[${i}].id must match pattern [a-zA-Z_][a-zA-Z0-9_]*` };
    }
    if (fieldIds.includes(id)) {
      return { valid: false, message: `fields[${i}].id duplicates field id '${id}'` };
    }
    fieldIds.push(id);
    if (typeof f.label !== "string" || f.label.trim().length === 0) {
      return { valid: false, message: `fields[${i}].label must be a non-empty string` };
    }
    if (typeof f.type !== "string" || !(FIELD_TYPES as readonly string[]).includes(f.type)) {
      return {
        valid: false,
        message: `fields[${i}].type must be one of: ${FIELD_TYPES.join(", ")}`,
      };
    }
    if (typeof f.required !== "boolean") {
      return { valid: false, message: `fields[${i}].required must be a boolean` };
    }
  }

  // computed
  if (!Array.isArray(root.computed)) {
    return { valid: false, message: "computed must be an array" };
  }
  const computedIds: string[] = [];
  const allIdsSoFar = [...fieldIds];
  const computed = root.computed as Record<string, unknown>[];
  for (let i = 0; i < computed.length; i++) {
    const c = computed[i];
    if (c === null || typeof c !== "object" || Array.isArray(c)) {
      return { valid: false, message: `computed[${i}] must be an object` };
    }
    const id = c.id;
    if (typeof id !== "string" || id.trim().length === 0) {
      return { valid: false, message: `computed[${i}].id must be a non-empty string` };
    }
    if (!ID_PATTERN.test(id)) {
      return { valid: false, message: `computed[${i}].id must match pattern [a-zA-Z_][a-zA-Z0-9_]*` };
    }
    if (allIdsSoFar.includes(id)) {
      return { valid: false, message: `computed[${i}].id '${id}' collides with field or computed id` };
    }
    computedIds.push(id);
    allIdsSoFar.push(id);
    if (typeof c.label !== "string" || c.label.trim().length === 0) {
      return { valid: false, message: `computed[${i}].label must be a non-empty string` };
    }
    if (typeof c.type !== "string") {
      return { valid: false, message: `computed[${i}].type must be a string` };
    }
    if (!Array.isArray(c.dependsOn)) {
      return { valid: false, message: `computed[${i}].dependsOn must be an array` };
    }
    const deps = c.dependsOn as unknown[];
    for (let d = 0; d < deps.length; d++) {
      const ref = deps[d];
      if (typeof ref !== "string") {
        return { valid: false, message: `computed[${i}].dependsOn[${d}] must be a string` };
      }
      if (!allIdsSoFar.includes(ref)) {
        return { valid: false, message: `computed[${i}].dependsOn references unknown id '${ref}'` };
      }
    }
    if (typeof c.expression !== "string") {
      return { valid: false, message: `computed[${i}].expression must be a string` };
    }
  }

  // rules
  if (!Array.isArray(root.rules)) {
    return { valid: false, message: "rules must be an array" };
  }
  const rules = root.rules as Record<string, unknown>[];
  for (let i = 0; i < rules.length; i++) {
    const r = rules[i];
    if (r === null || typeof r !== "object" || Array.isArray(r)) {
      return { valid: false, message: `rules[${i}] must be an object` };
    }
    if (typeof r.id !== "string" || r.id.trim().length === 0) {
      return { valid: false, message: `rules[${i}].id must be a non-empty string` };
    }
    if (typeof r.when !== "string" || r.when.trim().length === 0) {
      return { valid: false, message: `rules[${i}].when must be a non-empty string` };
    }
    if (
      typeof r.severity !== "string" ||
      !(RULE_SEVERITIES as readonly string[]).includes(r.severity)
    ) {
      return {
        valid: false,
        message: `rules[${i}].severity must be one of: ${RULE_SEVERITIES.join(", ")}`,
      };
    }
    if (typeof r.message !== "string" || r.message.trim().length === 0) {
      return { valid: false, message: `rules[${i}].message must be a non-empty string` };
    }
  }

  // resultMessages
  if (!Array.isArray(root.resultMessages)) {
    return { valid: false, message: "resultMessages must be an array" };
  }
  const resultMessages = root.resultMessages as Record<string, unknown>[];
  for (let i = 0; i < resultMessages.length; i++) {
    const rm = resultMessages[i];
    if (rm === null || typeof rm !== "object" || Array.isArray(rm)) {
      return { valid: false, message: `resultMessages[${i}] must be an object` };
    }
    if (typeof rm.id !== "string" || rm.id.trim().length === 0) {
      return { valid: false, message: `resultMessages[${i}].id must be a non-empty string` };
    }
    if (typeof rm.when !== "string" || rm.when.trim().length === 0) {
      return { valid: false, message: `resultMessages[${i}].when must be a non-empty string` };
    }
    if (
      typeof rm.type !== "string" ||
      !(RESULT_MESSAGE_TYPES as readonly string[]).includes(rm.type)
    ) {
      return {
        valid: false,
        message: `resultMessages[${i}].type must be one of: ${RESULT_MESSAGE_TYPES.join(", ")}`,
      };
    }
    if (typeof rm.message !== "string" || rm.message.trim().length === 0) {
      return { valid: false, message: `resultMessages[${i}].message must be a non-empty string` };
    }
  }

  const allIds = [...fieldIds, ...computedIds];
  return {
    valid: true,
    ids: { fieldIds, computedIds, allIds },
  };
}
