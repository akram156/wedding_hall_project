# AGENTS.md — Afrah (Wedding Marketplace App)

## Project Overview
Afrah is a Flutter wedding marketplace app (halls & supplies) with a minimalist ivory/burgundy aesthetic, supporting English (`en`) and Arabic (`ar`).

## Tech Stack
- **Framework:** Flutter
- **State Management:** `provider`
- **Fonts:** `google_fonts` (Global font: `Inter`)
- **Localization:** `easy_localization` (JSON-based: `en`, `ar`)
- **Navigation:** `circle_nav_bar` inside a single shell (`ContainerPage`)

---

## Strict Coding Rules (DO NOT VIOLATE)

### 1. No Hardcoded Colors or Fonts
- **NEVER** hardcode hex colors (e.g., `Color(0xFF501012)` or `Color(0xFFFBF8F1)`) inside pages or widgets.
- Always pull colors from `Theme.of(context).colorScheme` and `Theme.of(context).scaffoldBackgroundColor`.
- **NEVER** hardcode `fontFamily` locally. Use `Theme.of(context).textTheme` so text inherits the global `Inter` font.

### 2. No Hardcoded Spacing or Border Radius
- **NEVER** use raw magic numbers for padding, gaps, or border radii (e.g., `EdgeInsets.all(16)` or `BorderRadius.circular(12)`).
- Always use the centralized constants defined in `lib/core/constants/app_sizes.dart`.
- If a new spacing or radius value is genuinely needed, add it to `app_sizes.dart` first.

### 3. No Hardcoded UI Text (Localization Required)
- **NEVER** write raw English or Arabic strings directly in `Text('...')` widgets.
- Add every new key to **both** `assets/translations/en.json` and `assets/translations/ar.json`.
- Render all text using `.tr()` (e.g., `Text('nav.home'.tr())`).
- **RTL Support (Arabic):** Prefer `EdgeInsetsDirectional` and `AlignmentDirectional` over `left`/`right` so layouts mirror cleanly in Arabic.

### 4. Architecture & File Structure
- **Navigation Shell:** The `CircleNavBar` lives exclusively in `ContainerPage`. Do **not** add a bottom navigation bar inside individual pages.
- **Reusable Widgets:** Any UI element used on more than one screen (buttons, text fields, listing cards) must go in `lib/widgets/`.
- **Screens:** Full pages go in `lib/pages/`.
- **Naming:** All Dart files must use `snake_case` (e.g., `home_page.dart`, `custom_button.dart`).

### 5. Git Workflow
- Create a dedicated branch per feature (e.g., `feat/halls-page`, `feat/profile-ui`).
- Do **not** push directly to `main`.
- Then in github create by hanfd a pull request for review.