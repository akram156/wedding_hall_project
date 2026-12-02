# Afrah MVP — Screen & Task Assignments

This document divides the **17 unique MVP screens** across the team (**Mohamed**, **Akram**, and **Afrah**) grouped by feature flow to minimize Git merge conflicts and maximize widget reuse.

> **Shared Project Rules (Apply to All Developers):**
>
> * Follow `AGENTS.md`: **no hardcoded colors, fonts, spacing, or text**.
>
> * Use `Theme.of(context).colorScheme` and `textTheme` (global `Inter` font).
>
> * Use `lib/core/constants/app_sizes.dart` for all padding, gaps, and border radii.
>
> * Add all new UI strings to **both** `assets/translations/en.json` and `assets/translations/ar.json`, and render with `.tr()`.
>
> * Use `EdgeInsetsDirectional` / `AlignmentDirectional` so Arabic RTL layout mirrors cleanly.
>
> * Do **not** add `CircleNavBar` inside individual pages—it lives exclusively in `ContainerPage`.

## Workload Overview

| Developer | Feature Domain | Assigned Screens | Complexity Level | Suggested Git Branch |
| ----- | ----- | ----- | ----- | ----- |
| **Mohamed** | Onboarding, Customer Browsing & Details | 8 screens (3 light + 5 core) | High (Onboarding, Maps, Calendar, Filters, Shared Cards) | `feat/onboarding-and-browsing` |
| **Akram** | Provider Dashboard & Publishing Flow | 4 screens (7–8 views) | High (Multi-step Forms, Image Uploads, State) | `feat/provider-publishing` |
| **Afrah** | Authentication, Profile & Favourites | 5 screens | Light–Medium (Straightforward UI, Forms & Saved List) | `feat/auth-profile-favourites` |

## 1. Mohamed — Onboarding, Customer Browsing & Details

**Branch:** `feat/onboarding-and-browsing`

**Focus:** App entry/onboarding flow, core customer discovery, reusable `ListingCard` widget, filtering, and rich listing detail views.

### 1.1 Splash / Welcome (`splash_page.dart`)

* **Visuals:** Ivory background with floral corner accents, Afrah logo, tagline (*"your perfect wedding in one place"*), and decorative divider line.

* **Behavior:** Displays briefly on app launch, then navigates to Language Selection / Role Selection (or directly to Home if already onboarded).

### 1.2 Language Selection (`language_selection_page.dart`)

* **Visuals:** Full-screen wedding venue background with dark burgundy gradient overlay and white Afrah logo.

* **Language Options:** Selectable rounded buttons with flags for **العربية** (Arabic), **French**, and **English**.

* **Behavior:** Calls `context.setLocale(...)` from `easy_localization` and proceeds to Role Selection.

### 1.3 Role Selection (`role_selection_page.dart`)

* **Visuals:** Same wedding background + white Afrah logo, with *"start your journey as :"* heading.

* **Role Cards/Buttons:**

  * **Provider** (*"list your services"*) → navigates to Afrah's Sign Up / Sign In screens.

  * **Client** (*"browse & explore"*) → navigates directly to Home (`ContainerPage`) without requiring an account.

* **Footer Link:** *"already have an account? Sign up / Sign in"*.

### 1.4 Home (`home_page.dart`)

* **Top Bar:** Afrah logo header.

* **Hero Banner:** Promotional wedding banner with tagline (*"Everything you need to manage your dream wedding"*).

* **Provider Shortcut:** *"My listings"* card/tile that navigates to Akram's Owner Dashboard (visible for logged-in providers).

* **Featured Sections:**

  * *Featured Halls* horizontal carousel with *"see all →"* link (switches to Halls tab).

  * *Featured Supplies* horizontal carousel with *"see all →"* link (switches to Supplies tab).

  * Carousel pagination indicator dots.

### 1.5 Wedding Halls Listing (`halls_page.dart`)

