/**
 * Request body for POST /generateCalculatorSchema
 */
export interface GenerateSchemaRequest {
  prompt: string;
  language?: string;
}

const MAX_PROMPT_LENGTH = 2000;

export interface RequestValidationResult {
  valid: true;
  prompt: string;
  language: string;
}

export interface RequestValidationError {
  valid: false;
  status: number;
  code: string;
  error: string;
}

export function validateGenerateRequest(
  body: unknown
): RequestValidationResult | RequestValidationError {
  if (body === null || typeof body !== "object" || Array.isArray(body)) {
    return {
      valid: false,
      status: 400,
      code: "INVALID_REQUEST",
      error: "Request body must be a JSON object",
    };
  }

  const obj = body as Record<string, unknown>;
  const prompt = obj.prompt;

  if (prompt === undefined) {
    return {
      valid: false,
      status: 400,
      code: "INVALID_REQUEST",
      error: "Missing required field: prompt",
    };
  }

  if (typeof prompt !== "string") {
    return {
      valid: false,
      status: 400,
      code: "INVALID_REQUEST",
      error: "prompt must be a string",
    };
  }

  const trimmed = prompt.trim();
  if (trimmed.length === 0) {
    return {
      valid: false,
      status: 400,
      code: "INVALID_REQUEST",
      error: "prompt cannot be empty",
    };
  }

  if (trimmed.length > MAX_PROMPT_LENGTH) {
    return {
      valid: false,
      status: 400,
      code: "PROMPT_TOO_LONG",
      error: `prompt must be at most ${MAX_PROMPT_LENGTH} characters`,
    };
  }

  const language =
    typeof obj.language === "string" && obj.language.trim().length > 0
      ? obj.language.trim()
      : "en";

  return {
    valid: true,
    prompt: trimmed,
    language,
  };
}
