/**
 * LLM provider abstraction for multi-model calculator schema generation.
 * Supports Gemini (free) and OpenAI (ChatGPT).
 */

export interface GenerateParams {
  systemPrompt: string;
  userPrompt: string;
  temperature?: number;
  maxOutputTokens?: number;
}

export interface LLMProvider {
  name: string;
  generate(params: GenerateParams): Promise<string>;
}
