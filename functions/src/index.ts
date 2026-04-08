import * as fs from "fs";
import * as path from "path";
import { defineSecret } from "firebase-functions/params";
import { setGlobalOptions } from "firebase-functions/v2";
import { onRequest } from "firebase-functions/v2/https";
import { validateGenerateRequest } from "./validateRequest";
import { generateWithGemini } from "./gemini";
import { enhancePromptWithOpenAI } from "./openai";
import { enhancePrompt } from "./promptEnhancer";
import { parseJsonFromResponse } from "./parseJsonFromResponse";
import { validateSchemaStrictish } from "./validateSchemaStrictish";
import { validateMatchesRequirement } from "./validateMatchesRequirement";
import { verifySchemaMatchesRequirement } from "./gemini";

/** Increase if complex requirements often need more tries. */
const MAX_ATTEMPTS = 12;

const SYSTEM_GUARDRAILS =
  "Return ONLY JSON. No markdown.\n" +
  "Never substitute a different calculator than requested.\n" +
  "If requirement says 3 numbers, you must output 3 number fields.\n" +
  "If requirement describes conditional logic, you MUST implement it in computed expressions.\n\n";

/** Single secret containing JSON: { "GEMINI_API_KEY": "...", "OPENAI_API_KEY": "..." }. See secrets.example.json */
const a7sablySecrets = defineSecret("A7SABLY_SECRETS");

function getSchemaSpec(): string {
  const specPath = path.join(__dirname, "..", "schema-spec.md");
  try {
    return fs.readFileSync(specPath, "utf-8");
  } catch {
    throw new Error("Schema spec not found");
  }
}

interface A7sablySecrets {
  GEMINI_API_KEY?: string;
  OPENAI_API_KEY?: string;
}

function getSecrets(): A7sablySecrets {
  try {
    const raw = a7sablySecrets.value();
    if (!raw || raw.trim().length === 0) {
      throw new Error("A7SABLY_SECRETS is empty");
    }
    const parsed = JSON.parse(raw) as A7sablySecrets;
    return parsed;
  } catch (e) {
    const msg = e instanceof Error ? e.message : "Failed to load A7SABLY_SECRETS";
    throw new Error(`${msg}. Set with: firebase functions:secrets:set A7SABLY_SECRETS (value = secrets.example.json content)`);
  }
}

function getGeminiApiKey(): string {
  const secrets = getSecrets();
  const key = secrets.GEMINI_API_KEY?.trim();
  if (!key) {
    throw new Error("A7SABLY_SECRETS must contain GEMINI_API_KEY");
  }
  return key;
}

function getOpenAIApiKey(): string | null {
  const secrets = getSecrets();
  const key = secrets.OPENAI_API_KEY?.trim();
  if (!key || key.toLowerCase() === "disabled") {
    return null;
  }
  return key;
}

function sendError(res: { status: (n: number) => void; setHeader: (a: string, b: string) => void; send: (s: string) => void }, status: number, code: string, error: string) {
  res.status(status);
  res.setHeader("Content-Type", "application/json");
  res.send(JSON.stringify({ error, code }));
}

function buildRetryPromptForValidationFailure(
  previousJson: unknown,
  validationError: string,
  userRequirement: string,
  enhancedRequirement: string
): string {
  return (
    `The previous response failed validation. You MUST fix the schema and output only the corrected JSON (no markdown, no explanation).\n\n` +
    `ORIGINAL REQUIREMENT:\n"${userRequirement}"\n\n` +
    `STRUCTURED REQUIREMENT (implement exactly):\n${enhancedRequirement}\n\n` +
    `WHY IT FAILED (address this specifically): ${validationError}\n\n` +
    `Fix ONLY the error above. Do not change correct parts. Output ONLY raw JSON.\n\n` +
    `Previous JSON (fix and return):\n${JSON.stringify(previousJson, null, 2)}`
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
  { cors: true, secrets: [a7sablySecrets] },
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
    let geminiApiKey: string;
    try {
      geminiApiKey = getGeminiApiKey();
    } catch (e) {
      const message = e instanceof Error ? e.message : "Gemini API key not configured";
      sendError(res, 502, "INTERNAL_ERROR", message);
      return;
    }

    const openaiApiKey = getOpenAIApiKey();

    const schemaSpec = getSchemaSpec();
    const languageNote =
      language && language !== "en"
        ? `\n\nUse language "${language}" for title, description, and all user-facing labels and messages.`
        : "";
    const systemPrompt = `${SYSTEM_GUARDRAILS}${schemaSpec}${languageNote}`;

    let enhancedRequirement: string;
    try {
      if (openaiApiKey) {
        try {
          enhancedRequirement = await enhancePromptWithOpenAI({
            userPrompt: prompt,
            apiKey: openaiApiKey,
          });
        } catch (openaiErr) {
          const errMsg = openaiErr instanceof Error ? openaiErr.message : String(openaiErr);
          if (errMsg.includes("429") || errMsg.includes("insufficient_quota") || errMsg.includes("quota")) {
            console.warn("OpenAI quota exceeded, falling back to Gemini for enhancement:", errMsg);
            enhancedRequirement = await enhancePrompt({ userPrompt: prompt, geminiApiKey });
          } else {
            throw openaiErr;
          }
        }
      } else {
        enhancedRequirement = await enhancePrompt({
          userPrompt: prompt,
          geminiApiKey,
        });
      }
    } catch (e) {
      const msg = e instanceof Error ? e.message : "Prompt enhancement failed";
      console.error("enhancePrompt error:", msg);
      sendError(res, 502, "ENHANCEMENT_FAILED", msg);
      return;
    }

    let lastParsed: unknown = null;
    let lastValidationError: string = "";
    let rawResponse: string;

    for (let attempt = 1; attempt <= MAX_ATTEMPTS; attempt++) {
      const temperature = attempt <= 4 ? 0 : attempt <= 8 ? 0.2 : 0.3;
      const userPrompt =
        attempt === 1
          ? `Generate a calculator that matches this requirement exactly.\n\n` +
            `STRUCTURED REQUIREMENT:\n${enhancedRequirement}\n\n` +
            `ORIGINAL USER REQUEST (for context): "${prompt}"\n\n` +
            `Do NOT output unrelated templates. Must match requirement EXACTLY. Output ONLY raw JSON.`
          : lastValidationError
            ? buildRetryPromptForValidationFailure(lastParsed, lastValidationError, prompt, enhancedRequirement)
            : buildRetryPromptForInvalidJson();

      try {
        rawResponse = await generateWithGemini({
          systemPrompt,
          userPrompt,
          apiKey: geminiApiKey,
          temperature,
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

      const patternMatch = validateMatchesRequirement(parsed, prompt);
      if (!patternMatch.valid) {
        lastValidationError = patternMatch.message;
        console.log(`generateCalculatorSchema attempt ${attempt} pattern match failure: ${patternMatch.message}`);
        continue;
      }

      let verify: { match: true } | { match: false; reason: string };
      try {
        verify = await verifySchemaMatchesRequirement(geminiApiKey, prompt, JSON.stringify(parsed, null, 2));
      } catch (e) {
        const msg = e instanceof Error ? e.message : "Verification request failed";
        lastValidationError = msg;
        console.log(`generateCalculatorSchema attempt ${attempt} verify error: ${msg}`);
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
