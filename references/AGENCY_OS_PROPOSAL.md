# Roadmap App Skill — Proposal for Agency OS

> A drop-in skill that converts a workspace's `SETUP-ROADMAP.md` into a fully interactive single-file HTML application. Enables agency owners and their clients to track implementation progress, leave context-aware notes per task, and (optionally) sync state in real time across team members.

**Author:** Markus Habermehl (built collaboratively with Claude)
**License:** Free to integrate into Agency OS, modify, rename
**Status:** Field-tested on `automationskurs.de` workspace (AI Practitioner program, 36 tasks, 8 phases, ~47.5h setup)

---

## What it does

After Builds 4–8 produce a `SETUP-ROADMAP.md`, agency owners typically face a 6–8 week implementation marathon: 30+ tasks across multiple tools, vendors, and team members. Markdown is great for reference; it is terrible for tracking *what's actually done*.

The Roadmap App skill solves this by generating, in one shot, a self-contained HTML file that:

1. **Renders all tasks** grouped by phase, with weekly schedule, hours estimate, and critical-path markers
2. **Tracks completion** via checkboxes — persisted in `localStorage` (default) or Supabase (team mode)
3. **Captures notes/questions per task** — owner can flag "Stripe not connected yet" against Task 6 without losing context
4. **Links every task to its supporting resources** — internal docs from the workspace (Quentn guide, sales-page HTML, ICA profile…) plus external tools (ThriveCart, Calendly, Meta Business)
5. **Syncs in real time across team members** when Supabase mode is enabled — owner and a delivery partner each see the other's checkmarks within ~1 second
6. **Survives offline** — Supabase outage falls back to localStorage; no data loss

---

## Why it belongs in Agency OS

The current 8-build sequence ends with `client-delivery-engine` producing a 30-day plan. But there's a gap between *plan documented* and *plan executed*. Right now, the agency owner exports the plan to Notion or prints the markdown, and tracking lives outside the system.

This skill closes that gap:

- **For agency-mode workspaces (`_default`):** Owner tracks their own setup work for the agency
- **For client-mode workspaces (`client--*`):** Owner shares the app URL with the client; both check off milestones together
- **For multi-person teams:** Founder + delivery lead + client all on the same checklist with attribution

It's also a **trust artifact**: a private link the agency can hand to the client — "here's exactly where we are, in real time" — that beats any status email.

---

## Architecture

### Single file, zero build

The output is one `roadmap-app.html` (~70KB, ~2000 lines including CSS+JS). No build pipeline, no framework. Opens via `file://` or hosted anywhere static (Netlify, S3, custom domain).

### Multi-workspace data model

When Supabase mode is enabled, **one Supabase project hosts all roadmaps across all client workspaces**. Tables include a `workspace` column for isolation:

```sql
roadmap_tasks (
  workspace text, task_id int, done bool,
  completed_at, completed_by, updated_at, updated_by,
  primary key (workspace, task_id)
);

roadmap_notes (
  id uuid, workspace text, task_id int,
  text, author, created_at
);
```

Every query the app issues is filtered with `.eq('workspace', WORKSPACE_SLUG)`. So a client opening their app sees only their workspace's data, even though the database holds dozens of agencies' roadmaps.

This is by design: agency owners run *one* Supabase project and reuse it for every client they onboard. Marginal cost per new project: zero.

### Dependency graph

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

Three reference files do the heavy lifting; the SKILL.md orchestrates.

---

## Workflow (skill execution)

When triggered (e.g., user says "build a roadmap app", or skill auto-triggers on workspace with `SETUP-ROADMAP.md`), the skill:

1. **Parses the roadmap** following the structural conventions in `references/parse-roadmap.md`. If the file deviates from the standard structure → STOP and ask user.

2. **Inventories workspace files** and maps them to tasks via `references/resource-mapping.md` heuristics: explicit filename mentions in task text, keyword-to-file rules, external tool URL extraction.

3. **Asks the user about sync mode** (BLOCKING):
   - Solo (localStorage)
   - Team (Supabase) — and which Supabase project to use

4. **If team mode:** confirms or creates the multi-workspace schema, collects team member names + roles for the user-selection modal.

