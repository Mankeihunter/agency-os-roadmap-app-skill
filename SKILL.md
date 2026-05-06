---
name: roadmap-app
description: >
  Generate an interactive single-file HTML roadmap app from a workspace's SETUP-ROADMAP.md.
  Includes check-off tracking, per-task notes, resource links, optional team-sync via Supabase,
  and per-workspace data isolation. Use when building a setup checklist or implementation roadmap
  that the owner (and optionally a partner) will work through over weeks.
  Triggers on: roadmap app, interactive checklist, setup app, implementation tracker, build roadmap app,
  team checklist, project roadmap app, sync roadmap, shareable to-do app.
compatibility: Claude Code
---

# Roadmap-App-Generator

Erzeugt eine **vollständige Single-File-HTML-App** aus der `SETUP-ROADMAP.md` der aktiven Workspace. Mit Häkchen-Tracking, Notizen pro Task, Resource-Links zu allen Workspace-Dateien, und optionalem Live-Sync zwischen mehreren Personen via Supabase.

> **Wichtig:** Diese App ist kein Standard-Build von Agency OS. Sie ist eine Helper-Layer **nach** Build 6/7/8, wenn die Setup-Roadmap existiert und der Owner sie systematisch abarbeiten will.

---

## Wann triggern

Wenn der User eines davon sagt:

- "Bau mir eine Roadmap-App"
- "Mach die SETUP-ROADMAP zur interaktiven App"
- "Interaktive Checkliste für [workspace]"
- "Roadmap-App für [Projekt]"
- "Team-Checklist mit Sync"
- "Übergabe-App für [Partner]" 
- Wenn ein Workspace `SETUP-ROADMAP.md` enthält und der User danach gefragt wird, was als nächstes passieren soll

Wenn unklar: "Ich sehe in deinem Workspace eine SETUP-ROADMAP. Soll ich daraus eine interaktive App machen?"

---

## Voraussetzungen

| Input | Pflicht | Quelle |
|---|---|---|
| `SETUP-ROADMAP.md` | Ja | Workspace-Root oder vom User gegeben |
| Workspace-Slug | Ja | aus `brand/_active.md` ableiten |
| Owner-Name | Ja | aus `owner-profile.md` |
| Brand-Farben | Nein | aus `voice-profile.md` / `context.md`, fallback Navy/Coral/Off-White |
| Team-Mitglieder | Optional | wenn Sync gewünscht: User fragen |
| Supabase-Credentials | Optional | nur wenn Team-Sync aktiv |

---

## Workflow

### Schritt 1: Roadmap parsen

Lese `SETUP-ROADMAP.md` und extrahiere:

- **Phasen:** Markdown-H2 (`## Phase X . Name`) inkl. Woche, Ziel, geschätzte Stunden
- **Tasks:** Markdown-H3 (`### Task X . Title`) inkl. Vorbedingung, Aufgabe, Output, Zeit, Kritisch (ja/nein)

Die Roadmap muss **dieser Standard-Struktur** folgen, sonst Parser-Fail. Falls nicht: **STOP** und User fragen, ob die Roadmap angepasst werden soll oder eine Custom-Parsing-Logik gebraucht wird.

### Schritt 2: Resource-Mapping

Scanne alle `.md`, `.html`, `.docx`, `.pptx` im Workspace und erstelle pro Task ein **Resource-Mapping** (welche Dateien sind für diesen Task relevant):

- Heuristik: Task-Titel + Aufgabe-Text → Filename-Match (z.B. "LinkedIn-Profil-Update" → `linkedin-optimization-guide.md`)
- Externe Tools: Aus Aufgabe-Text URLs / Tool-Namen extrahieren (ThriveCart, Calendly, Meta etc.) → externe Links zugewiesen
- Falls für einen Task **keine** Resources gefunden: leeres Array, kein Fehler

Siehe `references/resource-mapping.md` für die volle Heuristik.

### Schritt 3: Sync-Modus wählen

**STOP. User fragen. Auf Antwort warten.**

> "Soll die Roadmap-App synchronisiert werden zwischen mehreren Personen, oder reicht localStorage?
>
> **A) Solo (localStorage)** — Daten bleiben in deinem Browser. Kein Setup. Default.
>
> **B) Team-Sync (Supabase)** — Mehrere Personen sehen denselben Stand in Echtzeit. Braucht einmaligen Supabase-Setup-Schritt.
>
> Bei B: Welcher Supabase? Eigenes Projekt oder verwenden wir das bestehende `aipractitioner` Projekt mit Workspace-Filterung?"

### Schritt 4: Bei Team-Sync — Workspace-Setup

Wenn der User Sync will:

1. **Supabase-Projekt klären:**
   - Eigenes neues Projekt → User legt es an, gibt URL + anon-Key
   - Bestehendes Projekt → User gibt URL + anon-Key, der workspace-slug grenzt die Daten ab

2. **Schema prüfen:**
   - Tabellen `roadmap_tasks` und `roadmap_notes` mit `workspace` Spalte (siehe `references/supabase-schema.sql`)
   - Wenn nicht vorhanden: SQL ausgeben und User-Action fordern (DDL braucht service_role, Markus macht es im Dashboard)

3. **Team-Mitglieder festlegen:**
   - Mindestens 2 Namen (z.B. "Markus" und "Josef")
   - Werden in der App als User-Auswahl-Modal beim ersten Öffnen angeboten

### Schritt 5: HTML-App generieren

Lade `references/template-app.html`. Ersetze die Template-Platzhalter:

