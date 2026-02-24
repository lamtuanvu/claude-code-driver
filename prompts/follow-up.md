# Follow-Up Hand-Off Prompt Template

Use this template for incremental changes within an existing Claude Code session. This is deliberately minimal — Claude Code already has full context from prior turns in the resumed session.

Only use this when resuming a session (session_id is available). For fresh requests, use one-shot, plan-checkpoint, or hotfix templates instead.

---

## Template

```
## Follow-Up

[FOLLOW_UP_GOAL — what to change, add, or adjust from the previous work]

## Additional Constraints

[FOLLOW_UP_CONSTRAINTS — new constraints only, or "Same as before."]

## Verify

[VERIFICATION — how to confirm the follow-up change works]
```

---

## Example: Adding Validation to a Previously Created Endpoint

```
## Follow-Up

Add password strength validation to the registration endpoint you just created. Require at least 8 characters, one uppercase, one lowercase, and one digit. Return a 400 with a clear error message listing which requirements failed.

## Additional Constraints

Same as before.

## Verify

- Run `npm test` — all tests pass (existing + new validation tests)
- Run `npm run build` — compiles clean
```

---

## Example: Changing a Technical Decision

```
## Follow-Up

Switch the password hashing from the default bcrypt rounds to 12 rounds, and use argon2id instead of bcrypt. Update the existing tests to match.

## Additional Constraints

- Add `argon2` as a dependency (this is an intentional dep addition)
- Update both the registration and login flows to use argon2id
- Keep bcrypt as a fallback for verifying old passwords during migration

## Verify

- Run `npm test` — all tests pass
- Run `npm run build` — compiles clean
- Confirm the new dependency is in `package.json`
```

---

## Tips for OpenClaw

Follow-up prompts should be **lean**. Don't re-explain the goal, constraints, or scope from the original task — Claude Code remembers everything from the resumed session.

Focus on:
- **What changed** since the last turn (new requirement, user feedback, course correction)
- **New constraints only** — don't repeat existing ones unless they changed
- **Verification** — always include this, even for small changes

If the follow-up is substantial enough to feel like a new task (e.g., "actually, scrap the REST API and make it GraphQL"), start a fresh session with one-shot or plan-checkpoint instead.
