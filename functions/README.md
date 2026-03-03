# Schema Generation API (Firebase Cloud Functions)

Generates calculator JSON schema from a user prompt using Google Gemini.

## Setup

1. Install dependencies: `npm install`
2. Set Gemini API key:
   - **Deployed (recommended)**: `firebase functions:secrets:set A7SABLY_GEMINI_API_KEY` then enter your key when prompted. The function uses this secret at runtime.
   - **Local / emulator**: `export A7SABLY_GEMINI_API_KEY=your_key` (secret may be unavailable; env is used as fallback)
3. Build: `npm run build`
4. Deploy: from project root, `firebase deploy --only functions`

## Endpoint

- **POST** (HTTPS) to the function URL (see Firebase Console after deploy).
- **Body**: `{ "prompt": "e.g. average of two numbers", "language": "en" }` (language optional).
- **Success 200**: `{ "schema": { ... } }`
- **Error 4xx/5xx**: `{ "error": "...", "code": "INVALID_REQUEST" | "PROMPT_TOO_LONG" | "GENERATION_FAILED" | "INVALID_SCHEMA" | "INTERNAL_ERROR" }`

## Request limits

- `prompt`: required, non-empty string, max 2000 characters.

## Validation and retry

The function validates generated JSON (required keys, types, structure). If validation fails, it retries up to **5 times**, sending the validation error (or "invalid JSON") back to the LLM so it can fix the output. Only valid schema is returned; after 5 failed attempts the function returns 502 with `GENERATION_FAILED`.
