---
target: Calendar main view (CalendarView.swift)
total_score: 20
max_score: 40
na_heuristics: 
p0_count: 2
p1_count: 2
timestamp: 2026-07-24T20-06-48Z
slug: gardencalendar-views-calendario-calendarview-swift
---
Method: dual-agent (A: a2732b948934965d5 · B: ae25085eebe5c1233)

## Design Health Score

| # | Heuristic | Score | Key Issue |
|---|-----------|-------|-----------|
| 1 | Visibility of System Status | 2 | Rain reschedule silent, only 4s toast, no persistent trace |
| 2 | Match System / Real World | 2 | `it_IT` locale hardcoded L604/L623, ignores `lang` used elsewhere in file |
| 3 | User Control and Freedom | 2 | No undo on reschedule; `try?` swallows write errors, no rollback |
| 4 | Consistency and Standards | 1 | Two divergent activity-color systems (`Attivita.colorValue` vs `AppTheme`); two row styles for same model |
| 5 | Error Prevention | 2 | No confirm before silent rain reschedule |
| 6 | Recognition Rather Than Recall | 3 | Filter chips self-label, legend present |
| 7 | Flexibility and Efficiency | 2 | No batch actions, single swipe workflow only |
| 8 | Aesthetic and Minimalist Design | 3 | Day-cell density well controlled |
| 9 | Error Recovery | 1 | Silent `try?` failures at 8+ call sites, no rollback/toast |
| 10 | Help and Documentation | 2 | No explanation of rain-reschedule trigger anywhere in UI |
| **Total** | | **20/40** | **Acceptable** |

## Design Specificity Verdict

**LLM assessment**: Concept genuinely product-specific — rain/frost glyphs baked into day cells, `applyRainRescheduling` domain logic (per-orto weather lookup, skip indoor gardens), six-color gardening-action taxonomy, cascading orto→pianta filters. No generic calendar app has this. Execution undercuts it: color system and row styling fork into two incompatible versions of themselves, so a careful user notices the seams.

**Deterministic scan**: `detect.mjs` returned `[]` — not a clean bill, a parser miss. Tool's regex rules target CSS-shaped tokens (`font-size: Npx`, hex colors, Tailwind classes); SwiftUI has none of that syntax, so every rule silently fails to match. Treat as **scan unavailable**, not "clean."

Grep substitute found real evidence:
- 0 hardcoded color literals, but 2 raw `.white`/`.primary` mixed with AppTheme tokens (L299, L414).
- 7 `.font(.system(size:))` calls bypassing the Lora/DM Sans system (sizes 6,6,7,9,9,9,48) — three below normal legibility floor.
- 0 `.accessibilityLabel(`, 0 `.accessibilityHint(`, 0 `.dynamicTypeSize(` in the whole file.
- 2 off-scale corner radii: L95 `cornerRadius: 11`, L226 `cornerRadius: 8` (system scale is 12/16/20/28).
- 0 `.shadow(` calls — no whisper-shadow violations because no shadow used at all.

**Visual overlays**: not applicable. Native iOS SwiftUI, no simulator screenshot tool, no dev-server URL. No injection attempted, no fallback signal to report beyond the above.

## Overall Impression

Domain logic is the real product; visual/interaction layer hasn't caught up to its own design system. Two P0s: the legend lies about dot colors, and the locale hardcode breaks the app's own language switching. Biggest opportunity: unify `Attivita.colorValue` with `AppTheme.colorForActivity` — one fix cleans the most visible inconsistency in the whole screen.

## What's Working

- **Day-cell density** (`CalendarView.swift:392-464`): today marker, ≤3 dots + overflow, weather glyphs, all inside a fixed 52pt cell without crowding.
- **`applyRainRescheduling`** (`CalendarView.swift:628-687`): per-orto weather lookup, skips indoor gardens, sequenced fallback — real product intelligence, not decoration.
- **Day-progress capsule** (`DayDetailSheet.swift:54-73`): small positive-reinforcement touch, on-brand `primaryGreen` fill.

## Priority Issues

**[P0] Activity dot color mismatch between legend and grid**
- Why it matters: `Attivita.colorValue` (`Attivita.swift:41-62`) returns raw system colors (`.green/.orange/.blue/.red/.gray/.purple`); the legend and `AppTheme.color(for:)` elsewhere use custom RGB. Legend teaches user one palette, grid shows another — breaks the Signage Rule DESIGN.md commits to.
- Fix: make `Attivita.colorValue` delegate to the existing `AppTheme.colorForActivity(color)` instead of a second color table.
- Suggested command: `/impeccable colorize`

