# Schema Generation API (Firebase Cloud Functions)

Generates calculator JSON schema from a user prompt using a **multi-model pipeline**:

1. **Prompt Enhancer** (OpenAI or Gemini) – converts vague prompts into structured requirements
2. **Generator** (Gemini) – produces the calculator JSON
3. **Validator** (Gemini) – verifies the schema matches the user's intent

OpenAI is used only for prompt enhancement (1 lightweight call). Generation and validation use Gemini. If OpenAI returns 429 (quota exceeded), enhancement falls back to Gemini automatically.

**Free API keys for testing:**  
- **Gemini** (recommended): https://aistudio.google.com/app/apikey – no credit card  
- **Groq**: https://console.groq.com – free tier, Llama models  
- **Together.ai**: https://together.ai – free tier  
- **OpenRouter**: https://openrouter.ai – unified API, free limited usage

## Setup

1. Install dependencies: `npm install`
2. **API keys** – one secret `A7SABLY_SECRETS` containing JSON (see `secrets.example.json`):
   - `firebase functions:secrets:set A7SABLY_SECRETS` then paste the JSON (with your real keys)
   - `GEMINI_API_KEY` required; `OPENAI_API_KEY` optional for prompt enhancement (use `"disabled"` for Gemini-only)
3. Build: `npm run build`
4. Deploy: from project root, `firebase deploy --only functions`

## Endpoint

- **POST** (HTTPS) to the function URL (see Firebase Console after deploy).
- **Body**: `{ "prompt": "e.g. average of two numbers", "language": "en" }` (language optional).
- **Success 200**: `{ "schema": { ... } }`
- **Error 4xx/5xx**: `{ "error": "...", "code": "INVALID_REQUEST" | "PROMPT_TOO_LONG" | "GENERATION_FAILED" | "ENHANCEMENT_FAILED" | "INTERNAL_ERROR" }`

## Request limits

- `prompt`: required, non-empty string, max 2000 characters.

## Validation and retry

The function validates generated JSON (required keys, types, structure), runs deterministic pattern checks. If validation fails, it retries up to **12 times** with different temperatures, sending the validation error back to the LLM. Only valid schema is returned; after 12 failed attempts the function returns 502 with `GENERATION_FAILED`.
