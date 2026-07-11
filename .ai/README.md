# AI Instructions — Derivation Strategy

## Architecture

```
.ai/
  instructions.md          <-- SINGLE SOURCE OF TRUTH for conventions (edit this)
  README.md                <-- This file
  skills/                  <-- Reusable task prompts (portable across tools)
    new-model/
      SKILL.md             <-- Generate migration + model from DBML
    new-endpoint/
      SKILL.md             <-- Generate full endpoint (controller, request, manager, validator, serializer, route, Bruno doc)
    seed-admin/
      SKILL.md             <-- Seed bootstrap Identities::Admin from env vars
  scripts/
    add-skill.sh           <-- Helper to generate LLM-specific pointers for a skill

.claude/skills/            <-- Claude Code skill pointers
  new-model/
    SKILL.md               <-- References .ai/skills/new-model/SKILL.md
  new-endpoint/
    SKILL.md               <-- References .ai/skills/new-endpoint/SKILL.md
  seed-admin/
    SKILL.md               <-- References .ai/skills/seed-admin/SKILL.md

.cursor/rules/             <-- Cursor rule pointers
  carwash-conventions.mdc  <-- Coding conventions (always-on)
  new-model.mdc            <-- References .ai/skills/new-model/SKILL.md
  new-endpoint.mdc         <-- References .ai/skills/new-endpoint/SKILL.md
  seed-admin.mdc           <-- References .ai/skills/seed-admin/SKILL.md

CLAUDE.md                  <-- Claude Code (reads .ai/instructions.md)
AGENTS.md                  <-- OpenAI Codex (reads .ai/instructions.md)
```

## How It Works

All conventions live in **`.ai/instructions.md`**. All reusable task prompts live in **`.ai/skills/<skill-name>/SKILL.md`**.

Tool-specific files (`.claude/skills/`, `.cursor/rules/`) are thin pointers that say:
> "Read and follow the instructions in `.ai/skills/<skill-name>/SKILL.md`"

### Available Skills

| Skill | Directory | Purpose |
|---|---|---|
| `/new-model` | `.ai/skills/new-model/` | Generate migration + model from a DBML table definition |
| `/new-endpoint` | `.ai/skills/new-endpoint/` | Generate controller action, request, manager, validator, serializer, route, and Bruno doc |
| `/seed-admin` | `.ai/skills/seed-admin/` | Seed bootstrap `Identities::Admin` user from environment variables |

### Adding a New Skill

1. Create `.ai/skills/{skill-name}/SKILL.md` with frontmatter (`name`, `description`) and instructions
2. Run `.ai/scripts/add-skill.sh {skill-name}` to generate pointer files
3. Commit all files