**[P0] Hardcoded `it_IT` locale ignores `lang`**
- Why it matters: `monthYearString` (L623) and `agendaDateHeader` (L604) force Italian month/weekday names regardless of the user's chosen app language, while `DayDetailSheet.swift:199` correctly reads `lang.dayDetail.dateLocale`. English-language users get Italian dates on this one screen.
- Fix: thread the same `lang`-derived locale already used elsewhere in this file into both formatters.
- Suggested command: `/impeccable harden`

**[P1] Silent write failures via `try?`**
- Why it matters: 8+ call sites (`toggleDoneLocally` L575, reschedule/setDone calls L213, 223, 360-362, 451-453, 596, 665, 669) update UI optimistically then swallow errors. Offline or failed writes leave the UI lying about state with no rollback or toast.
- Fix: capture the error, revert the optimistic change, surface via the existing `loadError` banner pattern.
- Suggested command: `/impeccable harden`

**[P1] Two incompatible row styles for the same model**
- Why it matters: `DayActivityRow` (agenda, `DayDetailSheet.swift:386-472`) uses hardcoded `.green`/`.secondary`, no card/shadow; `NaturalistaActivityRow` (day-detail, L288-382) uses full AppTheme card styling. Same `Attivita` data, two visual languages depending on which screen shows it.
- Fix: consolidate to one row component or route `DayActivityRow` through AppTheme.
- Suggested command: `/impeccable polish`

**[P2] Month title breaks the One Serif Rule**
- Why it matters: `monthNavigator` (L337-339) uses plain system `.title2.semibold`; it's the single most prominent heading on the tab, off-brand next to `DayDetailSheet.swift:48`'s `.lora(22)`.
- Fix: swap to `Font.lora(...)`.
- Suggested command: `/impeccable typeset`

**[P2] Zero accessibility modifiers in the file**
- Why it matters: 0 `.accessibilityLabel(`, 0 `.accessibilityHint(`, 0 `.dynamicTypeSize(` anywhere. VoiceOver reads raw fragments ("24", "+2", "10mm") with no semantic grouping; 3 font sizes (6, 6, 7pt) at L428/443/454 don't scale with Dynamic Type and are illegible at any zoom level for users who need it.
- Fix: add `.accessibilityLabel` grouping per day cell ("July 24, 3 activities, rain 10mm"), replace fixed micro-sizes with scalable type or icons.
- Suggested command: `/impeccable audit`

## Persona Red Flags

**Jordan (first-timer)**: Lands on 4 stacked filter menus + a permanent 6-item color legend before seeing a single activity (L232-290, 473-496) — heavy chrome before content, no onboarding on what colors mean. Empty month shows blank grid cells with zero empty-state messaging (Agenda has one at L508-518, Calendar doesn't).

**Sam (accessibility-dependent)**: No `.accessibilityLabel` on the day-cell button (L406-463) at all. Fixed `.system(size: 6/7/9)` micro-type ignores Dynamic Type entirely. Filter chips (L292-308) have ~24pt effective tap height — under the 44pt minimum target.

**Riley (stress tester)**: Day with 5+ activities shows only "+2" with no preview of hidden types without opening Day Detail. `isLoading` is tracked but never gates the UI — no skeleton/spinner anywhere, so rapid filter toggling mid-load can show stale dots. `applyRainRescheduling` awaits network calls sequentially per-orto in a `for` loop (L637-672) — many-garden users get a visibly slow, unindicated toast delay.

## Minor Observations

- Filter menu item order (L253-257) doesn't match the legend's visual order.
- Legend only renders in Calendar mode; Agenda users can't decode dot colors without switching tabs.
- `agendaRescheduleSheet` / `rescheduleSheet` in DayDetailSheet.swift are near-duplicate Form/DatePicker sheets.
- Swipe-back moves a date by exactly one day with no confirmation, while the reschedule sheet requires a full date picker — inconsistent interaction weight for the same conceptual action.
- 2 off-scale corner radii (L95: 11pt, L226: 8pt) vs the system's 12/16/20/28pt scale.

## Questions to Consider

- Rain-reschedule engine is confident enough to move a user's plan unasked — why does the UI treat the resulting toast as disposable after 4 seconds instead of a first-class, revisitable event?
- `AppTheme.colorForActivity` already exists as the canonical map — is `Attivita.colorValue`'s divergent second table an accident or intentional, and if intentional, protecting against what?
- Four independent filter dimensions (garden × type × plant × completed) on one calendar screen — would collapsing plant/garden into one "scope" picker cut decision load without losing capability?
