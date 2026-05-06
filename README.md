# Roadmap App . Agency OS Skill

> Drop-in skill for [Agency OS](https://github.com/anthropics/agency-os) (or any Claude Code workspace) that converts a `SETUP-ROADMAP.md` into a fully interactive single-file HTML application with check-off tracking, per-task notes, resource links, and optional team-sync via Supabase.

**Status:** Field-tested on a production B2B course business workspace (36 tasks, 8 phases, ~47.5h setup over 8 weeks).

---

## What it does

After Agency OS Builds 4–8 produce a `SETUP-ROADMAP.md`, agency owners face a 6–8 week implementation marathon. Markdown is great for reference, terrible for tracking *what's actually done*.

This skill solves that gap. One trigger generates a self-contained HTML file that:

- Renders all tasks grouped by phase with weekly schedule, hours estimate, critical-path markers
- Tracks completion via checkboxes . persisted in `localStorage` (default) or Supabase (team mode)
- Captures notes/questions per task ("Stripe not connected yet" against Task 6)
- Links every task to relevant workspace resources (internal docs + external tools)
- Syncs in real time across team members when Supabase mode is enabled
- Falls back to localStorage when offline . no data loss

---

## Installation

### As a user-level skill in Claude Code

```bash
cd ~/.claude/skills
git clone https://github.com/Mankeihunter/agency-os-roadmap-app-skill.git roadmap-app
```

Then add a line to your `CLAUDE.md`:

```markdown
## Custom Skills
- **roadmap-app** — Generates an interactive HTML app from SETUP-ROADMAP.md.
  See `~/.claude/skills/roadmap-app/SKILL.md`.
```

That's it. Next time you say "build a roadmap app" or "interactive checklist for [project]" in a workspace that has a `SETUP-ROADMAP.md`, Claude triggers this skill.

### As an Agency OS pull request

If you're maintaining Agency OS itself, see [`references/AGENCY_OS_PROPOSAL.md`](references/AGENCY_OS_PROPOSAL.md) for full integration notes and three options (new Build 9 / optional helper / embed in Build 8).

---

## How it works

```
SETUP-ROADMAP.md  ──(parse-roadmap.md)──►  ROADMAP_DATA (JSON)
                                                  │
workspace files   ──(resource-mapping.md)──►  RESOURCES_BY_TASK (JSON)
                                                  │
                                                  ▼
                          template-app.html  +  data  ──►  roadmap-app.html
                                                  │
                          (optional)  supabase-schema.sql  ──►  Supabase project
```

Three reference files do the heavy lifting; `SKILL.md` orchestrates.

### Multi-workspace data model

When Supabase mode is enabled, **one Supabase project hosts all roadmaps across all client workspaces**. Tables include a `workspace` column for isolation. Adding a new client = adding a new workspace slug. Marginal infrastructure cost: zero.

```sql
roadmap_tasks (workspace, task_id, done, ...)
roadmap_notes (id, workspace, task_id, text, author, created_at)
```

Every query filters with `.eq('workspace', WORKSPACE_SLUG)`. Realtime subscriptions are per-workspace channels.

---

## Repo structure

```
roadmap-app/
├── SKILL.md                          # Skill orchestration (currently in German, translatable)
├── README.md                         # This file
├── LICENSE                           # MIT
├── references/
│   ├── template-app.html             # ~43KB single-file HTML/CSS/JS template with placeholders
│   ├── supabase-schema.sql           # Multi-workspace SQL schema with RLS + Realtime
│   ├── parse-roadmap.md              # Markdown → JSON parser specification
│   ├── resource-mapping.md           # Workspace files → tasks heuristic
│   └── AGENCY_OS_PROPOSAL.md         # Formal proposal for Agency OS maintainers
```

---

## Translation status

`SKILL.md` and the template's UI strings are currently in German. To use as English-default:
1. Translate `SKILL.md` (instructions and trigger phrases)
2. Add UI string placeholders to `template-app.html` (`{{LABEL_DONE}}`, `{{LABEL_CRITICAL}}`, `{{LABEL_NOTES}}`, etc.)
3. Have the skill emit localized strings based on `voice-profile.md` language field

---

## Author

Markus Habermehl . [automationskurs.de](https://automationskurs.de)
Built collaboratively with Claude (Sonnet 4.5).

## License

MIT . see [LICENSE](LICENSE).

Free to fork, modify, integrate into Agency OS, rename, productize. If you build something interesting on top, I'd love to hear about it: `markus@automationskurs.de`.
