# Plan-Checkpoint Hand-Off Prompt Template

Use this two-phase template for larger features, ambiguous requirements, or changes that span multiple modules. Phase 1 produces a plan for human review. Phase 2 implements the approved plan.

---

## Phase 1: Exploration & Planning

Send this first. Claude Code will explore the codebase and produce a plan, then stop.

```
You are working on an existing codebase. This is a two-phase task. In this phase, you will ONLY explore and plan. Do NOT implement anything yet.

## Goal

[GOAL — concrete description of the desired outcome]

## Constraints

[CONSTRAINTS — patterns to follow, things to avoid, compatibility requirements]

Default constraints (include unless the user overrides):
- Follow patterns and conventions found in the existing codebase
- Don't refactor unrelated code
- Don't add new dependencies unless strictly necessary
- Maintain backward compatibility

## Scope

[SCOPE — directories/modules to touch, where to stop]

## Your Task: Explore and Plan

1. **Explore the codebase thoroughly:**
   - Map the project structure
   - Read files relevant to the goal
   - Identify the tech stack, frameworks, and key dependencies
   - Understand existing patterns: routing, DB access, error handling, validation, testing style
   - Find similar existing features that can serve as blueprints

2. **Write a plan** covering:
   - **What you found**: Key codebase observations relevant to this task (tech stack, patterns, existing similar features). Keep this brief — just what the human needs to know to evaluate the plan.
   - **Proposed changes**: For each file you'll create or modify, explain what changes you'll make and why. Be specific enough that someone familiar with the codebase could evaluate whether the approach is right.
   - **Open questions**: Anything ambiguous where you need human input. Frame these as "I'm assuming X — is that right?" rather than open-ended questions.
   - **Risks or trade-offs**: Anything the human should know before approving (e.g., "this approach is simpler but less performant" or "this will require a migration").
   - **Verification strategy**: What commands you'll run to confirm correctness.

3. **Output the plan** as a clear, readable document. If possible, write it to `PLAN.md` in the project root. If you can't write files, output it directly.

4. **Stop here.** Do not begin implementation. Wait for approval.
```

---

## Phase 2: Implementation

Send this after the user has reviewed the plan and provided feedback. Include any amendments.

```
The plan is approved. Now implement it.

[If the user had amendments, include them here:]
## Amendments to the Plan
[AMENDMENTS — specific changes or additions the user requested]

## Implementation Instructions

1. Follow the plan you created. If you wrote PLAN.md, re-read it before starting.
2. Implement each change described in the plan.
3. After implementation, verify:
   [VERIFICATION — specific commands to run]
4. Report:
   - List of files created or modified
   - Brief summary of what was implemented
   - Test/build output
   - Any concerns, deviations from the plan, or suggestions for follow-up

If you encounter something unexpected during implementation that wasn't covered in the plan (e.g., a dependency conflict, an API that doesn't work as expected), note it clearly in your report rather than making silent architectural decisions.
```

---

## Example: Two-Phase Invoice PDF Generation

### Phase 1 prompt (sent first):

```
You are working on an existing codebase. This is a two-phase task. In this phase, you will ONLY explore and plan. Do NOT implement anything yet.

## Goal

Add invoice PDF generation to the billing module. Users should be able to request a PDF of any invoice via API endpoint. The PDF should include all invoice line items, totals, tax breakdown, and company branding.

## Constraints

- Use whatever PDF library is already in the project, or the most common one for this stack if none exists
- Follow the existing billing module's patterns for service methods and route handlers
- The PDF should be streamed as a response, not saved to disk
- Include the company logo (should be in assets/ somewhere)

## Scope

Focus on:
- The billing module (services, routes, types)
- Test files for the billing module
- Any shared utilities needed for PDF streaming

Don't modify:
- Database schema or migrations
- Authentication/authorization middleware
- Other modules' code

## Your Task: Explore and Plan
[... rest of Phase 1 template ...]
```

### Phase 2 prompt (sent after user approves):

```
The plan is approved. Now implement it.

## Amendments to the Plan
- Also add a download link in the invoice notification email. The existing email templates are in `src/templates/email/` — add the PDF download URL there.

## Implementation Instructions
1. Follow the plan you created. Re-read PLAN.md before starting.
2. Implement each change.
3. Verify:
   - Run `npm test` — all tests pass
   - Run `npm run build` — compiles clean
   - Manually verify the PDF output looks reasonable by checking the test snapshot
4. Report changes, results, and any concerns.
```

---

## Tips for OpenClaw

When summarizing the plan to the user, focus on:
- **What Claude Code discovered** that the user might not know (e.g., "it found the project uses pdfkit and has a streaming helper")
- **The high-level approach** in 3-5 bullet points
- **Open questions** that need the user's input
- **Risks** the user should weigh in on

Keep it conversational. Don't just parrot the plan — translate it into plain language. The user should be able to say "yes" or "change X" without reading implementation details.