| Platzhalter | Befüllen mit |
|---|---|
| `{{APP_TITLE}}` | aus owner-profile, z.B. "AI Practitioner . Setup-Roadmap" |
| `{{APP_EYEBROW}}` | "[Workspace] . [Hauptdomain]" oder ähnlich |
| `{{WORKSPACE_SLUG}}` | exakter Workspace-Name (für Supabase-Filter) |
| `{{ROADMAP_DATA_JSON}}` | parsed roadmap als JSON-Literal |
| `{{RESOURCES_BY_TASK_JSON}}` | resource-map als JSON-Literal |
| `{{TOTAL_HOURS}}` | Summe aller Task-Stunden |
| `{{TOTAL_TASKS}}` | Anzahl Tasks |
| `{{SYNC_MODE}}` | "local" oder "supabase" |
| `{{SUPABASE_URL}}` | wenn sync, sonst leer |
| `{{SUPABASE_ANON_KEY}}` | wenn sync, sonst leer |
| `{{TEAM_MEMBERS_JSON}}` | wenn sync: `["Markus", "Josef"]`, sonst `[]` |
| `{{BRAND_NAVY}}` / `{{BRAND_CORAL}}` / `{{BRAND_OFF_WHITE}}` | aus voice-profile / fallback |

### Schritt 6: Speichern + Öffnen

- Datei: `brand/[workspace]/roadmap-app.html`
- Browser auto-öffnen via `start "" "...html"` (Windows) oder `open ...html` (Mac)
- Bei Sync: bestätigen, dass die SQL noch im Supabase-Dashboard ausgeführt werden muss (Link mitgeben)

### Schritt 7: Output zusammenfassen

```markdown
## Roadmap-App generiert

- **Datei:** brand/[workspace]/roadmap-app.html (Single-File, ~70KB)
- **Sync-Modus:** [Solo / Team-Sync via Supabase]
- **Tasks:** [N] in [M] Phasen, ~[X]h Gesamt-Setup
- **Resource-Links:** [Y] (intern + extern)
- **Team:** [Liste der Namen, falls Sync]

Nächster Schritt: [Supabase-SQL ausführen / App öffnen und loslegen]
```

---

## Multi-Workspace-Datenmodell

Ein einziges Supabase-Projekt kann **alle** zukünftigen Roadmap-Apps tragen. Tabellen-Schema:

```sql
roadmap_tasks (
  workspace text not null,    -- workspace-slug, isoliert die Daten
  task_id   int not null,
  done      boolean,
  completed_at timestamptz,
  completed_by text,
  updated_at timestamptz,
  updated_by text,
  primary key (workspace, task_id)
);

roadmap_notes (
  id        uuid primary key,
  workspace text not null,
  task_id   int not null,
  text      text,
  author    text,
  created_at timestamptz
);
```

Jede generierte App filtert ihre Queries mit `.eq('workspace', '[workspace_slug]')`. So koexistieren beliebig viele Projekte in einem Supabase-Projekt.

---

## Anti-Patterns

| Was nicht | Warum |
|---|---|
| **Roadmap parsen ohne Standard-Struktur** | Brittler Parser. Wenn die `SETUP-ROADMAP.md` von der erwarteten Struktur abweicht, **STOP** und User fragen, statt zu raten. |
| **Resources erraten ohne File-Scan** | Faul und ungenau. Erst `ls` durchs Workspace, dann mappen. |
| **Anon-Key in öffentliche Repos** | Auch wenn RLS aktiv ist: Der Key gehört in private Repos oder hinter Auth. App-Datei mit Anon-Key = Repo muss privat sein. |
| **Sync-Modus ohne Bestätigung wählen** | Bei Sync-Setup gibt es Folge-Aufgaben (SQL ausführen). Solo ist Default. Bei Unsicherheit Solo wählen. |
| **Resources ohne Existenz-Check verlinken** | Wenn `quentn-implementation-guide.md` im Workspace nicht existiert, nicht verlinken. Fallback: extern oder weglassen. |

---

## Output-Standards

- **Datei:** Single-File-HTML, alle CSS und JS embedded, keine externen Build-Schritte
- **Größe:** unter 100 KB (CDN-Imports wie Supabase-JS sind erlaubt)
- **Mobile-fähig:** Responsive bei < 768 px
- **Offline-fähig:** localStorage-Fallback wenn Supabase unreachable
- **Export-fähig:** "Export JSON"-Button für Backup

---

## Reference Files

- `references/template-app.html` — Master-HTML-Template mit Platzhaltern
- `references/supabase-schema.sql` — Multi-Workspace-SQL-Schema
- `references/resource-mapping.md` — Heuristik für File-zu-Task-Zuordnung
- `references/parse-roadmap.md` — Parser-Spec für SETUP-ROADMAP.md
- `references/AGENCY_OS_PROPOSAL.md` — English version of this skill, formatted to be merged into the Agency OS plugin

---

## Cross-Skill Integration

| Skill | Beziehung |
|---|---|
| `agency-os:funnel-architect` (Build 4) | Erzeugt SETUP-ROADMAP-relevante Funnel-Setup-Items |
| `agency-os:meta-lead-system` (Build 6) | Erzeugt Meta-Ad-Setup-Items |
| `agency-os:client-delivery-engine` (Build 8) | Erzeugt Client-Delivery-Roadmap, idealer Trigger |

Die Roadmap-App liest die finalisierte `SETUP-ROADMAP.md` und braucht keine direkte Schema-Verbindung zu anderen Skills.

---

*Roadmap-App Skill V1. Built by Markus + Claude für Agency OS (Markus Habermehl, automationskurs.de).*
