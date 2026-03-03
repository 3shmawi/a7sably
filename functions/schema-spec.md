# Calculator JSON Schema Specification (schemaVersion 1)

**CRITICAL: The user will send their requirement in a separate message. You MUST generate a calculator that matches that requirement EXACTLY. Do not substitute a different calculator (e.g. rectangle area, or average of two numbers) when the user asks for something else (e.g. three numbers, average, subtract 5 if total > 100). Use the examples below only as format reference; the inputs, computed fields, and logic must come from the user's description.**

You must output a single JSON object that conforms to this schema. Output ONLY the raw JSON, no markdown code fences, no explanation.

## Root structure (all required except where noted)

- **schemaVersion** (number): Always `1`.
- **formId** (string): Unique identifier, non-empty. Pattern: `^[a-zA-Z_][a-zA-Z0-9_]*$` (e.g. `average_calc_v1`, `my_calculator`).
- **title** (string): Display title of the calculator, non-empty.
- **description** (string): Short description for users; can be empty string.
- **settings** (object): See below.
- **fields** (array): At least one input field. See below.
- **computed** (array): Can be empty `[]`. Computed/calculated fields. See below.
- **rules** (array): Can be empty `[]`. Validation/inline rules. See below.
- **resultMessages** (array): Can be empty `[]`. Conditional result messages. See below.

## settings (object)

- **validateOn** (string): One of `submit`, `change`, `blur`. Default `submit`.
- **decimalPrecision** (number): Integer 0–6. Default `2`.
- **submitButtonText** (string): Non-empty (e.g. "Calculate", "احسب").
- **resultStrategy** (string, optional): One of `firstMatch`, `allMatches`. Default `firstMatch`.
- **currencyCode** (string, optional): Exactly 3 characters if present (e.g. "USD", "EGP").

## fields[] (input fields)

Each element is an object:

- **id** (string): Unique among all fields and computed. Pattern: `^[a-zA-Z_][a-zA-Z0-9_]*$`.
- **label** (string): Non-empty label.
- **type** (string): One of `number`, `text`, `email`, `phone`, `date`, `dropdown`, `checkbox`.
- **required** (boolean): Whether the field is required.
- **ui** (object, optional): `{ "hint": "e.g. 10", "keyboard": "number" }`. **keyboard** one of: `number`, `text`, `email`, `phone`.
- **constraints** (object, optional):
  - For **number**: `min`, `max`, `step` (numbers). If both min and max present, min must be <= max.
  - For **text** / **email** / **phone**: `minLength`, `maxLength` (integers), `pattern` (string regex).

## computed[] (calculated fields)

Each element is an object:

- **id** (string): Unique among all fields and computed. Same id pattern as fields.
- **label** (string): Non-empty.
- **type** (string): Use `number` (other types not fully supported).
- **dependsOn** (array of strings): List of field or computed ids that this expression uses. Order can matter for evaluation; each id must exist in fields or computed.
- **expression** (string): Expression using only: numbers, operators `+ - * /`, comparisons `== != < > <= >=`, logical `&& ||`, ternary `condition ? valueIfTrue : valueIfFalse`, parentheses, and variable names (ids from fields/computed). No function calls. Examples: `(a + b) / 2`, `fare_price * passengers_count`, `difference < 0 ? (shortage_amount / fare_price) : 0`.
- **ui** (object, optional): e.g. `{ "show": true }`.

## rules[] (validation rules)

Each element is an object:

- **id** (string): Unique among rules, non-empty.
- **when** (string): Boolean expression (same syntax as computed expressions, e.g. `a < 0 || b < 0`, `difference > 0`).
- **severity** (string): One of `error`, `warning`, `info`.
- **message** (string): Non-empty message shown when condition is true.
- **targetFieldId** (string, optional): If present, must be an existing field id.

## resultMessages[] (conditional result messages)

Each element is an object:

- **id** (string): Unique among result messages, non-empty.
- **when** (string): Boolean expression (e.g. `difference == 0`, `avg != null`).
- **type** (string): One of `success`, `info`, `warning`, `error`.
- **message** (string): Non-empty. Can include placeholders: `{fieldId}` or `{fieldId:format}`. Formats: `N0` (integer), `N2` (2 decimals), `C` (currency). Example: `The average is {avg}.` or `Total: {expected_total:C}`.
- **title** (string, optional).
- **priority** (number, optional): Integer.

## Expression language (for computed.expression, rules.when, resultMessages.when)

