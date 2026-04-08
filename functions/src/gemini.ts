/**
 * Call Google Gemini API to generate calculator JSON from user prompt.
 * API key via secret (A7SABLY_GEMINI_API_KEY) or env fallback.
 */

const GEMINI_MODEL = "gemini-2.5-flash";
const GEMINI_BASE = "https://generativelanguage.googleapis.com/v1beta";

export interface GeminiGenerateParams {
  systemPrompt: string;
  userPrompt: string;
  apiKey: string;
  temperature?: number;
}

export async function generateWithGemini(params: GeminiGenerateParams): Promise<string> {
  const { systemPrompt, userPrompt, apiKey, temperature = 0.2 } = params;
  const url = `${GEMINI_BASE}/models/${GEMINI_MODEL}:generateContent?key=${encodeURIComponent(apiKey)}`;

  const body = {
    systemInstruction: {
      parts: [{ text: systemPrompt }],
    },
    contents: [
      {
        role: "user",
        parts: [{ text: userPrompt }],
      },
    ],
    generationConfig: {
      temperature,
      maxOutputTokens: 2048,
      topP: 0.95,
    },
  };

  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    const errText = await res.text();
    throw new Error(`Gemini API error ${res.status}: ${errText}`);
  }

  const data = (await res.json()) as {
    candidates?: Array<{
      content?: {
        parts?: Array<{ text?: string }>;
      };
    }>;
  };

  const text =
    data.candidates?.[0]?.content?.parts?.[0]?.text?.trim();

  if (!text) {
    throw new Error("Gemini returned no text");
  }

  return text;
}

/** Generic verification: ask the model if the schema matches the user requirement. Works for any requirement. */
export interface VerifySchemaResult {
  match: true;
}

export interface VerifySchemaMismatch {
  match: false;
  reason: string;
}

export async function verifySchemaMatchesRequirement(
  apiKey: string,
  userRequirement: string,
  schemaJson: string
): Promise<VerifySchemaResult | VerifySchemaMismatch> {
  const url = `${GEMINI_BASE}/models/${GEMINI_MODEL}:generateContent?key=${encodeURIComponent(apiKey)}`;

  const prompt =
    `The user asked for this calculator:\n\n"${userRequirement.replace(/"/g, '\\"')}"\n\n` +
    `We generated this JSON schema:\n\n${schemaJson}\n\n` +
    `Does this schema correctly and fully implement what the user asked for? ` +
    `Reply with exactly one line: either MATCH or MISMATCH: <concrete fix in one sentence, e.g. "Add third field c, change avg to (a+b+c)/3">.`;

  const body = {
    contents: [{ role: "user", parts: [{ text: prompt }] }],
    generationConfig: {
      temperature: 0,
      maxOutputTokens: 256,
    },
  };

  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    const errText = await res.text();
    throw new Error(`Gemini API error ${res.status}: ${errText}`);
  }

  const data = (await res.json()) as {
    candidates?: Array<{ content?: { parts?: Array<{ text?: string }> } }>;
  };
  const text = data.candidates?.[0]?.content?.parts?.[0]?.text?.trim() ?? "";

  const upper = text.toUpperCase().trim();
  if (upper.startsWith("MATCH")) {
    return { match: true };
  }
  const mismatchIdx = text.toUpperCase().indexOf("MISMATCH");
  if (mismatchIdx !== -1) {
    const after = text.slice(mismatchIdx + 8).replace(/^:\s*/, "").trim();
    return { match: false, reason: after || "Schema does not match the user requirement." };
  }
  return { match: false, reason: "Verification could not determine a match. Ensure the schema implements the requirement exactly." };
}