* **Header & Search:** Back/title header, search input (*"search hall by name..."*), and circular filter button.

* **Listing Feed:** Vertical scrollable list using a reusable `ListingCard` (image, title, Wilaya, guest capacity, price in DZ, favorite heart toggle).

* **Search & Filter Bottom Sheet (Modal):**

  * Wilaya dropdown & Commune dropdown.

  * Capacity text input.

  * Availability date picker field.

  * Price range slider (`0 DA` to `+50000 DA`).

  * *"Apply filter"* primary button and close (`X`) button.

* **Empty State:** *"No halls found"* illustration and helper message when search/filters return no results.

### 1.6 Wedding Supplies Listing (`supplies_page.dart`)

* **Reused Layout:** Same search bar, filter button/sheet, and vertical `ListingCard` list adapted for supplies (shows category icon/label instead of guest capacity).

* **Empty State:** *"No supplies found"* illustration and helper message.

### 1.7 Hall Details (`hall_details_page.dart`)

* **Media Header:** Swipeable image carousel with pagination dots, floating back button, and favorite heart button.

* **Core Info:** Hall title, full address, guest capacity, and price (`DZ`).

* **About & Features:** Description text and feature chips (*Kitchen*, *Separate rooms*, *Parking*, *Air conditioner*).

* **Location Section:** Map preview card with a *"Maps"* external link button.

* **Availability Calendar:** Interactive/visual monthly calendar showing **Available** (olive green) and **Booked** (burgundy) dates with a color legend.

* **Contact Actions:** Sticky or bottom row with **Phone** button and **WhatsApp** button.

### 1.8 Supply Details (`supply_details_page.dart`)

* **Reused Layout (~85% shared with Hall Details):** Image carousel, title, address, price, description, map preview, availability calendar, and Phone/WhatsApp buttons.

* **Supply-Specific Element:** *"Delivery available"* pill badge (replaces guest capacity and hall feature chips).

## 2. Akram — Provider Dashboard & Publishing Flow

**Branch:** `feat/provider-publishing`

**Focus:** Service provider listing management and multi-step creation wizards.

### 2.1 My Listings (`my_listings_page.dart`)

* **Category Tabs:** Segmented filter bar switching between **Halls** and **Supplies**.

* **Listings Feed:** Displays the provider's own halls/supplies cards (reusing Mohamed's `ListingCard`).

* **Floating Action Button (`+`):** Opens the **"What do you want to add?"** modal dialog with two selectable cards: **New Hall** and **New Supply** (plus close `X` button).

* **Empty State:** *"No listings yet"* illustration with prompt (*"Press the + button and publish your wedding hall or service"*).

### 2.2 Publish Hall — Steps 1–3 (`publish_hall_page.dart`)

*Recommended: Implement as a single parent screen using a `PageView` with a 3-segment top progress bar (`1/3`, `2/3`, `3/3`) so form state stays unified.*

* **Step 1/3 (Basic Info):**

  * Title text field.

  * Wilaya & Commune dropdowns.

  * Capacity numeric field.

  * Short description multiline text field.

  * *"Next"* button.

* **Step 2/3 (Features & Pricing):**

  * Feature checkboxes (*Separate rooms*, *Parking*, *Kitchen*, *Air conditioner*).

  * Number of rooms stepper (`- 1 +`).

  * Price input (`DZ`).

  * Availability date selector field.

  * Phone number input.

  * *"Back"* and *"Next"* buttons.

* **Step 3/3 (Photos & Notes):**

  * *"Tap to add cover image"* upload box with preview.

  * *"Add Hall images"* multi-image upload box with horizontal thumbnail preview strip.

  * Additional notes (optional) multiline text field.

  * *"Back"* and *"Publish"* buttons.

### 2.3 Publish Supply — Steps 1–2 (`publish_supply_page.dart`)

*Recommended: Implement as a single parent screen using a `PageView` with a 2-segment top progress bar (`1/2`, `2/2`).*

