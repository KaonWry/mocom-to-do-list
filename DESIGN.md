# ChronoQuest — Pastel Diorama Design System

Rebuilt 1:1 from the three Stitch reference screens in
`stitch_chronoquest_gamified_to_do/` (Battle Arena, Hero Upgrade Hub, Sage AI Advisor).

## Concept & Visual Direction

A soft clay-toy RPG world on warm paper-like surfaces. The diorama art does the world-building;
the UI floats above it as white pills, pastel tinted cards and periwinkle actions.

```
Territory:   Pastel Diorama / Soft Clay RPG
Emotion:     Calm, playful, focused, tactile
Palette:     Sky blue -> warm cream canvas, white surfaces, periwinkle actions
Shapes:      18px cards, 24-28px sheets, 999px pills
Typography:  Nunito (600/700/800) + Spline Sans Mono (600) for timers and numbers
Icons:       Material Symbols Rounded (filled + outlined instances)
Motion:      280ms strong ease-out entrances, 130ms press feedback, eased bars, idle float
```

## Color System (`lib/theme/app_theme.dart`)

| Role | Name | Hex | Usage |
|---|---|---|---|
| Sky | Sky Blue | `#C8D9E6` | Arena sky, owl badge border |
| Canvas | Warm Cream | `#F5F2EB` | Scaffold background |
| Board | Quest Board | `#F7F5F0` | Quest board, Sage canvas, sheets |
| Divider | Divider Cream | `#EFECE6` | Stat strip, rails, progress track |
| Action | Periwinkle | `#7B88C9` | Chips, tracks |
| Primary | Light Primary | `#4B5895` | CTAs, active dock button, links |
| Primary container | Periwinkle Tint | `#DDE1FF` | Sage dock button, achievement tiles |
| Secondary | Sage Teal | `#30685A` | Success, ready states |
| Secondary container | Sage Mint | `#B2EBDA` | Upgrade dock button |
| Teal | Sage Teal | `#7BB3A3` | Easy ring, stage progress, weak hit |
| Gold | Coin Gold | `#F2B84B` | Coins, crit, multipliers |
| Gold container | Multiplier Gold | `#F6D365` | Multiplier badge |
| Butter | Butter Yellow | `#FCE99F` | Hits pill, Upgrade dock CTA |
| Coral | Coral Heart | `#F27979` | Hard ring, boss HP, danger dots |
| LP | Hero LP | `#76C893` | Hero LP bars |
| HP tint | Hard Tint | `#FAD2CF` | Hard chips, Sage Guide card |
| Sky tint | Sky Tint | `#D4EEFC` | Easy chips, Quick Wins card, weakness badge |
| Text | Slate Text | `#4A5568` | Primary ink on light surfaces |
| Muted ink | On Surface Variant | `#5D6B7D` | Secondary labels |
| Outline | Muted Gray | `#8A99AD` | Timestamps, disabled icons |

## Screens

### 1. Battle Arena (`lib/screens/arena_tab.dart`)
- Sky gradient canvas with the clay diorama anchored to the bottom edge (`assets/images/arena_bg.jpg`).
- Floating stage pill: `Stage N: <stage>` + live mono countdown, boss-HP stage bar, boss portrait.
- Butter yellow `Hits: N` combo pill (quests finished today).
- HUD: hero LP pill, boss speech bubble (changes with HP), `2x <Weakness> Hit` badge,
  boss HP pill and gold multiplier badge (`x1.0 / x1.5 / x2.0`).
- Stat strip: LP, ATK, Bonus %.
- White quest board: `Active Quests` + count, Crit Roulette pill (`Crit 2/2 Roll`), `+ Add` pill,
  staggered quest cards with ring check button, difficulty chip, weakness/crit tags, clock, delete.
- Floating dock: Upgrade, Battle (active), Sage AI (red dot).

### 2. Hero Upgrade Hub (`lib/screens/shop_tab.dart`)
- Full-bleed clay island (`assets/images/hub_bg.jpg`) with slow ambient drift.
- Resource pill: gold ticker, LP, gems, hero level. Right utility rail: Settings, Inventory,
  Achievements, Monster Dex, Shop.
- Weapon / Armor category buttons + upgrade dock (`Oakwood Blade`, `Mossweave Tunic`, cost, Level Up)
  and notched center Battle button with active-quest badge.
- Sheets: Adventurer Shop (weapon, Rage Potion, Wisdom Elixir, Meteor Scroll) and Monster Dex.

### 3. Sage AI Advisor (`lib/screens/sage_tab.dart`)
- Owl mode badges (Tactical / Speed / Lore), 2x2 pastel recommendation cards with mascots:
  Quick Wins (sort easy first), Urgent Boss (sort by deadline), Weakness Hit (toggle 2x rule,
  persisted in the run), Sage Guide (FAQ tip).
- Typewriter reply bubble (tap to open full chat sheet), pill input wired to Gemini via `AiService`,
  `Apply Smart Quest Order` CTA with confirmation state.

### 4. Supporting surfaces
- Achievements history (`lib/screens/history_tab.dart`) and App Blocker settings
  (`lib/screens/app_blocker_screen.dart`) restyled to the same light system; behavior unchanged.
- Dialogs (add quest, confirm attack, boss defeated, punishment, ransom app picker, Sphinx gate,
  Sage chat) restyled to white 24px cards with pastel accents.

## Game Rules Added Alongside the Redesign

- Boss weakness: quests matching the current boss weakness deal **2x DMG** (toggle in Sage).
- Armor upgrades add `+15 max LP` per level; gems are earned from quests (+15) and boss defeats (+50).
- Crit Roulette keeps 2 rolls per boss, 1.5x crit; Rage 2x and Wisdom 2x stay one-use.
- Missing a deadline still resets boss HP, locks ransom apps, and keeps overdue quests undeletable.

## Motion Rules (`lib/theme/animations.dart`)

- Entrances: fade + slide 16px, 280ms, strong ease-out, 45ms stagger per card.
- Press feedback: scale 0.95, 130ms ease-out; disabled controls stay static.
- Ambient loops (diorama drift, mascot float, pulse dots) pause for reduced motion and tests.
- Combat: floating damage pill rises 44px and fades in 850ms; arena wiggles 320ms; HP bars tween 280ms.
- Numbers use tabular figures via `kTabularFigures`.

## Assets

- `assets/images/arena_bg.jpg`, `hub_bg.jpg` — extracted from the reference HTML.
- `assets/images/mascot_owl.png`, `mascot_hourglass.png`, `mascot_flame.png`, `mascot_orb.png`,
  `mascot_scroll.png` — reference Sage art.
- `assets/images/boss_slime.jpg`, `boss_golem.jpg`, `boss_knight.jpg`, `boss_dragon.jpg`,
  `boss_wisp.jpg` — AI-generated clay boss portraits (same palette/style).
- `assets/fonts/` — Nunito (600/700/800), Spline Sans Mono (600), Material Symbols Rounded.