5. **Generates the HTML** by substituting placeholders in `references/template-app.html`:
   - `{{ROADMAP_DATA_JSON}}` — parsed roadmap
   - `{{RESOURCES_BY_TASK_JSON}}` — resource map
   - `{{WORKSPACE_SLUG}}` — for Supabase row filtering
   - `{{TEAM_MEMBERS_JSON}}` — `[{"name": "...", "role": "..."}]`
   - `{{SYNC_MODE}}`, `{{SUPABASE_URL}}`, `{{SUPABASE_ANON_KEY}}`
   - `{{BRAND_NAVY}}` / `{{BRAND_CORAL}}` / `{{BRAND_OFF_WHITE}}` from `voice-profile.md`
   - `{{APP_TITLE}}`, `{{APP_EYEBROW}}`, `{{APP_HEADLINE}}` from owner profile

6. **Saves** to `brand/[workspace]/roadmap-app.html` and auto-opens in browser.

7. **Reports** what was generated and any pending action (e.g., run the SQL once if Supabase tables don't exist).

---

## What's included in this proposal

```
roadmap-app/
├── SKILL.md                          # Skill orchestration (currently in German, ready to translate)
├── references/
│   ├── template-app.html             # ~43KB single-file HTML/CSS/JS template with placeholders
│   ├── supabase-schema.sql           # Multi-workspace SQL schema with RLS + Realtime
│   ├── parse-roadmap.md              # Markdown → JSON parser specification
│   ├── resource-mapping.md           # Workspace files → tasks heuristic
│   └── AGENCY_OS_PROPOSAL.md         # This file
```

---

## Translation notes

- **SKILL.md** is currently in German. To merge into Agency OS as English, translate triggers and instructions. The template HTML uses `lang="{{LANG}}"` so non-English variants are supported via the `LANG` placeholder.
- **template-app.html** contains German UI strings (e.g., "Erledigt", "Kritischer Pfad", "Notiz / Rückfrage"). For an English-default skill, expose these as additional placeholders (`{{LABEL_DONE}}`, `{{LABEL_CRITICAL}}`, `{{LABEL_NOTES}}`). The skill instruction would emit the right localized strings based on `voice-profile.md` language field.

---

## Suggested integration points

### Option A: New 9th build

Add `Build 9: Roadmap App` to the master sequence in `agency-os.md`:

> 9. **Build 9: Roadmap App** — Convert the implementation plan from Build 4/6/8 into an interactive checklist with team-sync. Acts as the "execution dashboard" the owner and client work through together.

This is the cleanest fit and how I think about it personally. The Roadmap App is the *bridge* between planning and execution.

### Option B: Optional helper triggered after Build 8

Leave the build sequence at 8 and document the Roadmap App skill as an optional helper invokable any time after Build 4 (when `SETUP-ROADMAP.md` first appears). Less prominent but more flexible.

### Option C: Embed in `client-delivery-engine`

Have Build 8 automatically generate the Roadmap App as part of its output. Removes the separate skill and packages everything as one delivery artifact. Risk: forces all client deliveries through one path, less flexible for agency-mode use.

My recommendation: **Option A**. The skill is conceptually distinct (it converts a static document to an interactive runtime artifact), it's optional but high-value, and it deserves its own slot in the sequence.

---

## Open questions for the Agency OS team

1. **Default Supabase project per agency?** Currently the user provides their own. Should Agency OS host a shared infrastructure (with per-agency keys) so agency owners don't have to set up Supabase themselves?

2. **Dashboard cross-link?** The current `agency-dashboard.html` shows build summaries. Should it cross-link to the live roadmap app for the active workspace?

3. **Client-facing variant?** Right now the app shows all internal resources (the agency's brand DNA, voice profile, etc.). For a client-facing version, we'd want a `roleFilter` flag that hides agency-internal files from the client's view of the same data. Worth scoping.

4. **Notification hooks?** When a critical task is completed by the client, should the agency owner get notified (Slack, email)? Currently silent. Could add a webhook on the Supabase update trigger.

---

## Contact

Markus Habermehl — `markus@automationskurs.de`
Workspace where this is currently in production: `automationskurs` (AI Practitioner program, German-language B2B course business)

Built collaboratively with Claude (Sonnet 4.5) over a single working session in May 2026. Total: ~3 hours including testing, multi-workspace refactor, and this writeup.
