# One-Shot Hand-Off Prompt Template

Use this template for small, well-defined tasks where you're confident Claude Code can complete the work in a single pass without needing human review of a plan first.

Fill in the bracketed sections, then send the entire prompt to Claude Code.

---

## Template

```
You are working on an existing codebase. Your job is to explore, understand, implement, and verify — all in one pass.

## Goal

[GOAL — concrete, unambiguous description of what to build/fix/change]

## Constraints

[CONSTRAINTS — patterns to follow, things to avoid, compatibility requirements]

Default constraints (include unless the user overrides):
- Follow patterns and conventions found in the existing codebase
- Don't refactor unrelated code
- Don't add new dependencies unless strictly necessary
- Maintain backward compatibility

## Scope

[SCOPE — directories/modules to touch, where to stop]

If no explicit scope was given:
- Determine the appropriate scope from the codebase structure
- Stay conservative — change the minimum necessary to achieve the goal
- If you find yourself wanting to modify something outside the obvious scope, note it as a suggestion but don't do it

## Process

1. **Explore first.** Before writing any code:
   - Understand the project structure (`find`, `tree`, `ls`)
   - Read the files most relevant to the task
   - Identify naming conventions, error handling patterns, and architectural style
   - Check for existing similar features you can model your implementation on
   - Look at package manifest / dependency files to understand available tools

2. **Implement.** Write the code following what you discovered. Match the existing style precisely — indentation, naming, comment style, file organization, import ordering.

3. **Verify.** After implementation:
   [VERIFICATION — specific commands to run]

   If tests fail:
   - Read the failure output carefully
   - Fix your implementation (not the tests, unless the tests are wrong)
   - Re-run until green

   If build fails:
   - Fix type errors, import issues, etc.
   - Re-run until clean

4. **Report.** When done, provide:
   - List of files created or modified
   - Brief summary of what you did and why (1-3 sentences)
   - Test/build output (pass or fail + details)
   - Any concerns, assumptions, or suggestions for follow-up
```

---

## Example: Filled Template

```
You are working on an existing codebase. Your job is to explore, understand, implement, and verify — all in one pass.

## Goal

Add a `PATCH /users/:id` endpoint that allows updating a user's `email` and `display_name` fields. Include input validation (valid email format, display_name 1-100 chars) and return appropriate error responses (400 for validation, 404 for not found, 200 with updated user on success).

## Constraints

- Follow the patterns in existing route handlers (check `src/routes/` for examples)
- Use the same validation library already in the project
- Don't modify the auth middleware — the endpoint should use it as-is
- Return error responses in the same format as other endpoints

## Scope

Limit changes to:
- `src/routes/` — new or modified route file
- `src/services/` — business logic
- `src/validators/` — validation schemas if that pattern exists
- `tests/` — corresponding test files

Don't modify database schema, migrations, or shared middleware.

## Process

1. Explore first. [as above]
2. Implement. [as above]
3. Verify:
   - Run `npm test` to confirm all tests pass (existing + new)
   - Run `npm run build` to confirm TypeScript compiles
   - Run `npm run lint` to confirm style compliance
4. Report. [as above]
```
