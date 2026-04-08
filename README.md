# a7sably

<p align="center">
  <img src="android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_monochrome.png" alt="a7sably logo" width="160" />
</p>

A7sably is a Flutter app that lets users create and run custom calculators from plain-language prompts.

## What this app does

- Converts a user idea (for example, "average of 3 numbers" or pricing rules) into a calculator schema.
- Generates calculator definitions through Firebase Cloud Functions using an LLM pipeline.
- Stores and displays created calculators and run history in the app.
- Supports RTL-aware UI flows and localized calculator behavior.

## Architecture at a glance

- **Flutter client** for calculator creation, execution, and history.
- **Firebase Functions backend** for prompt enhancement, schema generation, and validation.
- **Local persistence** for saved calculators and previous runs.

## Backend notes

The `functions` service uses a multi-step generation pipeline:

1. Prompt enhancement (OpenAI or Gemini fallback)
2. Schema generation (Gemini)
3. Validation and requirement matching checks

See `functions/README.md` for API setup, secrets, and deployment details.
