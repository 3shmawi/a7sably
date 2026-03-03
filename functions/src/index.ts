import * as fs from "fs";
import * as path from "path";
import { defineSecret } from "firebase-functions/params";
import { setGlobalOptions } from "firebase-functions/v2";
import { onRequest } from "firebase-functions/v2/https";
import { validateGenerateRequest } from "./validateRequest";
import { generateWithGemini } from "./gemini";
import { parseJsonFromResponse } from "./parseJsonFromResponse";
import { validateSchemaStrictish } from "./validateSchemaStrictish";
import { verifySchemaMatchesRequirement } from "./gemini";

/** Increase if complex requirements often need more tries; each attempt = 1 generate + 1 verify call. */
const MAX_ATTEMPTS = 8;

const SYSTEM_GUARDRAILS =
  "Return ONLY JSON. No markdown.\n" +
  "Never substitute a different calculator than requested.\n" +
  "If requirement says 3 numbers, you must output 3 number fields.\n" +
  "If requirement describes conditional logic, you MUST implement it in computed expressions.\n\n";

/** Deploy with: firebase functions:secrets:set A7SABLY_GEMINI_API_KEY */
const geminiApiKeySecret = defineSecret("A7SABLY_GEMINI_API_KEY");

function getSchemaSpec(): string {
  const specPath = path.join(__dirname, "..", "schema-spec.md");
  try {
    return fs.readFileSync(specPath, "utf-8");
  } catch {
    throw new Error("Schema spec not found");
  }
}

/** Prefer secret (deployed); fall back to process.env for local/emulator. */
function getGeminiApiKey(): string {
  try {
    const fromSecret = geminiApiKeySecret.value();
    if (fromSecret && fromSecret.trim().length > 0) {
      return fromSecret.trim();
    }
  } catch {
    // Secret not set (e.g. emulator); use env
  }
  const fromEnv = process.env.A7SABLY_GEMINI_API_KEY;
  if (fromEnv && fromEnv.trim().length > 0) {
    return fromEnv.trim();
  }
  throw new Error(
    "A7SABLY_GEMINI_API_KEY is not set. Set the secret with: firebase functions:secrets:set A7SABLY_GEMINI_API_KEY"
  );
}

function sendError(res: { status: (n: number) => void; setHeader: (a: string, b: string) => void; send: (s: string) => void }, status: number, code: string, error: string) {
  res.status(status);
  res.setHeader("Content-Type", "application/json");
  res.send(JSON.stringify({ error, code }));
}

function buildRetryPromptForValidationFailure(
  previousJson: unknown,
  validationError: string,
  userRequirement: string
): string {
  return (
    `The previous response failed validation. You MUST fix the schema and output only the corrected JSON (no markdown, no explanation).\n\n` +
    `ORIGINAL REQUIREMENT (implement this exactly):\n"${userRequirement}"\n\n` +
    `WHY IT FAILED (address this): ${validationError}\n\n` +
    `CHECKLIST: Implement the requirement exactly (correct inputs, computed fields, and logic). Do not output a different calculator. Fix the error above. Output ONLY raw JSON.\n\n` +
    `Previous JSON (fix and return a new version):\n${JSON.stringify(previousJson, null, 2)}`
  );
}

function buildRetryPromptForInvalidJson(): string {
  return (
    "Your previous response was not valid JSON. Output only a single valid JSON object. " +
    "Do not wrap in markdown code blocks or add any explanation."
  );
}

setGlobalOptions({ region: "europe-west1" });

export const generateCalculatorSchema = onRequest(
  { cors: true, secrets: [geminiApiKeySecret] },
  async (req, res) => {
    if (req.method !== "POST") {
      sendError(res, 405, "INVALID_REQUEST", "Method not allowed");
      return;
    }

    let body: unknown;
    try {
      body = req.body && typeof req.body === "object" ? req.body : JSON.parse(req.body ?? "{}");
    } catch {
      sendError(res, 400, "INVALID_REQUEST", "Invalid JSON body");
      return;
    }

    const validation = validateGenerateRequest(body);
    if (!validation.valid) {
      sendError(res, validation.status, validation.code, validation.error);
      return;
    }

    const { prompt, language } = validation;
    let apiKey: string;
    try {
      apiKey = getGeminiApiKey();
    } catch (e) {
      const message = e instanceof Error ? e.message : "API key not configured";
      sendError(res, 502, "INTERNAL_ERROR", message);
      return;
    }

    const schemaSpec = getSchemaSpec();
    const languageNote =
      language && language !== "en"
        ? `\n\nUse language "${language}" for title, description, and all user-facing labels and messages.`
        : "";
    const systemPrompt = `${SYSTEM_GUARDRAILS}${schemaSpec}${languageNote}`;

    let lastParsed: unknown = null;
    let lastValidationError: string = "";
    let rawResponse: string;

    for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
      const userPrompt =
        attempt === 1
          ? `Generate a calculator that matches this requirement exactly.\nDo NOT output unrelated templates (e.g. rectangle/area or average of 2 numbers). Must match requirement EXACTLY.\n\n${prompt}`
          : lastValidationError
            ? buildRetryPromptForValidationFailure(lastParsed, lastValidationError, prompt)
            : buildRetryPromptForInvalidJson();

      try {
        rawResponse = await generateWithGemini({
          systemPrompt,
          userPrompt,
          apiKey,
        });
      } catch (e) {
        const message = e instanceof Error ? e.message : "LLM request failed";
        sendError(res, 502, "GENERATION_FAILED", message);
        return;
      }

      let parsed: unknown;
      try {
        parsed = parseJsonFromResponse(rawResponse);
      } catch {
        lastParsed = null;
        lastValidationError = "";
        console.log(`generateCalculatorSchema attempt ${attempt} parse failed`);
        continue;
      }

      lastParsed = parsed;

      const strictish = validateSchemaStrictish(parsed);
      if (!strictish.valid) {
        lastValidationError = strictish.message;
        console.log(`generateCalculatorSchema attempt ${attempt} schemaStrictish failure: ${strictish.message}`);
        continue;
      }

      let verify: { match: true } | { match: false; reason: string };
      try {
        verify = await verifySchemaMatchesRequirement(apiKey, prompt, JSON.stringify(parsed, null, 2));
      } catch (e) {
        const msg = e instanceof Error ? e.message : "Verification request failed";
        lastValidationError = msg;
        console.log(`generateCalculatorSchema attempt ${attempt} verifySchemaMatchesRequirement error: ${msg}`);
        continue;
      }
      if (!verify.match) {
        lastValidationError = verify.reason;
        console.log(`generateCalculatorSchema attempt ${attempt} semantic match failure: ${verify.reason}`);
        continue;
      }

      console.log(`generateCalculatorSchema attempt ${attempt} success`);
      res.status(200);
      res.setHeader("Content-Type", "application/json");
      res.send(JSON.stringify({ schema: parsed }));
      return;
    }

    sendError(
      res,
      502,
      "GENERATION_FAILED",
      `Could not generate valid schema after ${MAX_ATTEMPTS} attempts. Last error: ${lastValidationError || "Invalid JSON"}`
    );
  }
);
