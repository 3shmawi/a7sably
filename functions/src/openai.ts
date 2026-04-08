/**
 * OpenAI (ChatGPT) API – used for prompt enhancement only (lightweight).
 * Generation and validation use Gemini to avoid quota issues.
 */

const OPENAI_BASE = "https://api.openai.com/v1";
const OPENAI_MODEL = "gpt-4o-mini";

const ENHANCER_SYSTEM = `You are a requirement clarifier for calculator builders. Your job is to take a user's brief or vague description and output a clear, structured requirement that a code generator can implement exactly.

Output format (plain text, no JSON):
1. INPUTS: List each input field with id, label, type (number/text/etc), and any constraints.
2. COMPUTED: List each computed value with id, expression (using input ids), and when to show.
3. CONDITIONALS: Any if/when logic (e.g. "if X > 100 then result = X - 5 else result = X").
4. RULES: Validation rules (e.g. "error if any input negative").
5. RESULT MESSAGES: What to display for success/warning/error cases.

Be precise: if user says "3 numbers", output exactly 3 inputs. If user says "average", specify the expression (e.g. (a+b+c)/3 for 3 numbers).
If the user's prompt is already clear, still output the structured format.
Output ONLY the structured requirement, no preamble or explanation.`;

export interface EnhancePromptParams {
  userPrompt: string;
  apiKey: string;
}

export async function enhancePromptWithOpenAI(params: EnhancePromptParams): Promise<string> {
  const { userPrompt, apiKey } = params;

  const url = `${OPENAI_BASE}/chat/completions`;

  const body = {
    model: OPENAI_MODEL,
    messages: [
      { role: "system", content: ENHANCER_SYSTEM },
      {
        role: "user",
        content: `User's calculator requirement:\n\n"${userPrompt.replace(/"/g, '\\"')}"\n\nOutput the structured requirement:`,
      },
    ],
    temperature: 0.1,
    max_tokens: 1024,
  };

  const res = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${apiKey}`,
    },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    const errText = await res.text();
    throw new Error(`OpenAI API error ${res.status}: ${errText}`);
  }

  const data = (await res.json()) as {
    choices?: Array<{ message?: { content?: string } }>;
  };

  const text = data.choices?.[0]?.message?.content?.trim();

  if (!text) {
    throw new Error("OpenAI returned no text");
  }

  return text;
}

