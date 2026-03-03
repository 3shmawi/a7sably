/**
 * Minimal server-side validation so we don't return obviously invalid JSON.
 * Full validation remains in the Flutter app (FormSchemaValidator).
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

export function validateSchemaMinimal(obj: unknown): { valid: true } | { valid: false; message: string } {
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

  if (typeof root.settings !== "object" || root.settings === null || Array.isArray(root.settings)) {
    return { valid: false, message: "settings must be an object" };
  }

  if (!Array.isArray(root.fields) || root.fields.length === 0) {
    return { valid: false, message: "fields must be a non-empty array" };
  }

  if (!Array.isArray(root.computed)) {
    return { valid: false, message: "computed must be an array" };
  }

  if (!Array.isArray(root.rules)) {
    return { valid: false, message: "rules must be an array" };
  }

  if (!Array.isArray(root.resultMessages)) {
    return { valid: false, message: "resultMessages must be an array" };
  }

  return { valid: true };
}
