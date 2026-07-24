# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Users

Home vegetable gardeners managing one or more garden plots (*orti*), who want precise, low-effort tracking of what they've planted and when it needs attention. They log real garden events (sowing, watering, harvesting, pruning, grafting) and expect the app to keep the schedule realistic as weather changes.

## Product Purpose

Garden Calendar helps gardeners manage vegetable gardens with precision: track every plant across multiple plots, follow a smart activity calendar, and automatically adjust irrigation when rain is on the way. Success is a gardener trusting the calendar enough to act on it without double-checking the weather themselves.

## Positioning

Species-based smart scheduling: adding a plant from the built-in species catalog generates a full activity schedule (irrigation, fertilization, harvest, etc.) using scientifically-informed timing offsets and recurrence intervals per species, which the gardener can override per plant. Combined with rain-aware auto-rescheduling of irrigation from live 16-day forecasts, this is the mechanism a generic plant-tracking app cannot truthfully copy.

## Operating Context

- Multiple garden plots (*orti*), each with GPS coordinates for weather lookups.
- Interactive monthly calendar (Calendar + Agenda views) with color-coded activity dots (sowing/transplant, harvest, irrigation, treatment/fertilization, pruning/weeding, reminder).
- Quick Journal: 3-step flow (plant → action → date/note) to log real-world events against the schedule.
- Filters by garden, activity type, individual plant.
- Rain badges (cloud icon + mm) shown directly on calendar days when irrigation is auto-adjusted.

## Capabilities and Constraints

- iOS 17+, iPhone, optimized for all screen sizes.
- SwiftUI, Swift 5.9.
- Backend/Auth: Supabase (free email registration required to use the app).
- Weather: Open-Meteo 16-day precipitation forecast, no API key.
- No analytics or tracking SDKs.

## Brand Commitments

- Name: "Garden Calendar."
- Tagline: "The app for the wise gardener."
- No other locked visual assets confirmed at this time.

## Evidence on Hand

- README.md documents full current feature set (multi-plot tracking, plant tracking with growth progress, smart calendar, rain-aware irrigation, suggested activities from species catalog, journal, filters).
- App is live on the App Store (v1.6, per recent commit history) — icon/screenshots/listing exist but were not reviewed or locked in this session.

## Product Principles

1. The calendar must stay trustworthy — auto-adjustments (e.g. rain rescheduling) need to be visible and explainable, not silent.
2. Precision over generic advice: species-specific timing beats one-size-fits-all gardening tips.
3. Logging real events should be fast (Quick Journal is 3 steps) — friction here directly reduces data quality the schedule depends on.
4. Multi-plot support is a first-class concept, not an afterthought bolted onto a single-garden model.

## Accessibility & Inclusion

No product-specific requirement established beyond standard iOS accessibility (Dynamic Type, VoiceOver).
