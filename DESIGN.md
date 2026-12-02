# Quest Rush — EduWave Dark Neo-Grotesque Design System

## Concept & Visual Direction
Inspired by the **EduWave** dark aesthetic (`media_1795067461132_4c665f86.jpg`): A sleek matte-black canvas paired with high-contrast pastel hero cards (Sage Mint `#9DE3AF` & Warm Peach `#FFA885`), playful rounded typography, and pill-shaped category chips.

```
Territory:   Dark Neo-Grotesque / EduWave
Emotion:     Focused, modern, sleek, energetic, distraction-free
Palette:     Matte black background, dark charcoal cards, Sage Mint & Peach accents
Shapes:      28px generous rounded cards, 18px inner containers, 100px pill buttons
Typography:  Clean, high-weight neo-grotesque sans with crisp letter-spacing
```

## Color System

| Role         | Name           | Hex Value   | Usage                                              |
|--------------|----------------|-------------|----------------------------------------------------|
| Canvas       | Deep Matte     | `#0C0D11`   | Global scaffold background                         |
| Card         | Dark Charcoal  | `#16171D`   | Primary quest & shop cards with line `#22242E`     |
| Elevated     | Charcoal Lift  | `#1E2028`   | Sub-containers & chip backgrounds                  |
| Sage Mint    | EduWave Sage   | `#9DE3AF`   | Stage Boss Hero card background, success states    |
| Warm Peach   | EduWave Peach  | `#FFA885`   | Active category pills, Crit markers, primary CTAs  |
| Ink (Light)  | Pure White     | `#FFFFFF`   | Primary headlines, titles on dark surfaces         |
| Ink (Dark)   | Onyx Dark      | `#0C0D11`   | Text on Sage Mint / Peach cards                    |
| Muted        | Slate Ash      | `#858899`   | Subtitles, timestamps, auxiliary labels            |
| Gold         | Amber Sun      | `#FFC043`   | Gold coins, loot rewards, shop currency            |
| Danger       | Coral Rose     | `#FF5C5C`   | Urgency warnings, expired quest penalties          |

## Key Architectural Fixes & Upgrades

1. **Bug Title & Header Overflow**:
   - Resolved the `RenderFlex` overflow / title truncation bug by giving the top app bar a dedicated, single-line clean layout.
   - Removed the unnecessary notification bell to declutter the header and give breathing space.
   - Header shows: `Hello, Tasya`, Hero status level, Gold counter pill, and avatar circle.

2. **EduWave Sage Mint Hero Card (`BossCard`)**:
   - Replaced generic card with a vibrant **Sage Mint (`#9DE3AF`)** hero card.
   - Displays boss level, name, HP meter, and an iconic black pill CTA bar (`Boss Battle Active ▶`).

3. **Pill Category Chips with Count Badges**:
   - Active: Peach pill `#FFA885` with dark text and white count badge (`Semua 3`).
   - Inactive: Dark charcoal `#16171D` with white text and muted count badge (`Easy 1`).

4. **Quest Cards**:
   - Dark cards (`#16171D`) with rounded 28px corners, category tag, deadline timer, and circular action button (`→`).

5. **Floating Navigation Dock**:
   - Dark pill dock (`#16171D`) floating above the bottom edge with sage active highlights and unread badges.