* **Step 1/2 (Basic Info):**

  * Title text field.

  * Category dropdown (e.g., Decoration, Cars, Dresses, Lighting).

  * Wilaya & Daira dropdowns.

  * Short description multiline text field.

  * *"Next"* button.

* **Step 2/2 (Pricing & Photos):**

  * Number of units input (for countable supplies).

  * Price input (`DZ`) paired with a **Unit** dropdown selector.

  * Availability date selector field.

  * *"Tap to add supply images"* upload box with thumbnail preview strip.

  * *"Back"* and *"Publish"* buttons.

### 2.4 Listing Published Success (`listing_published_page.dart`)

* **Shared Confirmation Screen:** Used after completing either Publish Hall or Publish Supply.

* **Elements:** Checkmark icon badge, *"Your listing is published!"* title, subtitle, **"View Listing"** primary button, and **"Back to Home"** text link.

## 3. Afrah — Authentication, Profile & Favourites (Lighter Load)

**Branch:** `feat/auth-profile-favourites`

**Focus:** Provider authentication, profile/settings management, and the user's saved favourites screen.

### 3.1 Sign In (`sign_in_page.dart`)

* **Header:** Back arrow, *"Sign in"* title, Afrah monogram logo, *"Welcome Back"* heading, and subtitle.

* **Form Fields:** Email Address input and Password input (with show/hide visibility toggle).

* **Action:** *"Sign In"* primary button with basic form validation and floral bottom accents.

### 3.2 Sign Up (`sign_up_page.dart`)

* **Header & Avatar:** Back arrow, *"Create your account"* title, circular profile avatar placeholder with edit badge.

* **Form Fields:** First Name, Last Name, Email Address, Phone Number, Password (with toggle), Confirm Password (with toggle).

* **Actions:** *"Register"* primary button, basic validation (matching passwords, valid email), and *"Already have an account? Sign In"* link.

### 3.3 Profile (`profile_page.dart`)

* **Dual State Header:**

  * *Guest State:* Generic avatar, *"Create your account to manage your listings"* message, and **"Create Account"** burgundy button.

  * *Logged-in Provider State:* User avatar, full name, email address, plus *"My Listings"* and *"Personal Information"* menu rows.

* **Shared Menu Items:**

  * *My Favorites* (switches to Favourite tab).

  * *Language* (expandable dropdown or modal switcher for العربية, Français, English).

  * *Help*, *Contact Us*, *About Us*, *Privacy Policy & Terms* (for MVP, display simple localized modal dialogs with static info).

### 3.4 Edit Profile (`edit_profile_modal.dart`)

* **Layout:** Bottom sheet / modal triggered from *"Personal Information"* in Profile.

* **Elements:** Close (`X`) button, circular avatar with edit icon badge, **Full Name**, **Email Address**, and **Phone Number** inputs, and **"Save changes"** primary button.

### 3.5 My Favourites (`favourite_page.dart`)

* **Category Tabs:** Segmented filter bar for **All (count)**, **Halls**, and **Supplies**.

* **Saved List:** Reuses Mohamed's `ListingCard` widget with filled heart icon to unfavorite items.

* **Empty State:** *"No favourites yet"* illustration and prompt (*"Tap the heart icon on any service to save it here for later"*).

## Recommended Build Order Before Integration

1. **Day 1 (Shared Prep):** Mohamed builds the reusable `ListingCard` widget and mock data (`HallModel`, `SupplyModel`) first so both Akram (`My Listings`) and Afrah (`My Favourites`) can plug real-looking cards into their screens right away.

2. **Days 2–4 (Parallel UI Build):** All 3 developers build their assigned screens on their own branches using mock data and localized JSON keys.

3. **Day 5 (Merge & Wiring):** Open Pull Requests into `main`, wire navigation routes between Mohamed's onboarding/browsing, Afrah's auth/profile/favourites, and Akram's dashboard/publish flows, then test both English (LTR) and Arabic (RTL).