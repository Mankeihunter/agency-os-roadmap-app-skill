# Parser-Spec für SETUP-ROADMAP.md

> Wie aus der Markdown-Roadmap das ROADMAP_DATA-JSON-Objekt entsteht.

## Erwartete Markdown-Struktur

```markdown
## Phase 1 . Foundation (Woche 1 . 6.-12. Mai 2026)

**Ziel:** Tech-Stack live, Domain steht, Pilot-TN angefragt.

### Task 1 . ThriveCart-Lifetime-Lizenz kaufen

- **Vorbedingung:** Keine
- **Aufgabe:** ThriveCart.com → Lifetime-Plan kaufen (~690 EUR einmalig)
- **Output:** ThriveCart-Account aktiv
- **Zeit:** 30 Min
- **Kritisch:** Ja (alle Käufe laufen darüber)

### Task 2 . ...

**Phase 1 Total:** ~5 h.
```

## Parser-Regeln

### Phasen

- Trigger: H2 (`## Phase ... `)
- Felder zu extrahieren:
  - `id`: aus dem H2-Text generieren, slugified (z.B. "Phase 1 . Foundation" → `phase-1`)
  - `title`: H2-Text bis zur Klammer (z.B. "Phase 1 . Foundation")
  - `week`: Inhalt der ersten Klammer im H2 (z.B. "Woche 1 . 6.-12. Mai 2026")
  - `goal`: erste fett-formatierte Zeile nach H2, die mit `**Ziel:**` beginnt
  - `hours`: aus "Phase X Total: ~N h" Pattern am Ende der Phase

### Tasks

- Trigger: H3 (`### Task N . Title`)
- Felder:
  - `id`: die Zahl nach "Task" (Integer)
  - `title`: alles nach " . " im H3
  - `precondition`: Inhalt von `- **Vorbedingung:** ...`
  - `aufgabe`: Inhalt von `- **Aufgabe:** ...` (kann mehrzeilig sein wenn auf nächster Zeile mit "  - " indented)
  - `output`: Inhalt von `- **Output:** ...`
  - `time`: Inhalt von `- **Zeit:** ...` (z.B. "30 Min", "1-2 h", "90 Min")
  - `hours`: numerische Schätzung aus `time` (siehe Time-Parser)
  - `critical`: Inhalt von `- **Kritisch:** ...` startet mit "Ja" oder "Yes" → `true`, sonst `false`

### Time-Parser

Konvertiere `time` zu `hours` (Float):

| Pattern | Hours |
|---|---|
| "30 Min" | 0.5 |
| "45 Min" | 0.75 |
| "90 Min" | 1.5 |
| "1 h" | 1 |
| "2 h" | 2 |
| "1-2 h" | 1.5 (Mittel) |
| "3-5 h" | 4 |
| "0" | 0 |

Bei Bereichen (X-Y): `(X+Y)/2`.

## Output-JSON-Struktur

```json
{
  "totalHours": 47.5,
  "phases": [
    {
      "id": "phase-1",
      "title": "Phase 1 . Foundation",
      "week": "Woche 1 . 6.-12. Mai 2026",
      "goal": "Tech-Stack live, Domain steht, Pilot-TN angefragt.",
      "hours": 5,
      "tasks": [
        {
          "id": 1,
          "title": "ThriveCart-Lifetime-Lizenz kaufen",
          "critical": true,
          "time": "30 Min",
          "hours": 0.5,
          "precondition": "Keine",
          "aufgabe": "ThriveCart.com → Lifetime-Plan kaufen (~690 EUR einmalig)",
          "output": "ThriveCart-Account aktiv"
        }
      ]
    }
  ]
}
```

## Edge Cases

- **Keine Vorbedingung:** Setze `"precondition": "Keine"` (immer als String, nie null)
- **Kritisch fehlt:** Default `false`
- **Time ist "0":** Hours = 0 (z.B. automatische/wartende Tasks)
- **H2 ohne Phase-Total am Ende:** Hours aus Summe der Task-Hours berechnen
- **Multi-Line-Aufgabe:** Listen mit `  - ` als Sub-Punkte zu einem String mit ", " gejoint

## Failure Modes

| Was schiefgeht | Reaktion |
|---|---|
| Roadmap hat keine H2 mit "Phase" | STOP. User fragen, ob Roadmap angepasst wird. |
| Task hat keinen "Aufgabe"-Bullet | Skippen + warnen, NICHT abbrechen |
| Time-String nicht parsebar | Hours = 0, time-string trotzdem anzeigen |
| Keine Roadmap-Datei im Workspace | STOP. User: "Wo liegt die Roadmap?" |
