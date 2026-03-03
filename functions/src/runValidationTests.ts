/**
 * Local acceptance tests for strictish schema validation (no test framework).
 * Semantic match is now generic LLM verification in the main flow.
 * Run: npm run test:validation
 */

import { validateSchemaStrictish } from "./validateSchemaStrictish";

// Valid full schema (strictish should pass)
const correctSchema = {
  schemaVersion: 1,
  formId: "three_avg_conditional",
  title: "Three numbers average then subtract 5 if > 100",
  description: "",
  settings: {
    validateOn: "submit" as const,
    decimalPrecision: 2,
    submitButtonText: "Calculate",
  },
  fields: [
    { id: "a", label: "First", type: "number" as const, required: true },
    { id: "b", label: "Second", type: "number" as const, required: true },
    { id: "c", label: "Third", type: "number" as const, required: true },
  ],
  computed: [
    {
      id: "avg",
      label: "Average",
      type: "number",
      dependsOn: ["a", "b", "c"],
      expression: "(a + b + c) / 3",
    },
    {
      id: "final",
      label: "Result",
      type: "number",
      dependsOn: ["avg"],
      expression: "avg > 100 ? (avg - 5) : avg",
    },
  ],
  rules: [],
  resultMessages: [
    { id: "r1", when: "final != null", type: "info" as const, message: "Result: {final}." },
  ],
};

const invalidSchemaMissingKeys = { schemaVersion: 1, formId: "x" };
const invalidSchemaBadValidateOn = {
  ...correctSchema,
  settings: {
    ...correctSchema.settings,
    validateOn: "invalid",
  },
};

function run(): void {
  let failed = 0;

  const strict1 = validateSchemaStrictish(correctSchema);
  if (!strict1.valid) {
    console.error("Case 1 FAIL: valid schema should pass strictish:", strict1.message);
    failed++;
  } else {
    console.log("Case 1 PASS: valid schema passed strictish");
  }

  const strict2a = validateSchemaStrictish(invalidSchemaMissingKeys);
  if (strict2a.valid) {
    console.error("Case 2a FAIL: schema missing keys should fail strictish");
    failed++;
  } else {
    console.log("Case 2a PASS: missing keys failed strictish:", strict2a.message);
  }

  const strict2b = validateSchemaStrictish(invalidSchemaBadValidateOn);
  if (strict2b.valid) {
    console.error("Case 2b FAIL: invalid validateOn should fail strictish");
    failed++;
  } else {
    console.log("Case 2b PASS: invalid validateOn failed strictish:", strict2b.message);
  }

  if (failed > 0) {
    console.error(`\n${failed} test(s) failed.`);
    process.exit(1);
  }
  console.log("\nAll validation tests passed.");
}

run();
