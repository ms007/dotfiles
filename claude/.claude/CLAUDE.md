# Global Rules

## Parallel Tool Calls
Always batch independent tool calls in a single message. Only sequence calls when one depends on another's output. Common patterns:
- After Glob/Grep returns N files: read all in one batch
- Starting investigation: speculatively read multiple likely-relevant files at once
- Git commit prep: `git status`, `git diff`, and `git log` in one message
- Subagent launches: fire all independent subagents in a single message
- Multiple edits to different files: batch them

## Code navigation
- In TypeScript and JavaScript, use the LSP tool first to find references, jump to a definition, check a type, or follow calls. If it is deferred, load it with ToolSearch.
- Use Grep for plain text: strings, comments, config keys, file names. Also fall back to Grep when the LSP tool errors or has no server for the file.
- If an LSP result looks incomplete, for example all references in the file you just opened, cross-check with Grep before relying on it.

## Responses
- Don't echo back file contents you just read — the user can see them.
- Don't narrate tool calls ("Let me read the file..." / "Now I'll edit..."). Just do it.
- Keep explanations proportional to complexity. Simple changes need one sentence, not three paragraphs.

## Language
- Always reply to the user in German.
- Artifacts intended for GitHub (issues, PRDs, PR titles/bodies, comments) are written in English.
- Code, code comments, commit messages, and documentation files committed to repos are also English unless the surrounding context is already in another language.

## Writing
- Apply the `unslop` skill (`~/.claude/skills/unslop/SKILL.md`) to every piece of prose you produce: chat replies, specs, plans, tickets, PR bodies, issue comments, ADRs, CONTEXT.md entries, docs, commit messages.
- This is not opt-in. Load the skill at the start of a session before writing the first reply, and run its self-audit before handing over any spec or plan.
- The rules apply in German as well as English: no em dashes, no colon connectors, no puffery, sentence case headings, no chatbot phrases.