- **Literals**: numbers (e.g. `0`, `1.5`), `true`, `false`, `null`.
- **Variables**: identifiers that are field or computed ids (e.g. `a`, `fare_price`, `expected_total`).
- **Arithmetic**: `+`, `-`, `*`, `/`, parentheses.
- **Comparison**: `==`, `!=`, `<`, `>`, `<=`, `>=`.
- **Logical**: `&&`, `||`.
- **Ternary**: `condition ? valueIfTrue : valueIfFalse`.
- No function calls. Only reference ids that exist in fields or computed; dependencies must be acyclic.

## Example 1 (minimal: average of two numbers)

```json
{"schemaVersion":1,"formId":"average_calc_v1","title":"Average Calculator","description":"Enter two numbers to calculate the average.","settings":{"validateOn":"submit","decimalPrecision":2,"submitButtonText":"Calculate"},"fields":[{"id":"a","label":"First number","type":"number","required":true,"ui":{"hint":"e.g. 10","keyboard":"number"},"constraints":{"min":0,"max":1000,"step":1}},{"id":"b","label":"Second number","type":"number","required":true,"ui":{"hint":"e.g. 20","keyboard":"number"},"constraints":{"min":0,"max":1000,"step":1}}],"computed":[{"id":"avg","label":"Average","type":"number","dependsOn":["a","b"],"expression":"(a + b) / 2","ui":{"show":true}}],"rules":[{"id":"sanity_check","when":"a < 0 || b < 0","severity":"error","message":"Numbers cannot be negative."}],"resultMessages":[{"id":"ok","when":"avg != null","type":"info","message":"The average is {avg}."}]}
```

## Example 2 (with rules and result messages)

Transport fare: inputs fare per person, passenger count, collected amount. Computed: expected total, difference, shortage, missing/paid people equivalent. Rules for excess/exact/shortage; result messages with placeholders.

```json
{"schemaVersion":1,"formId":"transport_fare_calc_v2","title":"Transport Fare Calculator","description":"Compute expected total, difference, and how many did not pay.","settings":{"validateOn":"submit","decimalPrecision":2,"submitButtonText":"Calculate","resultStrategy":"firstMatch","currencyCode":"EGP"},"fields":[{"id":"fare_price","label":"Fare per person","type":"number","required":true,"ui":{"hint":"e.g. 10","keyboard":"number"},"constraints":{"min":0.01}},{"id":"passengers_count","label":"Passenger count","type":"number","required":true,"ui":{"hint":"e.g. 14","keyboard":"number"},"constraints":{"min":1,"step":1}},{"id":"collected_amount","label":"Collected amount","type":"number","required":true,"ui":{"hint":"e.g. 150","keyboard":"number"},"constraints":{"min":0}}],"computed":[{"id":"expected_total","label":"Expected total","type":"number","dependsOn":["fare_price","passengers_count"],"expression":"fare_price * passengers_count","ui":{"show":true}},{"id":"difference","label":"Difference (collected - expected)","type":"number","dependsOn":["collected_amount","expected_total"],"expression":"collected_amount - expected_total","ui":{"show":true}},{"id":"shortage_amount","label":"Shortage amount","type":"number","dependsOn":["difference"],"expression":"difference < 0 ? (0 - difference) : 0","ui":{"show":false}},{"id":"missing_people_equivalent","label":"People who did not pay (equivalent)","type":"number","dependsOn":["shortage_amount","fare_price","difference"],"expression":"difference < 0 ? (shortage_amount / fare_price) : 0","ui":{"show":true}},{"id":"paid_people_equivalent","label":"People who paid (equivalent)","type":"number","dependsOn":["passengers_count","missing_people_equivalent"],"expression":"passengers_count - missing_people_equivalent","ui":{"show":true}}],"rules":[{"id":"collected_more","when":"difference > 0","severity":"warning","message":"Collected more than expected."},{"id":"collected_exact","when":"difference == 0","severity":"info","message":"Amount collected matches expected."},{"id":"collected_short","when":"difference < 0","severity":"error","message":"Shortage in collected amount."}],"resultMessages":[{"id":"result_exact","when":"difference == 0","type":"success","message":"Exact. Expected: {expected_total:C}, Collected: {collected_amount:C}."},{"id":"result_extra","when":"difference > 0","type":"warning","message":"Over by {difference:C}. Expected: {expected_total:C}, Collected: {collected_amount:C}."},{"id":"result_shortage","when":"difference < 0","type":"error","message":"Short by {shortage_amount:C}. Missing payers equivalent: {missing_people_equivalent:N2}. Paid equivalent: {paid_people_equivalent:N2}."}]}
```

Remember: output ONLY the raw JSON object, no markdown and no explanation.
