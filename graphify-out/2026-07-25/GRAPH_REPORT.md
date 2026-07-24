# Graph Report - garden-calendar-ios  (2026-07-24)

## Corpus Check
- 149 files · ~156,742 words
- Verdict: corpus is large enough that graph structure adds value.

## Summary
- 1355 nodes · 1949 edges · 281 communities (133 shown, 148 thin omitted)
- Extraction: 97% EXTRACTED · 3% INFERRED · 0% AMBIGUOUS · INFERRED: 68 edges (avg confidence: 0.8)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `f9f2c7a5`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Orto Data Model
- Community 1
- Day Detail & Activity
- Community 3
- Admin Dashboard Functions
- Core Data Models
- Wiki & Knowledge Pipeline
- Community 7
- Community 9
- Community 10
- Attività CodingKeys
- LLM Plant Care Extraction
- Settings & Theme Mode
- App Entry & Navigation
- Add Plant View
- VSCode Deno Config
- Global Constraints
- Supabase Project Config
- Asset Catalog Metadata
- OrtoListView.swift
- App Store & Apple Sign-In
- App Entry Point
- Supabase Configuration
- Build & Package Config
- Login Auth Flow
- Signup Auth Flow
- Calendar Data Fetch
- Build Script
- Swift Package
- Community 37
- 2026-07-24T20-06-48Z__gardencalendar-views-calendario-calendarview-swift.md
- Community 39
- Community 40
- Community 41
- ThemeMode
- Community 43
- PiantaColtivata
- PlantCatalogService
- SignUpView
- Community 47
- OrtoDetailView
- PhBucket
- Community 50
- Community 51
- WeatherIcon
- Orto
- Community 54
- Community 55
- Coordinator
- PlantEmoji.swift
- .categoryChip
- Community 60
- CodingKeys
- ModificaPiantaSheet
- Community 63
- CodingKeys
- PiantaColtivata
- Community 66
- GardenCalendarWidget.swift
- SuggerimentiSeminaView
- ActivityColorDot
- SignUpView
- Filtri calendario per orto, tipologia e pianta
- Miglioramenti UX vista Calendario
- Product
- Fix pulsante Chiudi in DayDetailSheet
- Fix errore schema cache e decodifica date Supabase
- Community 76
- Community 78
- Community 79
- CodingKeys
- Implementazione icona app Garden Calendar
- MonthlyClimateNormals
- CodingKeys
- GardenCalendarApp
- Community 85
- Concime
- Community 87
- Community 88
- Ripristino badge pioggia in DayDetailView
- Community 90
- Community 91
- Test Simulator: NuovaAttivitaSheet e ModificaPiantaSheet
- Community 93
- Community 94
- App Store rejection fix — ATT, deep link email, demo account
- Community 96
- Fix SettingsView: email reale e logout funzionante
- Community 98
- Community 99
- Agenda: mostra nome pianta per ogni attività
- Community 101
- Rifiuto App Store 5.1.2(i) — Privacy Tracking ATT
- Dark mode, fix palette contrasto, upload ASC v1.1
- Community 104
- WishlistView
- Community 106
- Fix bug: attività salvata nel giorno precedente
- Filtri calendario propagati a DayDetailView
- PlantEmoji.swift
- Community 110
- Feature foto giardino nelle impostazioni orto
- WeatherIcon
- Identifiable
- PlantType
- Debug simulatore iOS su disco esterno Lexar
- Community 117
- Community 118
- DiagnosiView
- Community 122
- Community 124
- Community 125
- Community 126
- Design
- Community 128
- Community 129
- Community 130
- Community 131
- index.ts
- PortamentoBucket
- Global Constraints
- SuggerimentiSeminaView
- Community 137
- Admin Dashboard (HTML)
- hooks
- PostToolUse
- Community 142
- PreToolUse
- Community 144
- Activity Color System
- Community 146
- Community 147
- Community 148
- Admin Role Pattern (JWT is_admin metadata)
- Plant Catalog with Activity Templates
- Rain-based Irrigation Adjustment
- Community 152
- code:bash (git add supabase/migrations/20260602000001_activity_override)
- code:bash (git add GardenCalendar/Models/PiantaColtivata.swift)
- code:swift (import SwiftUI)
- code:bash (git add "GardenCalendar/Views/Calendario/CalendarView.swift")
- code:swift (func fetchNextIrrigation(piantaId: UUID, nome: String, after)
- code:swift (func markRainAbsorbed(id: UUID) async throws {)
- code:swift (func rescheduleWithRain(id: UUID, newDate: Date) async throw)
- Community 160
- code:swift (private func applyRainRescheduling() async {)
- code:swift (private func loadMonth() async {)
- code:swift (static let backgroundCream   = AppTheme.backgroundCream)
- code:swift (private var calendarContent: some View {)
- code:swift (.background(AppTheme.backgroundCream))
- code:swift (private func filterChip(label: String, isActive: Bool) -> so)
- code:bash (grep -r "DayDetailSheet" "/Users/keape/Library/Mobile Docume)
- code:swift (var body: some View {)
- code:swift (struct OrtoCardRow: View {)
- code:bash (git add GardenCalendar/Views/Orto/OrtoListView.swift)
- code:bash (FONTS_DIR="/Users/keape/Library/Mobile Documents/com~apple~C)
- code:bash (git add GardenCalendar/Views/Auth/LoginView.swift GardenCale)
- Community 181
- code:bash (git add -A)
- code:bash (PLIST="/Users/keape/Library/Mobile Documents/com~apple~Cloud)
- code:bash (cd "/Users/keape/Library/Mobile Documents/com~apple~CloudDoc)
- code:swift (// MARK: Naturalista Surfaces)
- code:json ([)
- code:swift (let activityOverrides: [ActivityOverride]?)
- code:typescript (interface ScheduleRequest {)
- code:swift (struct RescheduleAction {)
- code:swift (extension Font {)
- Community 193
- Community 194
- Community 195
- Community 196
- addDays() Helper
- Community 199
- Community 200
- resolveColor() (schedule-activities)
- Forward Scheduling Logic
- images
- author
- version
- info
- AuthManager (referenced in ContentView)
- CalendarGridView
- LoginView
- OrtoListView
- SettingsView
- Attivita.Update DTO
- Community 215
- AuthManager.signInWithApple(idToken:)
- RainAdjuster.computeOverrides(activities:rainDays:)
- OpenMeteoClient.fetchRainDays(...)
- SupabaseRepository.createOrto(userId:orto:)
- Community 220
- AppTheme.colorForActivity(_:)
- DayDetailSheet
- DayDetailSheet.rescheduleActivity(_:)
- Community 234
- Community 241
- Community 242
- Community 243
- Community 248
- OpenRouter DeepSeek API (deepseek/deepseek-v4-flash)
- GardenCalendar Swift Package
- supabase-swift Dependency
- AggiungiPiantaView.generateTemplateActivities(for:)
- imports
- corsHeaders
- imports
- @supabase/functions-js
- @supabase/supabase-js
- Community 262
- Community 263
- Community 265
- corsHeaders
- openRouterKey
- supabaseAdmin
- tokenParts
- imports
- @supabase/functions-js
- Community 275
- authHeader
- baseDate
- color
- corsHeaders
- endDate
- Community 283
- scheduledActivities
- seminaDate
- Community 287
- Attivita Table (Calendar Activities)
- Impostazioni Utente Table (User Settings)
- Orti Table (Gardens)
- Piante Coltivate Table (User Plants)
- Plant Knowledge Table (Admin Catalog)
- Row Level Security Pattern
- Community 296
- Wiki Notes Table
- recommendations
- Community 313
- deno.unstable
- Community 315
- Community 316

## God Nodes (most connected - your core abstractions)
1. `SupabaseRepository` - 51 edges
2. `SupabaseConfig` - 45 edges
3. `PiantaColtivata` - 44 edges
4. `Date` - 41 edges
5. `PlantKnowledge` - 40 edges
6. `CodingKeys` - 37 edges
7. `Orto` - 35 edges
8. `SwiftUI` - 31 edges
9. `Color` - 24 edges
10. `Foundation` - 23 edges

## Surprising Connections (you probably didn't know these)
- `ActivitiesEntry` --references--> `Date`  [EXTRACTED]
  GardenCalendarWidget/GardenCalendarWidget.swift → GardenCalendar/Services/RainAdjuster.swift
- `OrtoDetailView` --calls--> `LocationHelper`  [INFERRED]
  GardenCalendar/Views/Orto/OrtoDetailView.swift → GardenCalendar/Services/LocationHelper.swift
- `OrtoListView` --calls--> `LocationHelper`  [INFERRED]
  GardenCalendar/Views/Orto/OrtoListView.swift → GardenCalendar/Services/LocationHelper.swift
- `PlantCatalogService` --calls--> `PerenualAPIClient`  [INFERRED]
  GardenCalendar/Services/PlantCatalogService.swift → GardenCalendar/Services/PerenualAPIClient.swift
- `ActivitiesEntry` --references--> `WidgetActivity`  [EXTRACTED]
  GardenCalendarWidget/GardenCalendarWidget.swift → GardenCalendar/Services/WidgetActivity.swift

## Import Cycles
- None detected.

## Communities (281 total, 148 thin omitted)

### Community 0 - "Orto Data Model"
Cohesion: 0.08
Nodes (24): Activity Color System (fixed, non-adaptive), Activity Dots & Badges (signature component), Buttons, Cards / Containers, Colors, Components, Design System: Garden Calendar, Do: (+16 more)

### Community 1 - "Community 1"
Cohesion: 0.06
Nodes (33): CodingKeys, annaffiatura, attivitaSuggerite, color, createdAt, descrizione, difficolta, esposizione (+25 more)

### Community 2 - "Day Detail & Activity"
Cohesion: 0.07
Nodes (30): Data, Encodable, PlantCatalogService, Bool, String, CodingKeys, color, dataSemina (+22 more)

### Community 3 - "Community 3"
Cohesion: 0.10
Nodes (30): CodingKey, CacheEntry, CodingKeys, precipitationSum, temperatureMin, time, Daily, DailyWeather (+22 more)

### Community 5 - "Core Data Models"
Cohesion: 0.15
Nodes (21): Attivita, CodingKeys, color, createdAt, data, done, id, nome (+13 more)

### Community 7 - "Community 7"
Cohesion: 0.05
Nodes (56): Encoder, AppLanguage, en, it, Auth, CalendarStrings, Common, ConcimiStrings (+48 more)

### Community 11 - "Attività CodingKeys"
Cohesion: 0.40
Nodes (4): Backlog, Done, In Progress, TASKS — Garden Calendar iOS

### Community 12 - "LLM Plant Care Extraction"
Cohesion: 0.18
Nodes (10): Approccio scelto: OAuth via browser (Supabase `signInWithOAuth`), Contesto, Error handling, Flusso, Fuori scope, Google Sign-In — garden-calendar-ios, Modifiche codice, Obiettivo (+2 more)

### Community 13 - "Settings & Theme Mode"
Cohesion: 0.22
Nodes (5): AddConcimeSheet, ConcimiView, IndexSet, String, Void

### Community 14 - "App Entry & Navigation"
Cohesion: 0.13
Nodes (14): Localizzazione IT/EN — Implementation Plan, Nota architetturale, Task 10: Aggiornare `QuickJournalView.swift` e `NotificationManager.swift`, Task 11: Aggiornare i `#Preview` con `LanguageManager`, Task 1: Creare `GardenCalendar/Localization/Strings.swift`, Task 2: Iniettare `LanguageManager` in root + aggiornare `ContentView`, Task 3: Aggiornare `SettingsView.swift`, Task 4: Aggiornare `LoginView.swift` e `SignUpView.swift` (+6 more)

### Community 15 - "Add Plant View"
Cohesion: 0.18
Nodes (11): Any, CameraPicker, Coordinator, Context, UIImage, Void, NSObject, UIImagePickerController (+3 more)

### Community 17 - "Global Constraints"
Cohesion: 0.25
Nodes (7): Global Constraints, Google Sign-In (garden-calendar-ios) Implementation Plan, Task 1: External setup (Google Cloud Console + Supabase Dashboard), Task 2: Add localized string `Auth.googleSignIn`, Task 3: `AuthManager.signInWithGoogle()`, Task 4: Google button in `LoginView`, Task 5: End-to-end manual verification

### Community 18 - "Supabase Project Config"
Cohesion: 0.08
Nodes (37): Decodable, ArchiveResponse, CacheEntry, ClimateError, apiError, invalidURL, ClimateNormalsClient, CodingKeys (+29 more)

### Community 19 - "Asset Catalog Metadata"
Cohesion: 0.22
Nodes (4): OrtoListView, CLLocation, Double, String

### Community 21 - "OrtoListView.swift"
Cohesion: 0.17
Nodes (13): MagazineArticle, MagazineGenerator, PlantRelevance, fioritura, raccolta, semina, Int, String (+5 more)

### Community 24 - "App Entry Point"
Cohesion: 0.14
Nodes (13): 1. Obiettivo, 2.1 `Strings.swift` — unico file con tutte le traduzioni, 2.2 `AppLanguage` enum, 2.3 `LanguageManager`, 2. Architettura Core, 3.1 Root injection, 3.2 Pattern nelle view, 3.3 NotificationManager (no SwiftUI environment) (+5 more)

### Community 34 - "Swift Package"
Cohesion: 0.15
Nodes (12): File Map, Global Constraints, Libreria Piante — Implementation Plan, Self-Review, Task 1: DB Migration — Nuovi campi `plant_knowledge`, Task 2: Estendi `PlantKnowledge.swift` + fix JSONB decoding, Task 3: Crea `PerenualAPIClient.swift`, Task 4: Crea `PlantCatalogService.swift` (+4 more)

### Community 37 - "Community 37"
Cohesion: 0.11
Nodes (16): ASAuthorization, ASAuthorizationController, ASAuthorizationControllerDelegate, ASAuthorizationControllerPresentationContextProviding, ASPresentationAnchor, AuthenticationServices, CheckedContinuation, CryptoKit (+8 more)

### Community 38 - "2026-07-24T20-06-48Z__gardencalendar-views-calendario-calendarview-swift.md"
Cohesion: 0.22
Nodes (8): Design Health Score, Design Specificity Verdict, Minor Observations, Overall Impression, Persona Red Flags, Priority Issues, Questions to Consider, What's Working

### Community 40 - "Community 40"
Cohesion: 0.27
Nodes (9): AttivitaSuggerita, PlantKnowledge, Decoder, Double, Int, UUID, AddPiantaContext, CatalogoCardView (+1 more)

### Community 41 - "Community 41"
Cohesion: 0.09
Nodes (23): CodingKeys, createdAt, data, id, note, piantaId, quantita, unita (+15 more)

### Community 42 - "ThemeMode"
Cohesion: 0.11
Nodes (17): LocalCache, String, URL, activities, Attivita, CalendarGridView, Attivita, Bool (+9 more)

### Community 44 - "PiantaColtivata"
Cohesion: 0.18
Nodes (10): DayActivityRow, DayDetailView, NaturalistaActivityRow, Attivita, Bool, Double, Set, String (+2 more)

### Community 45 - "PlantCatalogService"
Cohesion: 0.06
Nodes (32): Foundation, NotificationManager, Attivita, Bool, Int, SowingCalculator, SowingWindow, Int (+24 more)

### Community 46 - "SignUpView"
Cohesion: 0.40
Nodes (3): PiantaCardView, PiantaListView, GridItem

### Community 48 - "OrtoDetailView"
Cohesion: 0.18
Nodes (11): CodingKeys, createdAt, fotoUrl, id, interno, latitudine, longitudine, luogo (+3 more)

### Community 49 - "PhBucket"
Cohesion: 0.33
Nodes (5): CLLocationManager, CLLocationManagerDelegate, LocationHelper, CLLocation, Error

### Community 52 - "WeatherIcon"
Cohesion: 0.22
Nodes (9): CaseIterable, EsposizioneBucket, mezzaOmbra, ombra, sole, PhBucket, acido, alcalino (+1 more)

### Community 53 - "Orto"
Cohesion: 0.38
Nodes (8): Create, Orto, Bool, Decoder, Double, String, UUID, Update

### Community 54 - "Community 54"
Cohesion: 0.25
Nodes (4): Attivita, corsHeaders, ScheduleRequest, TemplateActivity

### Community 57 - "Coordinator"
Cohesion: 0.53
Nodes (3): ArticleDetailView, String, View

### Community 58 - "PlantEmoji.swift"
Cohesion: 0.25
Nodes (4): CoreLocation, PiantaRowView, OrtoCardRow, PhotosUI

### Community 59 - ".categoryChip"
Cohesion: 0.17
Nodes (6): App, ContentView, GardenCalendarApp, Scene, SwiftUI, UIKit

### Community 60 - "Community 60"
Cohesion: 0.29
Nodes (6): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Problemi incontrati e soluzioni, Prossimi passi, Upload Build 2 su App Store Connect — debug provisioning + IPA manuale

### Community 63 - "Community 63"
Cohesion: 0.27
Nodes (4): QuickJournalView, Bool, Int, String

### Community 64 - "CodingKeys"
Cohesion: 0.19
Nodes (9): ColorScheme, SettingsView, Double, String, ThemeManager, ThemeMode, automatic, dark (+1 more)

### Community 65 - "PiantaColtivata"
Cohesion: 0.26
Nodes (7): AggiungiPiantaView, Bool, Int, String, UUID, TemplateActivity, TemplateActivity

### Community 67 - "GardenCalendarWidget.swift"
Cohesion: 0.20
Nodes (11): CodingKeys, createdAt, id, markdownContent, processed, slug, updatedAt, Bool (+3 more)

### Community 68 - "SuggerimentiSeminaView"
Cohesion: 0.50
Nodes (3): imports, @supabase/functions-js, @supabase/supabase-js

### Community 69 - "ActivityColorDot"
Cohesion: 0.47
Nodes (4): ActivityColorDot, AppTheme, CGFloat, String

### Community 70 - "SignUpView"
Cohesion: 0.40
Nodes (3): SignUpView, Bool, String

### Community 71 - "Filtri calendario per orto, tipologia e pianta"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Filtri calendario per orto, tipologia e pianta, Prossimi passi

### Community 72 - "Miglioramenti UX vista Calendario"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Miglioramenti UX vista Calendario, Prossimi passi

### Community 73 - "Product"
Cohesion: 0.17
Nodes (11): Accessibility & Inclusion, Brand Commitments, Capabilities and Constraints, Evidence on Hand, Operating Context, Platform, Positioning, Product (+3 more)

### Community 74 - "Fix pulsante Chiudi in DayDetailSheet"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Fix pulsante Chiudi in DayDetailSheet, Prossimi passi

### Community 75 - "Fix errore schema cache e decodifica date Supabase"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Fix errore schema cache e decodifica date Supabase, Prossimi passi

### Community 76 - "Community 76"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Fix: Journal Entry non visibile dopo salvataggio, Prossimi passi

### Community 78 - "Community 78"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Fix geocoding città + modifica orto, Prossimi passi

### Community 79 - "Community 79"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Creazione Orto con GPS e Geocoding, Decisioni prese, Prossimi passi

### Community 80 - "CodingKeys"
Cohesion: 0.20
Nodes (10): CodingKeys, createdAt, id, marca, nome, note, npk, ortoId (+2 more)

### Community 81 - "Implementazione icona app Garden Calendar"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Implementazione icona app Garden Calendar, Prossimi passi

### Community 82 - "MonthlyClimateNormals"
Cohesion: 0.26
Nodes (6): CatalogoView, Bool, GridItem, Int, String, Void

### Community 83 - "CodingKeys"
Cohesion: 0.22
Nodes (9): CodingKeys, createdAt, id, plantKnowledge, plantKnowledgeId, userId, UUID, WishlistItem (+1 more)

### Community 84 - "GardenCalendarApp"
Cohesion: 0.15
Nodes (6): OrtoDetailView, CLLocation, Double, IndexSet, PhotosPickerItem, String

### Community 86 - "Concime"
Cohesion: 0.39
Nodes (7): Codable, Concime, Create, UUID, TipoConcime, minerale, organico

### Community 87 - "Community 87"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Icona pioggia visibilità + mm reali nel calendario, Prossimi passi

### Community 88 - "Community 88"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi, Rain-aware irrigation rescheduling + weather icon fix

### Community 89 - "Ripristino badge pioggia in DayDetailView"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi, Ripristino badge pioggia in DayDetailView

### Community 90 - "Community 90"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi, Ripristino badge pioggia + setup remote GitHub

### Community 91 - "Community 91"
Cohesion: 0.33
Nodes (5): Build su Simulator e pulizia device CoreSimulator, Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi

### Community 92 - "Test Simulator: NuovaAttivitaSheet e ModificaPiantaSheet"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi, Test Simulator: NuovaAttivitaSheet e ModificaPiantaSheet

### Community 93 - "Community 93"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi, Upload build su App Store Connect via CLI

### Community 94 - "Community 94"
Cohesion: 0.29
Nodes (4): AppTheme, Font, CGFloat, String

### Community 95 - "App Store rejection fix — ATT, deep link email, demo account"
Cohesion: 0.33
Nodes (5): App Store rejection fix — ATT, deep link email, demo account, Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi

### Community 96 - "Community 96"
Cohesion: 0.33
Nodes (5): Auth — Disabilitazione email confirmation e auto-login, Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi

### Community 97 - "Fix SettingsView: email reale e logout funzionante"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Fix SettingsView: email reale e logout funzionante, Prossimi passi

### Community 98 - "Community 98"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Merge PR #2 (5 feature) e pulizia branch, Prossimi passi

### Community 99 - "Community 99"
Cohesion: 0.33
Nodes (5): Agenda: attività passate e nome pianta, Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi

### Community 100 - "Agenda: mostra nome pianta per ogni attività"
Cohesion: 0.33
Nodes (5): Agenda: mostra nome pianta per ogni attività, Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi

### Community 101 - "Community 101"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Localizzazione IT/EN completa — LanguageManager + Strings, Prossimi passi

### Community 102 - "Rifiuto App Store 5.1.2(i) — Privacy Tracking ATT"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi, Rifiuto App Store 5.1.2(i) — Privacy Tracking ATT

### Community 103 - "Dark mode, fix palette contrasto, upload ASC v1.1"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Dark mode, fix palette contrasto, upload ASC v1.1, Decisioni prese, Prossimi passi

### Community 104 - "Community 104"
Cohesion: 0.33
Nodes (5): 7 feature GardenCalendar: giardino interno, foto piante, suggerimenti semina, cleanup, Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Prossimi passi

### Community 105 - "WishlistView"
Cohesion: 0.29
Nodes (4): IndexSet, String, WishlistRow, WishlistView

### Community 106 - "Community 106"
Cohesion: 0.14
Nodes (9): AuthManager, Bool, String, Task, URL, Void, Never, Session (+1 more)

### Community 107 - "Fix bug: attività salvata nel giorno precedente"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Fix bug: attività salvata nel giorno precedente, Prossimi passi

### Community 108 - "Filtri calendario propagati a DayDetailView"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Filtri calendario propagati a DayDetailView, Prossimi passi

### Community 109 - "PlantEmoji.swift"
Cohesion: 0.40
Nodes (4): emojiForPlant(), PlantIconView, CGFloat, String

### Community 110 - "Community 110"
Cohesion: 0.13
Nodes (14): Features, Feedback & Issues, Filters, 🌱 Garden Calendar, Garden Journal, Getting Started, Multiple Garden Plots, Plant Tracking (+6 more)

### Community 111 - "Feature foto giardino nelle impostazioni orto"
Cohesion: 0.33
Nodes (5): Contesto tecnico rilevante, Cosa abbiamo fatto, Decisioni prese, Feature foto giardino nelle impostazioni orto, Prossimi passi

### Community 112 - "WeatherIcon"
Cohesion: 0.40
Nodes (4): CGFloat, Int, String, WeatherIcon

### Community 115 - "PlantType"
Cohesion: 0.22
Nodes (9): PlantType, albero, appartamento, arbusto, aromatica, fiore, frutto, officinale (+1 more)

### Community 116 - "Debug simulatore iOS su disco esterno Lexar"
Cohesion: 0.40
Nodes (4): Cosa abbiamo fatto, Debug simulatore iOS su disco esterno Lexar, Decisioni prese, Prossimi passi

### Community 117 - "Community 117"
Cohesion: 0.40
Nodes (4): Cosa abbiamo fatto, Decisioni prese, Privacy Policy e questionario App Store Connect, Prossimi passi

### Community 118 - "Community 118"
Cohesion: 0.33
Nodes (3): corsHeaders, ExtractRequest, LLMResponse

### Community 119 - "DiagnosiView"
Cohesion: 0.36
Nodes (4): DiagnosiView, PhotosPickerItem, String, UIImage

### Community 124 - "Community 124"
Cohesion: 0.50
Nodes (3): imports, @supabase/functions-js, @supabase/supabase-js

### Community 125 - "Community 125"
Cohesion: 0.28
Nodes (5): Color, PlantDetailSheet, Int, String, Void

### Community 126 - "Community 126"
Cohesion: 0.50
Nodes (3): imports, @supabase/functions-js, @supabase/supabase-js

### Community 127 - "Design"
Cohesion: 0.18
Nodes (10): Contesto, Design, Filtri avanzati Catalogo Piante, Filtro mese raccolta, Fuori scope, Localizzazione, Matching esposizione, Obiettivo (+2 more)

### Community 133 - "PortamentoBucket"
Cohesion: 0.33
Nodes (6): PortamentoBucket, cespuglioso, eretto, rampicante, ricadente, tappezzante

### Community 134 - "Global Constraints"
Cohesion: 0.29
Nodes (6): Filtri avanzati Catalogo Piante Implementation Plan, Global Constraints, Self-Review Notes, Task 1: Modello `EsposizioneBucket` e funzione di bucketizzazione, Task 2: Stringhe localizzate per i filtri, Task 3: UI filtri in `CatalogoView`

### Community 136 - "SuggerimentiSeminaView"
Cohesion: 0.33
Nodes (5): SuggerimentiSeminaView, Bool, Int, String, UUID

## Knowledge Gaps
- **547 isolated node(s):** `it`, `en`, `id`, `piantaId`, `nome` (+542 more)
  These have ≤1 connection - possible missing edges or undocumented components.
- **148 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Date` connect `Community 3` to `Day Detail & Activity`, `GardenCalendarWidget.swift`, `Core Data Models`, `Community 7`, `Community 40`, `Community 41`, `ThemeMode`, `PiantaColtivata`, `PlantCatalogService`, `Supabase Project Config`, `CodingKeys`, `Orto`, `Concime`, `Community 63`?**
  _High betweenness centrality (0.065) - this node is a cross-community bridge._
- **Why does `PiantaColtivata` connect `Community 7` to `PiantaColtivata`, `Day Detail & Activity`, `Community 3`, `Community 41`, `ThemeMode`, `PlantEmoji.swift`, `SignUpView`, `CodingKeys`, `GardenCalendarApp`, `OrtoListView.swift`, `Concime`, `DiagnosiView`, `PlantEmoji.swift`, `Community 63`?**
  _High betweenness centrality (0.048) - this node is a cross-community bridge._
- **Why does `PlantKnowledge` connect `Community 40` to `Community 1`, `Day Detail & Activity`, `Community 3`, `PiantaColtivata`, `Community 7`, `SuggerimentiSeminaView`, `WishlistView`, `PlantCatalogService`, `Supabase Project Config`, `PlantType`, `CodingKeys`, `OrtoListView.swift`, `Concime`, `MonthlyClimateNormals`, `Coordinator`, `Community 125`?**
  _High betweenness centrality (0.042) - this node is a cross-community bridge._
- **Are the 43 inferred relationships involving `SupabaseConfig` (e.g. with `.handleDeepLink()` and `.resetPassword()`) actually correct?**
  _`SupabaseConfig` has 43 INFERRED edges - model-reasoned connections that need verification._
- **What connects `it`, `en`, `id` to the rest of the system?**
  _547 weakly-connected nodes found - possible documentation gaps or missing edges._
- **Should `Orto Data Model` be split into smaller, more focused modules?**
  _Cohesion score 0.08 - nodes in this community are weakly interconnected._
- **Should `Community 1` be split into smaller, more focused modules?**
  _Cohesion score 0.06060606060606061 - nodes in this community are weakly interconnected._