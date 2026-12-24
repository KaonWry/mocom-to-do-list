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
Motion:      280ms strong ease-out entrances, 130ms press feedback, eased bars, idle float,
             icon pop + button nudge + haptic tap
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
- Clean sky gradient + clay meadow (`assets/images/arena_bg_clean.jpg`) with separate sprites:
  hero (`hero_idle.png` / `hero_attack.png` / `hero_hurt.png`) and the current boss
  (`boss_*.png` idle, `boss_*_hurt.png` hurt).
- On a quest hit the hero lunges/attacks and the boss switches to its hurt pose for 700ms.
  The hero switches to the hurt pose while any quest is overdue.
- Stage pill: `Stage N: <stage>` + countdown, boss-HP stage bar, boss portrait; Inventory button
  with owned-item badge; butter yellow `Hits: N` combo pill.
- HUD: hero LP pill, boss speech bubble (changes with HP), `2x <Weakness> Hit` badge,
  boss HP pill and gold multiplier badge (`x1.0 / x1.5 / x2.0`).
- Stat strip: LP, ATK, Bonus %.
- White quest board: `Active Quests` + count, Crit Roulette pill (`Crit 2/2 Roll`), `+ Add` pill,
  staggered quest cards with ring check button, difficulty chip, weakness/crit tags, clock, delete.
- Floating dock: Upgrade, Battle (active), Sage AI with the selected Sage avatar.

### 2. Hero Upgrade Hub (`lib/screens/shop_tab.dart`)
- Full-bleed clay island (`assets/images/hub_bg.jpg`) with slow ambient drift.
- Resource pill: gold ticker, gems, hero level. Right utility rail: Settings, Inventory,
  Achievements, Monster Dex, Shop.
- Weapon-only upgrade dock (`Oakwood Blade`, `+5 DMG`, cost, Level Up) and notched center Battle
  button with active-quest badge. LP/armor upgrades were removed.
- Sheets: Adventurer Shop (weapon upgrade; Rage Potion, Wisdom Elixir, Meteor Scroll go to
  Inventory), Inventory (use owned potions/scrolls during battle, with Shop shortcut) and
  Monster Dex.

### 3. Sage AI Advisor (`lib/screens/sage_tab.dart`)
- Five selectable Sage avatars (Tactical Owl, Time Keeper, Ember Guide, Mystic Orb, Lore Keeper).
  The choice is saved and shown on the Sage tab, in the chat sheet, and on the Arena dock.
- 2x2 pastel recommendation cards with mascots: Quick Wins (sort easy first), Urgent Boss
  (sort by deadline), Weakness Hit (toggle 2x rule), Sage Guide (FAQ tip).
- Typewriter reply bubble (tap to open full chat sheet), pill input wired to OpenRouter
  (fallback Gemini) via `AiService`, `Apply Smart Quest Order` CTA with confirmation state.
- Sage is limited to quests, priorities, deadlines, and game status. The system prompt and a
  local injection check refuse off-topic requests and prompt-injection attempts.

### 4. Supporting surfaces
- Achievements history (`lib/screens/history_tab.dart`) and App Blocker settings
  (`lib/screens/app_blocker_screen.dart`) use the same light system.
- Dialogs (add quest, confirm attack, boss defeated, punishment, ransom app picker, Sphinx gate,
  Sage chat) use white 24px cards with pastel accents.
- Native Android Sphinx lock overlay (`LockOverlayController.kt`) uses the same light palette:
  warm cream background, white card, lavender Sphinx badge, periwinkle primary action, mint
  correct state and coral error state.

## Game Rules

- Boss weakness: quests matching the current boss weakness deal **2x DMG** (toggle in Sage).
- Crit Roulette keeps 2 rolls per boss, 1.5x crit. Rage 2x and Wisdom 2x are one-use buffs.
- Inventory: Rage Potion, Wisdom Elixir and Meteor Scroll are bought in the Shop and used from
  the Inventory sheet (Hub rail or Arena header) during battle.
- Missing a deadline still resets boss HP, locks ransom apps, and keeps overdue quests undeletable.
- Local notifications: Android posts a reminder 10 minutes before the nearest quest deadline and
  another when it expires. `POST_NOTIFICATIONS` is requested at startup on Android 13+.

## Motion Rules (`lib/theme/animations.dart`)

- Entrances: fade + slide 16px, 280ms, strong ease-out, 45ms stagger per card.
- Press feedback: scale 0.95, 130ms ease-out, light haptic; disabled controls stay static.
- `AnimatedCTA`: primary buttons with press bounce, icon tilt, optional breathing glow, loading.
- `AnimatedIconButton`: circular icon buttons with badge and bounce trigger.
- `IconPop`: icons pop and tilt when a count or state changes.
- Ambient loops (diorama drift, mascot float, pulse dots) pause for reduced motion and tests.
- Combat: floating damage pill rises 44px and fades in 850ms; arena wiggles 320ms; HP bars tween; sprites swap poses.
- Numbers use tabular figures via `kTabularFigures`.

## Assets

- `assets/images/arena_bg_clean.jpg` — clean clay diorama (no characters), AI-generated.
- `assets/images/hero_idle.png`, `hero_attack.png`, `hero_hurt.png` — AI-generated clay hero
  poses, cut out to transparent PNG on a 420px canvas.
- `assets/images/boss_<name>.png` + `boss_<name>_hurt.png` for slime, golem, knight, dragon,
  and wisp — AI-generated clay monsters with idle and hurt poses.
- `assets/images/hub_bg.jpg` — extracted from the reference HTML.
- `assets/images/mascot_owl.png`, `mascot_hourglass.png`, `mascot_flame.png`, `mascot_orb.png`,
  `mascot_scroll.png` — Sage avatars from the reference art.
- `assets/fonts/` — Nunito (600/700/800), Spline Sans Mono (600), Material Symbols Rounded.
