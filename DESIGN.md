---
name: Garden Calendar
description: The app for the wise gardener.
colors:
  forest-green:
    light: "#2E8C47"
    dark: "#3DB369"
  amber-accent: "#FFC208"
  activity-green: "#2E9E4C"
  activity-orange: "#FF8C26"
  activity-blue: "#1F82D6"
  activity-red: "#D12E2E"
  activity-gray: "#8C8C94"
  activity-purple: "#8C4DCC"
  rain-blue: "#3378BA"
  cta-forest:
    light: "#2E3D2E"
    dark: "#3A6E45"
  card-bg:
    light: "#FFFFFF"
    dark: "#1E211A"
  card-secondary-warm:
    light: "#EDE8DC"
    dark: "#22251C"
  background-cream:
    light: "#F8F2E8"
    dark: "#1A1C16"
  text-primary:
    light: "#1A3A1A"
    dark: "#C7E0AF"
  text-secondary:
    light: "#47512E"
    dark: "#8FA870"
typography:
  display:
    fontFamily: "Lora-Bold, Georgia, serif"
    fontSize: "18-28pt"
    fontWeight: 700
  body:
    fontFamily: "DMSans-Regular, -apple-system, sans-serif"
    fontSize: "12-15pt"
    fontWeight: 400
  body-medium:
    fontFamily: "DMSans-Medium, -apple-system, sans-serif"
    fontWeight: 500
  body-semibold:
    fontFamily: "DMSans-SemiBold, -apple-system, sans-serif"
    fontWeight: 600
rounded:
  input: "12pt"
  card: "16pt"
  card-lg: "20pt"
  cta-pill: "28pt"
spacing:
  sm: "8pt"
  md: "14pt"
  lg: "20pt"
components:
  button-primary:
    backgroundColor: "{colors.forest-green}"
    textColor: "#FFFFFF"
    rounded: "{rounded.cta-pill}"
    padding: "14pt vertical, full width"
  button-primary-disabled:
    backgroundColor: "{colors.forest-green}"
    textColor: "#FFFFFF"
    rounded: "{rounded.cta-pill}"
  input-field:
    backgroundColor: "{colors.card-bg}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.input}"
  card:
    backgroundColor: "{colors.card-bg}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.card}"
---

# Design System: Garden Calendar

## Overview

**Creative North Star: "The Garden Journal"**

Garden Calendar reads like a well-kept field notebook, not a productivity dashboard. Warm cream paper stands in for `systemBackground`, deep botanical greens and a single amber accent carry all meaning, and Lora's serif weight gives section headers the feel of handwritten journal titles above the plain, legible DM Sans body copy that does the actual reporting. Nothing here strains for attention: the palette is desaturated and earthy, corners are soft, shadows are nearly imperceptible. The one place the system raises its voice is the six-color activity-dot vocabulary on the calendar — that rainbow is functional signage, not decoration, and it is the only place saturated color is allowed to run loose.

Dark Mode is not an inverted afterthought: every adaptive token (`AppTheme.adaptive`) was hand-tuned with its own dark RGB triple — dark olive backgrounds, light sage text — rather than a single hue with opacity flipped.

**Key Characteristics:**
- Warm, paper-toned neutrals; no pure white/black surfaces in either appearance mode.
- Serif display type reserved for section titles only; body text never leaves DM Sans.
- Near-flat elevation — shadows separate, they don't light.
- A tightly scoped six-color activity system carries all the palette's saturation.
- Pill-shaped primary CTA (28pt radius) as the one confident, high-commitment shape in an otherwise soft system.

## Colors

Botanical and desaturated at rest; saturated only in the activity-color system, which is fixed (not theme-adaptive) because its colors are read as calendar-day signage, not text-on-background.

### Primary
- **Forest Green** (`#2E8C47` light / `#3DB369` dark): CTA fills, links, active/selected states. The system's only recurring interactive color.

### Secondary
- **Amber Accent** (`#FFC208`, fixed, non-adaptive): sparing highlight/star accent (e.g. wishlist), not used for primary actions.

### Neutral
- **Warm Cream** (`#F8F2E8` light / dark olive `#1A1C16` dark): main app background — the "paper."
- **Card White** (`#FFFFFF` light / `#1E211A` dark): card and input surfaces, one step lighter (light mode) or one step lighter-than-background (dark mode) than the page.
- **Card Secondary Warm** (`#EDE8DC` light / `#22251C` dark): calendar grid / segmented-control background, sits between page and card.
- **Deep Botanical Green** (text-primary, `#1A3A1A` light / light sage `#C7E0AF` dark): primary text, tuned for ~10-11:1 contrast against the cream/olive background.
- **Dark Olive** (text-secondary, `#47512E` light / medium sage `#8FA870` dark): secondary/caption text, ~5.8-7.5:1 contrast.

### Activity Color System (fixed, non-adaptive)
Six colors, each with a single fixed meaning, applied as calendar dots, badges, and category chips — never reused as generic decoration:
- **Activity Green** (`#2E9E4C`): sowing / transplanting.
- **Activity Orange** (`#FF8C26`): harvesting.
- **Activity Blue** (`#1F82D6`): irrigation.
- **Activity Red** (`#D12E2E`): treatment / fertilization / emergency.
- **Activity Gray** (`#8C8C94`): pruning / weeding / completed / neutral.
- **Activity Purple** (`#8C4DCC`): reminders / personal notes.
- **Rain Blue** (`#3378BA`): weather/rain badges specifically — distinct from Activity Blue's irrigation meaning.

