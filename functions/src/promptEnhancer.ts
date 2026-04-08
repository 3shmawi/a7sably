/**
 * Prompt enhancer: converts vague user prompts into structured requirements
 * for more reliable schema generation. Uses Gemini (free).
 */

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

export interface EnhanceParams {
  userPrompt: string;
  geminiApiKey: string;
}

export async function enhancePrompt(params: EnhanceParams): Promise<string> {
  const { userPrompt, geminiApiKey } = params;

  const url = `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent?key=${encodeURIComponent(geminiApiKey)}`;

  const body = {
    systemInstruction: {
      parts: [{ text: ENHANCER_SYSTEM }],
    },
    contents: [
      {
        role: "user",
        parts: [
          {
            text: `User's calculator requirement:\n\n"${userPrompt.replace(/"/g, '\\"')}"\n\nOutput the structured requirement:`,
          },
        ],
      },
    ],
    generationConfig: {
      temperature: 0.1,
      maxOutputTokens: 1024,
    },
  };

  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify(body),
  });

  if (!res.ok) {
    const errText = await res.text();
    throw new Error(`Prompt enhancer failed: ${res.status} ${errText}`);
  }

  const data = (await res.json()) as {
    candidates?: Array<{
      content?: { parts?: Array<{ text?: string }> };
    }>;
  };

  const text = data.candidates?.[0]?.content?.parts?.[0]?.text?.trim();

  if (!text) {
    throw new Error("Prompt enhancer returned no text");
  }

  return text;
}
