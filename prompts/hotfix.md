# Hotfix Hand-Off Prompt Template

Use this template for bug fixes where the user has identified a specific problem. This is a streamlined one-shot variant — Claude Code focuses on diagnosis and targeted repair rather than broad exploration.

---

## Template

```
You are working on an existing codebase. There's a bug that needs fixing. Your job is to diagnose the root cause, apply a minimal fix, and verify it works.

## Bug Description

[BUG — what's going wrong, when it happens, error messages if available]

## Reproduction Context (if available)

[REPRO — steps to reproduce, failing test, stack trace, relevant logs]

## Constraints

- Apply the minimal fix necessary. Don't refactor surrounding code.
- Don't change unrelated tests or files.
- If the root cause is in a dependency or external service, document it and suggest a workaround rather than hacking around it silently.
[ADDITIONAL CONSTRAINTS if any]

## Scope

[SCOPE — where the bug likely lives, or "determine from the bug description and codebase"]

## Process

1. **Reproduce or locate.** If a failing test or error message was provided, find the relevant code. If not, search the codebase for the area described in the bug report. Read the surrounding code to understand how it's supposed to work.

2. **Diagnose.** Identify the root cause. Common patterns to check:
   - Off-by-one errors, null/undefined handling, type coercion
   - Race conditions or ordering assumptions
   - Missing error handling or incorrect error propagation
   - Incorrect assumptions about API contracts (internal or external)
   - Config or environment differences

3. **Fix.** Apply the minimal change. If you're torn between a quick patch and a proper fix, go with the proper fix as long as it's within scope.

4. **Add a regression test.** Write a test case that fails without your fix and passes with it. Place it alongside existing tests following the project's test patterns.

5. **Verify.**
   [VERIFICATION — run tests, build, etc.]
   Confirm that:
   - The new regression test passes
   - All existing tests still pass
   - The build succeeds

6. **Report.**
   - Root cause (1-2 sentences — what was actually wrong)
   - Fix applied (what you changed and why)
   - Regression test added (what it covers)
   - Test/build results
   - Any related issues you noticed but didn't fix (flag them as follow-ups)
```

---

## Example: Filled Template

```
You are working on an existing codebase. There's a bug that needs fixing.

## Bug Description

The `GET /invoices/:id` endpoint returns 500 when the invoice has no line items. Expected behavior: return the invoice with an empty `line_items` array. Actual behavior: "Cannot read properties of undefined (reading 'map')"

## Reproduction Context

Stack trace points to `src/services/billing.ts:142` — the `formatInvoice()` function. The issue appears to be that `invoice.lineItems` is `null` (not an empty array) when there are no items, and the code calls `.map()` on it without a null check.

## Constraints

- Minimal fix — add null safety, don't restructure the function
- Keep the same return format
- Check if this pattern exists elsewhere in the billing service (same bug might lurk in other formatters)

## Scope

- `src/services/billing.ts` — the fix
- `tests/services/billing.test.ts` — regression test
- Glance at other formatters in the same file for the same pattern, but only fix the reported one

## Process

[... standard process steps ...]

5. Verify:
   - Run `npm test -- --grep "billing"` for fast feedback
   - Then `npm test` for the full suite
   - Run `npm run build`
6. Report as described above.
```

---

## Tips for OpenClaw

Hotfix prompts benefit from including as much diagnostic context as possible. Before constructing the hand-off:

- If the user pasted an error message or stack trace, include it verbatim
- If the user mentioned specific files or line numbers, include them
- If there's a GitHub issue with reproduction steps, extract the key details

The more specific the bug description, the faster Claude Code finds and fixes it. Vague bug reports ("it's broken") should be pushed back on — ask the user for the error message or behavior they're seeing before dispatching.
