# WordHour

A new word every hour on your Home Screen and Lock Screen, shown on a background you pick (8 gradients) or your own photo.

Languages: English (academic vocabulary with definitions), Spanish, French, Arabic, Turkish, Russian (with English meanings; Arabic and Russian also show a romanization).

## How it works

iOS doesn't let apps change the wallpaper, so WordHour is a **widget**:

- The app is where you choose the language, background and photo dim level. It also shows a live preview and the last 6 words.
- The widget extension builds a timeline of 24 hourly entries; WidgetKit swaps the word exactly at the top of each hour with no network and no battery cost.
- Settings and the uploaded photo live in the App Group `group.com.simpleai.wordhour`, so the widget can read them.
- Sizes: small, medium, large, extra large (iPad), plus Lock Screen rectangular and inline.

## Project layout

```
project.yml              XcodeGen spec (generates WordHour.xcodeproj)
codemagic.yaml           CI: generate → sign → build → TestFlight
Shared/                  Code + word lists used by both app and widget
  Words/<code>.json      72 words per language
WordHour/                App (SwiftUI)
WordHourWidget/          Widget extension (WidgetKit)
```

## One-time setup in the Apple Developer portal

Codemagic can create profiles, but the App Group has to be set up by hand:

1. **Identifiers → App Groups → +** → `group.com.simpleai.wordhour`
2. **Identifiers → App IDs → +** → `com.simpleai.wordhour`, tick **App Groups**, Configure → select the group above.
3. Repeat for `com.simpleai.wordhour.widget`, same group.
4. In App Store Connect, create the app record with bundle ID `com.simpleai.wordhour` (SKU anything, e.g. `wordhour`).

## Build with Codemagic

1. Push this folder to a GitHub repo and add it in Codemagic.
2. The workflow uses your existing `Codemagic` App Store Connect integration.
3. Run **WordHour iOS**. It installs XcodeGen, generates the project, signs both targets, builds the IPA and uploads to TestFlight.

If signing complains about the widget profile, add a second entry under `ios_signing` or run
`app-store-connect fetch-signing-files com.simpleai.wordhour.widget --type IOS_APP_STORE --create` before `xcode-project use-profiles`.

## Adding words

Each file in `Shared/Words/` is a JSON array:

```json
{ "word": "ubiquitous", "pos": "adj", "meaning": "present, appearing, or found everywhere" }
{ "word": "مفهوم", "pron": "mafhūm", "pos": "noun", "meaning": "concept" }
```

Add as many as you like; no code changes needed. With 72 words a list repeats every 3 days; 168 words = one week, 720 = a month.
