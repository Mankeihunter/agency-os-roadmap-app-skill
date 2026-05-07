# Resource-Mapping . Heuristik

> Wie pro Task die relevanten Workspace-Dateien + externen Tools gefunden werden.

## Schritt 1 . Workspace-File-Inventory

Beim Skill-Start: durchsuche das Workspace-Verzeichnis nach:

```
*.md
*.docx
*.pptx
*.html
*.pdf
```

In allen Unterordnern. Resultat: Liste aller verfügbaren Dateien mit relativen Pfaden vom Workspace-Root.

## Schritt 2 . Tasks zu Files matchen

Pro Task: kombiniere `title` + `aufgabe` + `output` zu einem Such-Text. Suche in den Filenames nach Treffern.

### Match-Regeln (in Reihenfolge der Stärke)

1. **Direkte Filename-Erwähnung in `aufgabe`** (stärkster Match)
   - z.B. Aufgabe enthält "aus content/linkedin-optimization-guide.md übernehmen" → `linkedin-optimization-guide.md` ist 100%-Match

2. **Keyword-Map nach Task-Topic**

   | Task-Topic-Keywords | Mögliche Files |
   |---|---|
   | "Quentn", "Tag", "Webhook" | `funnel/quentn-implementation-guide.md` + `.docx` |
   | "Sales-Page", "Landing-Page", "HTML" | `funnel/landing-page.html`, `funnel/sales-page-copy.md` |
   | "Audit-Tool" | `funnel/audit-tool.html`, `funnel/audit-tool-spec.md` |
   | "Email-Sequenz", "Welcome", "Sales", "Cart" | `funnel/email-sequences.md` |
   | "ThriveCart", "Pricing", "Tier", "3 Produkte" | `offer/offer.md`, `offer/offer.docx` |
   | "ICA", "Avatar", "Stefan", "Pilot-TN" | `ica/ica.md` |
   | "LinkedIn", "Profil", "Bio", "Banner" | `content/linkedin-optimization-guide.md` |
   | "Whitepaper", "PDF" | `content/whitepaper-*.md` + `.docx` |
   | "Video", "Awareness", "Testimonial" | `content/tier_*_video_scripts.md`, `meta-lead-ads/stage-*.md` |
   | "Image", "Carousel", "Nano Banana" | `content/tier_*_image_posts.md`, `meta-lead-ads/stage-3-*.md` |
   | "Pixel", "CAPI", "Stage", "Custom Audience", "PLAI" | `meta-lead-ads/meta-setup-guide.md` |
   | "Konsens", "Pilot-TN-Anfrage" | `assets/pilot-tn-konsens-formular.md` |
   | "Facebook-Page", "Page-Setup", "Cover-Image" | `assets/facebook-page-spec.md` |
   | "Brand DNA", "Origin", "Curriculum" | `brand-dna/brand-dna.md` |
   | "Voice", "Tagline" | `voice-profile.md` |
   | "Funnel-Strategy", "KPI", "Test-Plan" | `funnel/funnel-strategy.md` |
   | "Performance-Review", "Iterations", "V2" | `funnel-output.md`, `meta-lead-output.md` |

3. **Externe Tools aus Aufgabe-Text**

   | Tool-Erwähnung | URL |
   |---|---|
   | "ThriveCart" | `https://thrivecart.com` |
   | "Quentn" | `https://quentn.com` |
   | "Calendly" | `https://calendly.com` |
   | "Book Like a Boss" / "BLAB" | `https://www.booklikeaboss.com` |
   | "Tally" | `https://tally.so` |
   | "Netlify" | `https://netlify.com` |
   | "Plausible" | `https://plausible.io` |
   | "Meta Business" | `https://business.facebook.com` |
   | "Meta Ads Manager" / "PLAI" | `https://business.facebook.com/adsmanager` |
   | "Events Manager" / "Pixel" | `https://business.facebook.com/events_manager` |
   | "Audiences" | `https://business.facebook.com/adsmanager/audiences` |
   | "Descript" | `https://descript.com` |
   | "Gemini" / "Nano Banana" | `https://gemini.google.com` |
   | "Freepik" | `https://freepik.com/ai` |
   | "Canva" | `https://canva.com` |
   | "Skool" | `https://skool.com` |
   | "Zoom" | `https://zoom.us` |
   | "DENIC" / "Domain" | `https://www.denic.de` |

## Schritt 3 . Output-Format

Pro Task: Array von Resource-Objekten

```json
[
  { "name": "Quentn-Implementation-Guide", "path": "funnel/quentn-implementation-guide.md", "type": "md" },
  { "name": "Quentn-Guide (DOCX)", "path": "funnel/quentn-implementation-guide.docx", "type": "docx" },
  { "name": "Quentn.com", "path": "https://quentn.com", "type": "external" }
]
```

### Type-Detection

| File-Endung / Pattern | Type |
|---|---|
| `.md` | `md` |
| `.docx` | `docx` |
| `.pptx` | `pptx` |
| `.html` | `html` |
| `.pdf` | `pdf` |
| `https://` oder `http://` | `external` |

## Limits

- Pro Task: max **6 Resources** (sonst UI überfüllt). Sortierung: interne zuerst, dann externe.
- Bei zu vielen Matches: **stärksten N nehmen** (direkte Filename-Erwähnung > Keyword-Match > generischer Match)
- Wenn 0 Matches: leeres Array, kein Fehler

## Anti-Patterns

- **Resource auf nicht-existierende Datei verlinken** → erst File-Existenz prüfen, dann verlinken
- **Externes Tool verlinken, das nirgends im Aufgabe-Text steht** → keine Suche nach allen 50 möglichen Tools, nur die explizit genannten
- **Generic Resources wie "context.md" auf jeden Task hängen** → Resources müssen *spezifisch* zum Task sein
