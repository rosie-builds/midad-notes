# مداد · Midad

A pen-first notebook for Android: handwriting with stylus pressure, PDF import and
annotation, folders, tags, search and export. Arabic RTL by default, English one tap away.
Everything is local — SQLite on the device, no account, no network.

Flutter 3.50.3 / Dart 3.14.3 · package `com.mohamednitro.midad` · arm64 release APK.

---

## 1. Design research: the five apps on the store

Pulled from the live Play Store listings on 13 Dec 2026 (screenshots and copy), not from memory.

| App | What it does well | Where the look falls short |
| --- | --- | --- |
| **Noteshelf 3** (Fluid Touch) | Real audio recording attached to notes, 200+ planner templates, handwriting → text, PDF markup | Chrome is a generic row of 6 small grey icons top and bottom with no labels and no visible pen state; the library is a flat grid of small covers on cream; the page has no relationship to a desk/surface, so it reads as a form, not a notebook |
| **StarNote** (Onyx) | Infinite canvas, layers, lasso, shapes, audio → AI summary, one-time purchase | Two dense rows of ~10 tiny icons at the top, low-contrast grey-on-white, left rail that looks like a Windows file tree; clearly a tablet layout squeezed onto a phone |
| **Notein** | Pressure-sensitive low-latency ink, 22 auto shapes, on-device handwriting search, PDF/Word/PPT import, translate | Material-default look: 8 unlabeled icons crammed in one top row, chip tabs, cover art that fights the UI; marketing is bold flat colour, the app is not |
| **NoteKit** | Best hierarchy of the five: dark glass surfaces, big type, tidy list rows, folder counts, quick capture | It is a text/voice notes app — no handwriting at all; emoji folder icons cheapen an otherwise sharp UI |
| **Evernote** | Sync, clipper, tasks/calendar, search | Corporate white/green, dense metadata cards, feature bloat; nothing about it feels like paper or a pen |

**What all five get wrong, and what Midad does instead**

1. **Icon soup.** Every one of them puts 8–12 unlabeled 24 px icons in a single top row, and none
   shows you the current pen colour/width outside a popover. Midad has one floating **ink dock** with
   five large tools and a live colour swatch, and a **pen shelf** that previews real strokes at each
   width.
2. **The library has no identity.** Flat grids of near-identical cards. Midad renders a **real
   thumbnail of each notebook's first page** on a coloured cover with a spine, on a warm paper desk.
3. **No sense of paper.** Pages float in white space. Midad puts the page on a desk surface with a
   soft shadow, a page rail of thumbnails, and warm paper tones instead of pure white.
4. **Arabic is an afterthought** in all five. Midad is Arabic-first: RTL layout, El Messiri
   typography, Arabic page margins and Arabic copy written as the default, with English as the
   switch — not a translation layer bolted on.
5. **Tablet-first layouts.** Midad is laid out for a phone first (360×800 logical), and stays usable
   on a tablet.

**The direction I committed to — "ink & paper studio":** warm paper (`#FBF7EF` / desk `#EDE6D9`),
deep ink (`#1C1A16`), one vermillion "seal" accent (`#B8452A`) instead of the blue/purple/amber of
the competitors, editorial cover tones, 18–26 px radii, El Messiri for Arabic display + Inter for
tabular numbers. A dark theme is a first-class palette, not an inverted afterthought.

---

## 2. What the app does

- **Handwriting.** Pen with pressure-driven width (stylus `PointerEvent.pressure`, mapped 0.45×–1.3×),
  tapered stroke ends, highlighter with multiply blending, stroke-level eraser with adjustable size,
  palm rejection (finger input is ignored while a stylus is down), pinch zoom (0.8×–4×) and
  two-finger pan. Every stroke is stored in SQLite as compact `x,y,pressure` text.
- **Paper.** Lined, grid, dotted and blank templates drawn in page units; the page is a fixed
  A4-ish coordinate space (900×1273) so ink lands identically on any screen and in export.