### Named Rules
**The Signage Rule.** Activity colors are fixed across light and dark mode and never carry a second meaning. If a new activity category is added, it maps to one of the existing six — the vocabulary does not grow.

## Typography

**Display Font:** Lora (Bold) — `Lora-Bold`
**Body Font:** DM Sans — `DMSans-Regular` / `DMSans-Medium` / `DMSans-SemiBold`

**Character:** A journal masthead (serif, bold, slightly formal) over reporter's-notebook body copy (humanist sans, plain, highly legible at small sizes). The two never blend on the same line.

### Hierarchy
- **Display** (Lora-Bold, 22-28pt): screen and sheet titles — Login, Sign Up, garden/plant detail headers, article titles.
- **Title** (Lora-Bold, 18pt): sub-section titles within a sheet (e.g. Diagnosi).
- **Body** (DMSans-Regular, 14-15pt): primary reading text, form field values, list rows.
- **Body Medium/Semibold** (DMSans-Medium/SemiBold, 12-15pt): labels, buttons, active tab state, emphasis inline with body text.
- **Label** (DMSans, 10-12pt): chip text, calendar day badges, meta captions.

### Named Rules
**The One Serif Rule.** Lora appears only on screen/section titles. Every other piece of type — labels, buttons, body, captions — is DM Sans. No third typeface.

## Layout

Single-column, sheet- and card-based composition typical of iOS forms and detail screens: a scrolling stack of cards over the cream background, sheets presented for focused sub-tasks (add plant, journal entry, edit interval). Density is comfortable, not compact — cards carry generous internal padding (~14-20pt) and stand clearly apart from the page background via the card/background color step rather than heavy borders.

## Elevation & Depth

Near-flat, paper-like. Shadows exist only as the faintest separation cue (`opacity 0.03-0.04, radius 4, y-offset 1-2`) — barely perceptible, never a lighting effect. Depth between page and surface is communicated primarily through the warm-cream-vs-white (or olive-vs-lighter-olive) color step, with the whisper shadow as a secondary reinforcement. Inputs additionally use a 1pt hairline stroke (`cardSecondaryWarm`) instead of shadow to read as a distinct field.

### Shadow Vocabulary
- **Card whisper** (`shadow: black @ 0.03-0.04 opacity, radius 4, y: 1-2`): the only shadow in the system; used on list rows, detail cards, plant cards.

### Named Rules
**The Whisper Shadow Rule.** No shadow in this system exceeds 0.04 opacity or 4pt radius. If a new component needs more visual separation than that, reach for a color-step or hairline stroke first, not a heavier shadow.

## Shapes

Soft and unhurried: every rectangle is rounded, never sharp. Standard cards use 16pt corner radius, larger feature cards (plant photo header, hero cards) use 20pt, and input fields use a tighter 12pt. The one shape that breaks the "soft" pattern deliberately is the primary CTA button, clipped to a full 28pt pill — the system's single most confident, high-commitment silhouette.

## Components

Soft and unhurried throughout, with the primary CTA as the one firmer, more assertive shape in the system.

### Buttons
- **Shape:** Primary CTA is a full pill (28pt radius, effectively height/2); secondary/link buttons are plain text, no container.
- **Primary:** Full-width, `Forest Green` fill, white text, semibold weight, 14pt vertical padding. Disabled state keeps the same fill (no color change observed) with the disabled modifier handling interaction only.
- **Secondary / Ghost:** Plain `DMSans(14)` text link, colored `Forest Green` (affirmative actions like "sign up") or `textSecondary` (lower-emphasis actions like "forgot password") — no border, no background.

### Cards / Containers
- **Corner Style:** 16pt (standard), 20pt (feature/hero cards).
- **Background:** `cardBackground` (white / dark olive-green).
- **Shadow Strategy:** whisper shadow only — see Elevation & Depth.
- **Border:** none on cards; 1pt hairline (`cardSecondaryWarm`) on input fields only.
- **Internal Padding:** comfortable, roughly 14-20pt.

### Inputs / Fields
- **Style:** `cardBackground` fill, 12pt corner radius, 1pt hairline stroke in `cardSecondaryWarm`, standard system padding.
- **Focus:** no custom focus treatment observed beyond system default (Secure/TextField default behavior).

### Activity Dots & Badges (signature component)
Small fixed-color circles/badges on the calendar grid and agenda rows, each colored per the Activity Color System above, plus a distinct `rainBlue` cloud badge (icon + mm) for weather-driven reschedules. This dot vocabulary is the app's most distinctive, information-dense visual element and the only place the palette runs to six simultaneous hues.

## Do's and Don'ts

### Do:
- **Do** keep Lora restricted to titles (18-28pt); everything else is DM Sans.
- **Do** keep shadows at or below 0.04 opacity, 4pt radius — reach for a color step or hairline stroke before a heavier shadow.
- **Do** treat the six activity colors as fixed signage — same hue in light and dark mode, one meaning each.
- **Do** use the full pill shape (28pt radius) only for the single primary CTA per screen.
- **Do** tune dark-mode colors by hand per token (as `AppTheme.adaptive` does) rather than deriving them by inverting or dimming the light value.

### Don't:
- **Don't** introduce a second display/serif typeface or use Lora for body copy.
- **Don't** give cards heavy shadows, hard borders, or pure white/black surfaces — the system is warm-neutral paper, not a stark white dashboard.
- **Don't** repurpose an activity color for decoration or a new unrelated meaning; map new categories onto the existing six.
- **Don't** use sharp (0pt) corners anywhere; the softest element in the system is still 12pt.