- **PDF import and annotation.** A PDF is copied into app storage, every page is rasterised by
  Android's own `PdfRenderer` through a `MethodChannel` (no third-party PDF plugin), and the pages
  become the background of a notebook you can write and highlight on.
- **Text.** A text tool drops typed blocks on the page (searchable), tap again to edit or delete.
- **Library.** Continue-where-you-left card, filter chips (all / notebooks / PDFs / tags), folder
  strip with counts, 2-column shelf of real page thumbnails, pin, long-press menu.
- **Folders, tags, search.** Nested-capable folder table, tags with counts, search across titles,
  folder names, tags and typed text, with a snippet.
- **Export.** Notebook → multi-page A4 PDF (ink + text + PDF backgrounds composited), page → PNG, both
  through the Android save dialog.
- **Arabic / English.** Arabic RTL is the default; the switch re-renders the whole app in English LTR
  and persists.
- **Themes.** Light, dark and system, persisted.
- **First run** seeds three sample notebooks (real ink strokes, a highlight, tags, folders) so the
  library is not an empty grid.

## 3. Code map

```
lib/
  app.dart              AppSettings (locale/theme/pressure/paper) + AppScope + MaterialApp
  core/                 theme.dart (palette, type, tokens), strings.dart (AR/EN), app_dirs.dart
  data/                 models.dart, db.dart (schema v1, NotesRepository, demo seed)
  ink/                  stroke.dart (points, codec, hit test, thinning), page_painter.dart
  pdf/                  pdf_service.dart (rasterizer channel, import, PNG/PDF export)
  ui/                   library_screen, editor_screen, editor_canvas, pen_sheet,
                        new_notebook_sheet, notebook_details_sheet, import_pdf,
                        search_screen, settings_screen, widgets/
android/…/MainActivity.kt   PdfRenderer MethodChannel (pageCount, renderPage)
test/                   data, ink, export, app flows, screenshots (see below)
```

SQLite schema v1: `folders`, `notebooks`, `pages`, `strokes`, `tags`, `notebook_tags`, `settings`,
with cascading deletes and indexes on the hot paths.

## 4. Screenshots

`docs/screenshots/` — written by `flutter test test/screenshots_test.dart`, which drives the real
app (taps, gestures, sheet opens, theme and language switches) and grabs the rendered frame at
1080×2400 from a `RepaintBoundary`. These are the running app's pixels, not mockups.

## 5. Build

```bash
flutter pub get
flutter analyze --no-fatal-infos --no-fatal-warnings
flutter test
flutter build apk --release --target-platform android-arm64 --split-per-abi
```

Signing: `android/app/build.gradle.kts` reads `android/key.properties` when it exists and falls back
to the debug key otherwise, so a fresh clone still produces an installable APK. The workflow at
`.github/workflows/android.yml` builds a signed arm64 release APK on any `v*` tag, uploads it as an
artifact and attaches it to the GitHub release; with the four `ANDROID_*` secrets unset it generates
a throwaway keystore instead of failing.

## 6. What is verified, and what is not

**Verified here (in this sandbox, by running the code):** the full test suite, the real widget tree
rendered to the screenshots in `docs/screenshots/`, ink strokes drawn through synthetic stylus
gestures landing in SQLite and being removed by undo and by the eraser, the language and theme
switches, search, page add/delete, PDF import through the same `PdfService` the app uses (with a
stand-in rasterizer), and PNG/PDF export producing real files that start with the right magic bytes.

**Not verified:** anything that needs a physical Android device or emulator — this box has no KVM,
so the app has never been launched on Android. Concretely unproven: the Kotlin `PdfRenderer` channel
against a real PDF, `file_picker`'s open/save dialogs, real S Pen pressure values and latency,
the installed APK launching, and how the UI feels with a real stylus in hand.
