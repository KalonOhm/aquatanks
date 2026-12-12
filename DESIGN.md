# Aquatanks design notes

## Project goals

Aquatanks is a place to record home aquariums and what lives in them.

1. **Describe a tank.** Size in gallons, water type (freshwater, saltwater, brackish), filter style, live or artificial plants, substrate.
2. **Stock it from a real species list.** Users pick from a catalog of about 2500 aquarium fish, invertebrates, plants and amphibians instead of typing names freehand, and record how many of each they keep.
3. **Browse.** Anyone can look through the species catalog and see everyone's tanks. Signed-in users manage their own tanks under "My Tanks".
4. **Stay small.** Plain Rails with server-rendered views, Tailwind and SQLite. No JavaScript build step and no external services at runtime.

### Official vs custom species

- The catalog is Wikipedia's: official species (no `user_id`) come only from the scrape and can't be edited on the site. Corrections belong on Wikipedia and arrive on the next seed; the FAQ (`/faq`) says so and links the source lists.
- Users can add **custom species** for anything missing (from the catalog page, or a tank's add box, which stocks it straight away). They belong to their creator, are labelled "Custom", never change the official table, and are visible only to the creator and to people who can see a tank they're stocked in. Nobody else can stock them.

### Planned / open work

Where things stand (12 Dec 2026): the visual redesign is done on every page. What's left, in the order suggested then:

1. **App store must-haves**, a project of its own. The list is under [Phone apps](#phone-apps).
2. **The logbook**, the other big one: step 4 of the [redesign roadmap](#order-of-work), with the dashboard after it.
3. **Smaller things**, whenever: the extra [themes](#themes), the "left for later" items in the roadmap, and the ones below.
- **Photos of stocked species.** Tank photos, galleries and avatars are done (Active Storage, see CLAUDE.md). Still to come: the owner's own photos of a stocked species, attached to its `aquarium_species` entry. Gallery captions would be a small addition.

Possible next steps that follow naturally from the data, but aren't committed to:

- Work out the tank's live-plants flag from the plants stocked in it.
- Scrape the brackish invertebrate and plant lists (see Sources below). They have no tables (checked Nov 2026), so this would need a separate bullet-list parser rather than new `SpeciesScraper::PAGES` entries.

## Phone apps

Decided in Dec 2026: the App Store and Google Play apps will be **Hotwire Native** shells around this Rails app, so each screen is built once for web, iOS and Android. Settled after trying the Android test app on a real phone (a Pixel 11 Pro XL). Expo (React Native) with Rails as its API was the alternative: better for offline logging, but it meant rebuilding every screen.

1. **Android test app:** built in Dec 2026, in `android/`. Login, native tabs, tank pages, species search, and photos from the camera or library work in the emulator, and it runs on a real phone over USB.
2. **iOS test app:** started in Dec 2026, in `ios/`, matching the Android one (same tabs, path rules and icons). It builds for the simulator, but hasn't been run yet: the Mac's Xcode install was missing its Simulator app.
3. The redesign, with its phone tab bar drawn natively in the apps.

Known rough edges in the test app, to fix before a release:

- [ ] The title bar's colours are Android's defaults rather than the site's.
- [ ] The "Login successful" message doesn't show: the app loads `/me` twice after login, and the first load uses it up.
- [ ] After logging in or out (or deleting your account), tabs that were already open keep showing the old account's page until they're refreshed.

Logins last 30 days from the last visit in the apps.

**Needed before a store release:**

- [x] Deleting your account inside the app (Apple requires it): built in Dec 2026, at the bottom of Profile.
- [ ] Running the iOS app on a simulator or iPhone, and going through every page there. The redesign has only been checked in browsers and on Android.
- [ ] Reporting content, blocking users and filtering what's posted (Apple requires all three where users share content).
- [ ] Native features beyond the web pages, such as a tab bar, camera upload and push reminders: Apple rejects apps that are just a repackaged website. Push needs background jobs.
- [ ] Password reset (needs a mailer).
- [ ] Production hosting with HTTPS, and persistent, backed-up storage for SQLite and photos.
- [ ] Google Play: a new personal account needs 12 testers for 14 days in a row first.

## Redesign roadmap

Planned in Dec 2026. Every page now has the new look; the features still to come are marked below. Before it, the site had grown page by page, so pages shared no structure: every page was a centred, underlined title over one narrow card or a grid of cards, one tiny teal button style did every job, and the nav and content used different widths. The redesign gave the site a small design system first, then rebuilt each page on it. The features below were added as their pages came up, or are still to come.

### Order of work

Each step includes its phone layout.

1. **Design system** (below), with a dev-only style-guide page that shows every component in light and dark, plus the new nav (desktop top bar and phone tab bar). **Built in Dec 2026** at `/style-guide`; the new nav is live on every page, without Log and Explore until those exist. Until then the phone tab bar is Home · Tanks · Species · Favourites · Me.
2. **Tank page.**
   - **Built in Dec 2026:** Overview, Stock and Photos tabs, name, setup date, description, the redesigned new/edit forms, the stocking meter, size warnings and planned stock.
   - **Left for later:** "Copy as new tank", swiping stock rows, and the photo header shrinking to a small bar on phones (the tabs do stick to the top). Stages and the Logbook tab come with the logbook.
3. Species page, species catalog (with favourites and "Add to tank"), users' tank pages, profile settings with themes, guest home with global search.
   - **Built in Dec 2026:** the catalog (filter chips, "Fits my tanks", picture cards that become a list on phones), the species page ("Kept in", "Often kept with"), the custom species forms, and "Add to a tank" from both. Also the tank lists (All Tanks and users' pages), home for guests and signed-in users, login and sign-up, favourites, the profile (with a bio and account deletion) and the FAQ.
   - **Next:** the extra [themes](#themes).
   - **Left for later:** choosing between grid and list, and a Filters sheet on phones (the chips scroll sideways).
4. **Logbook**: entries, reminders, charts, tank stages and cycling mode; CSV import after that.
5. Logged-in dashboard, once the logbook exists. Until then the signed-in home page shows your newest tanks, the catalog and other people's tanks.

### Look: "Deep sea"

- **Colours:** navy and cyan. Light mode has a pale blue-grey page (`#eef4fb`), white cards and a sky-blue primary (`#0369a1`); dark mode has a deep navy page (`#06101f`), navy cards (`#0c1a30`) and a cyan primary (`#22d3ee`). Coral (`#e8604c`) is kept for favourites.
- **Type:** Inter for text; Fraunces (serif) for page titles, section headings, empty-state headings, and scientific names in italic. Fonts are served from the app's own assets like Inter is today, not from Google Fonts, in keeping with "no external services at runtime".
- **Water types have fixed colours on every page and in every theme:** freshwater sky blue, brackish amber, saltwater indigo.
- **Tanks without a photo** show a soft water-tinted panel (a gradient or a ripple/reflection line, coloured by water type) instead of the clipart.

### Design system

- **Tokens as CSS variables.** Colours are defined once per theme as variables (`--color-primary`, `--color-surface`, `--color-line`, `--color-muted`, …) under `:root` and `.dark`, and `tailwind.config.js` maps them to class names (`bg-surface`, `text-primary`). Most `dark:` variants go away, and a theme is one block of variables.
- **Components** in `@layer components` (later perhaps ERB partials or helpers):
  - Actions: `btn` with `primary` / `secondary` / `ghost` / `danger`, sizes `sm` / `md`, icon buttons, a "⋯" menu for less-used actions.
  - Forms: inputs and selects via `@tailwindcss/forms`, toggle switches instead of checkboxes, segmented controls (theme, units, Stock / Plan), a file drop zone, field + hint + error.
  - Display: card, stat, badge (water, category, private), avatar, list row, empty state, skeleton.
  - Page chrome: page header (left-aligned title, subtitle and actions), breadcrumb, tabs, pagination, flash/toast, alert, a styled confirm dialog in place of the browser's, which can ask for a word to be typed first.
- **Rules:** one primary button per view; long lists use rows, and only things you browse get cards; one content width (`max-w-7xl`) for nav and pages; icons from one inline SVG set in Lucide's style (which works with importmap) instead of emoji. These replace the button and card class strings in CLAUDE.md once built.

### Themes

- Several built-in themes (Deep sea is the default; Reef, Planted and Blackwater were also sketched), each with a light and a dark set of variables under `[data-theme="…"]`. Users pick one in Profile → Appearance.
- **Visitors see the owner's theme** on the owner's tanks page and tank pages: the content area is wrapped in the owner's `data-theme`, while the nav stays in the visitor's theme. The visitor's light/dark setting still decides the mode. A visitor preference, "Show other users' themes", turns it off.
- **Custom themes:** the user picks about three seed colours (primary, accent, base tint) and a heading font from a short list; the rest, light and dark, are derived from those. The editor checks contrast and won't save unreadable combinations. Seeds are stored as JSON on the user, and every value is validated as `#rrggbb` before it's written into an inline `<style>`, so a theme can't inject CSS.

### Features planned with the redesign

- **Tank name.** A `name` column on aquariums, shown as the tank page title and on cards instead of "Kalon's Aquarium".
- **Setup date.** A `set_up_on` date plus a precision (`day`, `month` or `year`), because people often remember only "spring 2023". The new-tank form fills in today; owners of existing tanks change it, or leave it blank. It's never in the future (that's a planned tank). It's separate from `created_at`, which records when the tank was added to the app. It decides whether cycling mode is offered (set up within about the last 6 weeks), and the logbook starts with a "Tank set up" entry on that date.
- **Tank stages:** Planning → Cycling → Established.
  - A **planned tank** has no setup date yet. It has a size and water type, and planned stock with the stocking meter, so someone can plan a whole setup ("29 gal brackish puffer tank") before buying anything.
  - **Cycling** tracks the nitrogen cycle (fishless cycling included) with guidance, and holds the planned stock until the cycle is done.
  - The stage is shown as a badge and on dashboard cards.
  - The guiding example is a by-the-book saltwater setup: cycling over several weeks, then stocking slowly over a couple of months. For that, planned stock wants an order (for example, clean-up crew first, then one fish at a time), and possibly quarantine tracking for new arrivals.
- **Stocking meter and size warnings.** Shown on the tank page, with planned stock as a second, lighter segment ("72% with plan"). Always based on each species' **adult (maximum) size**, never its current size.
  - **Inches of fish per gallon, by water type:**

    | Water | Rule | Note |
    |---|---|---|
    | Freshwater | 1 in per 1 gal | the classic rule |
    | Brackish | 1 in per 3 gal | the middle of the "1 in per 2–5 gal" range, between freshwater and saltwater |
    | Saltwater | 1 in per 5 gal | reef-tank figure, used for all saltwater tanks |

  - **Built in Dec 2026** in `Stocking` ([stocking.rb](app/models/stocking.rb)), and explained to users in the FAQ (`#stocking`). Change the numbers in all three places.
  - **Capacity** in inches = `volume ÷ gallons per inch`, then live plants ×1.1; canister or wet/dry filter ×1.1; sponge filter ×0.9.
  - **Load** = the sum over living stock of `count × what one adult counts as`:
    - Fish and amphibians from 2″: `length × length ÷ 4`, so 2″ counts as 1″, 4″ as 4″ and 10″ as 25″. Waste grows with body mass, so the plain inch rule understates big fish and overstates small ones.
    - Under 2″: half the length (it meets the curve at 2″).
    - Invertebrates: length × 0.2. Plants: 0.
  - **Bands:** Light under 50%, Moderate 50–79%, Heavy 80–100%, Overstocked over 100%.
  - **How it was tuned.** The first draft (plain inches from 2″ to 4″, ×0.75 below) rated ordinary small-fish tanks as overstocked, so small fish count for less now:

    | Tank | First draft | Now |
    |---|---|---|
    | 20 gal community | 101% | 66% |
    | 10 gal neons and pygmy corydoras | 150% | 100% |
    | 20 gal, deliberately crammed | 235% | 152% |
    | 55 gal angelfish | 97% | 82% |
    | 75 gal reef | 195% | 173% |

    Saltwater still reads strict, because of the 1 in per 5 gal rule. `GALLONS_PER_INCH` is the one number to change if that proves too harsh.
  - A fully mass-based version (`length^2.5`) was considered and set aside: its numbers mean nothing to users, and it treats big fish far more harshly than any rule of thumb.
  - **Adult sizes:** `adult_length_cm` is the longest length in the size text (`Units.longest_cm`), read whenever a species is saved, custom ones included. Animals without one are left out of the meter, which names them.
  - **"Likely too big for this tank"** (`Aquarium#outgrown_by?`, fish and amphibians). Wikipedia's "Tank size" column gives a minimum volume (`min_tank_gallons`), but only about 20 rows fill it in. For the rest, it warns when an adult is longer than a third of the tank, whose length is estimated from the volume by assuming it is twice as long as it is wide and high (20 gallons is about 26 inches).
  - Later: optional tank dimensions (L×W×H) would replace that estimate and could fill in the volume.
- **Planned stock (a "maybe-board").** Species a user is considering for a tank, shown as dashed rows under the stock and counted in the meter's planned segment. "Add to tank" asks whether to add to the stock or the plan, and a planned row has "Move to stock". **Built in Dec 2026** inside the tank page (table `planned_species`), with a count and a note per species. Visitors to a public tank see the plan too.
- **"Add to tank" from the species page and catalog,** not only from inside a tank. **Built in Dec 2026** (`species#add`): a dialog on the website, a sheet from the bottom on phones, and a screen of its own in the phone apps. It lists the user's tanks with what the count would do to each one's stocking meter. Tanks that suit the species and have room come first; the first is picked already unless it doesn't suit. Adding returns to the same page and filters.
- **Tanks keeping a species.** The species page lists public tanks that stock it. **Built in Dec 2026.**
- **"Often kept with."** The species page lists the species that most often share a public tank with this one, worked out from `aquarium_species` alone. **Built in Dec 2026**; a species needs to share at least two public tanks to be listed, so it fills in as people add tanks.
- **"Fits my tanks" filter** on the catalog: only species that suit, and won't outgrow, at least one of the user's tanks. **Built in Dec 2026** (`Species.fitting`), with the same rules as the tank page's warnings. It doesn't look at how full the tanks are.
- **Global search in the nav** across species and tanks (reusing `Species.search`), so the home page can search directly.
- **Favourites.** A starfish button on species, tanks and users; one polymorphic `favourites` table; a Favourites page with Species / Tanks / People tabs and a "Favourites" filter on the catalog. The count on a tank doubles as a like count. **Built in Dec 2026.** Lists are private until the Privacy setting below exists.
- **Public profile extras.** A short bio shown under the name on a user's page (built), and Privacy settings for whether their Favourites and Activity tabs are visible to others.
- **Logbook.** One dated timeline per tank holding:
  - water tests, with charts. Supported at launch:
    - every tank: pH, ammonia, nitrite, nitrate, temperature, GH, KH, phosphate
    - brackish and saltwater tanks: salinity / specific gravity
    - saltwater (reef) tanks: alkalinity, calcium, magnesium

    The log sheet offers the tests that suit the tank's water type, then remembers which ones the user actually runs. Still to research: what dedicated reef-keeping methods and apps (for example, the Reef Moonshiners approach) track beyond these, such as trace elements, dosing logs and lab (ICP) test results.
  - maintenance (water changes, filter cleaning, dosing)
  - stock changes (adds, deaths, restocks; today's count-0 entries become dated events)
  - photos and notes.

  Reminders are recurring tasks ("water change every 7 days") that create due items. To stand out from existing parameter apps:
  - events are marked on the charts, so a nitrate spike sits next to "added 10 rummynose"
  - test results are checked against the stocked species' needs
  - a guided cycling mode for new tanks
  - fast logging from the dashboard
  - public tanks can share their logbook.

  Entries can be **backdated**, and a later **CSV import** of old water tests (and perhaps stock history) lets people bring a notebook or another app's data, so the charts show the tank's real history from the day it was set up. That matters most to the data-minded keepers most likely to try a new tracker. Count changes from the stock list's −/+ buttons are **merged per species per day** into one entry ("Otocinclus: 2 → 0") rather than one entry per tap. A tank's logbook is private unless the owner turns on a separate "Public logbook" switch next to Public (off by default).
- **Dashboard** (the home page when signed in): see [Page layouts](#page-layouts).

### Page layouts

- **Tank page.** Each tab has its own URL (`/aquariums/:id/stock`, `/logbook`, `/photos`; Overview is the tank's own URL), and tabs load in a Turbo Frame so switching doesn't reload the whole page.
  - **Header** (on every tab): a photo hero with the name, water, stage and privacy badges, and a line with the setup date ("Set up March 2025"). Owner actions: Log ▾ (the primary button), Edit, and a ⋯ menu with Delete and "Copy as new tank". Below it, a stats strip (volume, filter, substrate, plants, stocking band), and tabs with counts (Stock 7, Photos 23).
  - **Overview:**
    - the stocking meter with its breakdown (which species make up the load, planned stock hatched) and a "How it's worked out" link to the FAQ
    - one Alerts card (test results, water mismatches, size warnings), replacing today's banner
    - the latest test with "Log test", reminders with when each is next due, recent logbook entries, and a photo strip.
  - **Stock:**
    - the add search with a Stock/Plan toggle (same Stimulus controller)
    - rows grouped by category, each group header with totals ("Fish · 4 species, 28 animals")
    - planned rows dashed, with a note and "Move to stock" (which logs a dated entry)
    - died-out species (count 0) in a collapsed "Died out" section with Restock, instead of greyed rows mixed in with the living ones.
  - **Logbook:**
    - filter chips by entry type
    - a chart with a parameter switcher and range (30 days / 90 days / 1 year), events marked on it, and a band where values are too high for the stock
    - the timeline grouped by day, with cause-and-effect captions ("Moved from plan · stocking 58% → 72%").
  - **Photos:** today's gallery as a full-width grid with drag-and-drop upload, and "Set as main photo" and Delete on hover. Photos added with a logbook entry carry its date and caption.
  - **Visitors** see no Log, Edit, add search, steppers or reminders. The star is their main action, the hero shows the owner's avatar and name, the content uses the owner's theme, and the Logbook tab appears only if the tank's logbook is public.
  - **Description:** an optional short `description` column (a sentence or two in the owner's words, such as the look they're going for or the tank's story). It's shown under the name next to the setup date, and shortened on tank cards.
- **Species page:** field-guide layout, a large image beside the names, badges, facts and source; "Add to tank" (pick stock or plan and a tank, with a preview of the stocking meter); starfish; "Kept in N tanks" and "Often kept with".
- **Species catalog:** a sticky filter bar with chips (category, water, starred, fits my tanks), grid or list view, picture-first cards with a water badge, a starfish and a quick-add.
- **A user's tanks** (`users#show`): a profile header (avatar, name, bio, counts, starfish) above tabs for Tanks · Activity · Favourites, in the owner's theme. Tank cards show their stocking band.
- **Profile** (`users#edit`): **built** as one page of cards: About you, Appearance, Species and tanks, Email and password, Delete account. Split it into separate screens if themes and privacy make it long.
- **Guest home:** a hero with the global search, featured public tanks, and browse-by-category links.
- **Dashboard** (the home page when signed in). What needs doing today comes first, then how each tank is doing. Top to bottom:
  1. **Greeting and summary** ("3 tanks · 2 tasks due · 1 water alert"). The one primary button, **Log ▾**, opens water test, water change, maintenance, stock change or note; New tank is secondary.
  2. **Needs attention:** one list of overdue and due-today reminders plus alerts from the latest tests (for example "Nitrate 40 ppm: high for cardinal tetras"). Each row has its own action (Done, Snooze, Log test, Open log), so routine upkeep happens without leaving the page. When nothing is due it shrinks to one "All caught up" line instead of disappearing, so the layout doesn't jump.
  3. **Your tanks:** status cards rather than showcase cards. Each has the stocking band, the latest test values coloured against what that tank's stock tolerates, the time since the last water change, and an "Overdue" badge when a reminder is late. Three columns up to about six tanks; beyond that a compact list, with "All tanks" for the full grid.
     - A tank in **cycling mode** gets its own card: ammonia → nitrite → nitrate progress, plain-language guidance, and the planned stock waiting for the cycle to finish.
  4. **Logbook chart:** one parameter over 30 days, with water changes and stock changes marked on it and a shaded band where the value is too high for the stock.
  5. **Planned stock** across all tanks, with the stocking meter preview and a hint from the logbook ("wait for nitrate to drop").
  6. **From your favourites:** a short feed of activity from starred people and tanks.

  On phones see [Mobile](#mobile). A new user with no tanks sees an empty state instead: "Start your first tank", a link to the cycling explainer, and featured public tanks from the guest home.

  Decisions:
  - **The chart** shows whichever parameter is most out of balance. A dropdown switches it to the one the user cares most about tracking, and that choice is remembered.
  - **Reminders** are worked out when a page loads ("due" = last done + interval), so no background jobs are needed. Emailed reminders would need a mailer and a job runner, as noted under preferences.
  - **Test types:** see the Logbook entry under [Features](#features-planned-with-the-redesign).
- **Nav:** search, Tanks, Species, Favourites, and an avatar menu (Profile, Theme, Logout), at the same width as the content. On phones it becomes a bottom tab bar (see [Mobile](#mobile)).

### Mobile

Every page above has a phone layout (below the `md` breakpoint); tablets and up use the desktop layouts. The general rule: sidebars stack into one column, and popovers become bottom sheets.

- **Navigation.**
  - Signed-in users get a bottom tab bar: Home · Explore · **+ Log** · Favourites · Me. It replaces today's hamburger and full-screen black menu.
  - **+ Log** is the raised centre button. It opens the log sheet for the tank on screen, or asks which tank.
  - **Explore** holds the species catalog and All Tanks behind a Species / Tanks toggle.
  - **Me** is the user's own tanks page, with Settings and Log out.
  - Guests get no tab bar, only a top bar with Log in / Sign up; the home page keeps search up front.
- **Tank page.** The photo header shrinks to a top bar (back arrow, tank name, ⋯) on scroll, the tabs stick under it, and the stats strip becomes a row of chips.
- **Touch.**
  - Tap targets are at least about 30–36px, the −/+ stepper included.
  - Stock rows swipe to reveal "Move to plan" and "Remove"; the ⋯ menu still offers the same actions.
  - Long or detailed things start collapsed: the stocking breakdown, and several alerts shown as one "2 alerts" card.
- **Dashboard.**
  - Order: Needs attention, tanks, chart, plan, feed.
  - Needs-attention rows get a large tick button.
  - Tanks become a sideways-scrolling row of cards.
- **Catalog.** A list rather than a grid (thumbnail, names, water and size, starfish, quick-add). Chips scroll sideways, and a Filters chip opens a sheet with every filter.
- **Log sheet.** The phone screen that most needs speed, since it's used standing at the tank:
  - a type toggle (Test / Water change / Stock / Note)
  - the user's usual tests two per row, with the numeric keypad (`inputmode="decimal"`)
  - the date defaulting to now, tap to backdate
  - one full-width Save button within thumb reach.
- **Add sheet** (species page and catalog quick-add):
  - a Stock / Plan toggle
  - tanks as large radio choices with the meter change spelled out ("58% → 66%"); a cycling tank suggests adding to the plan instead, and a wrong-water tank is dimmed with the reason
  - a large count stepper.
- **Settings.** A list of the four sections, each opening its own screen with a back arrow.
- **Other users' pages** keep the owner's theme for the content, with "Use my theme" beside the tabs; the top bar and tab bar stay in the visitor's theme.
- **Installing.**
  - The bottom bar needs safe-area padding (`env(safe-area-inset-bottom)`) so it clears phone home indicators.
  - A small web app manifest (a PWA: name, icons, theme colour, `display: standalone`) lets people add Aquatanks to their home screen and open it like an app, which suits a logging tool. No service worker or offline mode is planned.

## Finding and adding species

- **Catalog page** (`/species`): a search box plus category and water filters, all plain GET parameters (`q`, `category`, `water`), so a filtered list can be bookmarked or shared.
- **Water mismatches:** each stocked species whose preferred water isn't the tank's is flagged on the tank page, with a banner naming the living ones (`Aquarium#suits?`).
- **Tank page:** the owner adds species through a search-as-you-type box instead of a dropdown of every species. A Stimulus controller ([species_search_controller.js](app/javascript/controllers/species_search_controller.js)) asks `GET /search_species?term=&water=` as you type. Species suited to the tank's water come first; the rest are flagged "doesn't match this tank's water" but can still be added. Picking a result fills a hidden `species_id` and enables the Add button.
- **Stocked list:** grouped under Fish / Invertebrates / Plants / Amphibians headings, alphabetical within each. A species at 0 moves to a collapsed "Died out" section with a Restock button.
- **Search rule** (`Species.search`): every word typed has to appear somewhere in the common name, scientific name or an alias, as part of a word and in any order. A word that matches no name at all is treated as a typo and swapped for the closest-spelled catalog words (`Species.similar_words`: Levenshtein distance 1 for 4–7 letters, 2 for 8+, words under 4 letters aren't fuzzed), so "anubius" finds Anubias. It's a closest-spelling check in Ruby over the catalog's words, cheap at a few thousand words; SQLite trigram full-text search is the upgrade if the catalog grows a lot.

## User preferences

Signed-in users set these on their Profile page (`users#edit`). Guests get the defaults, which are the `users` column defaults.

| Preference | Options (default first) | What it changes |
|---|---|---|
| Results per page | 25, 10, 50, 100 | Catalog, All Tanks and a user's tanks. A `?per_page=` in the URL overrides it for that page. |
| Units | US, metric | Tank volume (gallons / litres) and species sizes (inches / cm). Temperature (°F / °C) will follow once something stores a temperature. |
| Theme | Follow my device, light, dark | The colour scheme. |
| Show species for | Any water type, or one of the three | The catalog's starting water filter (picking "Any" there still shows everything), and the water type preselected for a new tank. |
| Scientific names first | off | Lists, the species page, the stocked list and add-search results lead with the Latin name. |
| Strict add search | off | The add box only suggests species matching the tank's water, instead of flagging mismatches. |
| New tanks visible to others | on | Starting value of a new tank's own public/private setting. |

The profile page also edits name, picture, bio, email and password, and deletes the account (email, password and deletion need the current password).

**Units:** tank volume is always stored in US gallons, as a decimal so litres survive the round trip. Wikipedia gives most species sizes in both units ("33 cm (13.0 in)"), so the page shows just the preferred half of each pair; sizes in any other format are shown as written.

**Privacy:** each tank is public or private. Private tanks are left out of All Tanks and the owner's tank list for everyone but the owner, and opening one redirects. Tanks that existed before privacy was added are public.

**Paging** is hand-rolled (the `Pagination` concern and `shared/_pagination`) rather than a gem, in keeping with "stay small".

### Ideas for later preferences

Time zone (for future maintenance logs), emailed water-change/maintenance reminders (needs a mailer and background jobs), a display name, default catalog sort, and a confirm-before-"−" toggle. Themes, a bio, grid vs list view and on-page reminders are now part of the [Redesign roadmap](#redesign-roadmap).

## Data model

```
User 1──* Aquarium *──* Species 1──* SpeciesAlias
                 ├── aquarium_species (aquarium_id, species_id, count)
                 └── planned_species (aquarium_id, species_id, count, note)
User 1──* Favourite (favouritable: a Species, Aquarium or User)
```

- A **Species** is an entry in the catalog, shared by everyone, not an individual animal or plant. It has a `category`: `fish`, `invertebrate`, `plant` or `amphibian`.
- **Only a name is required.** A species needs a common name or a scientific name. Everything else (picture, size, remarks, water type) is optional, and pages show only the fields that are filled in. A missing or broken picture shows a drawing of its category. A picture URL must be a well-formed http/https URL (protocol-relative `//...` is turned into https); it isn't fetched to check it, since there are no external requests at runtime.
- A **SpeciesAlias** is another common name for a species. Wikipedia often gives several ("Black tetra, skirt tetra"); the first becomes `common_name` and the rest become aliases, so searching any of them finds the species.
- A row in **aquarium_species** (model `AquariumSpecies`) says "this tank has *count* of this species". `count` can be 0: the species died out, but the tank keeps the entry so the owner remembers what to restock.
- A row in **planned_species** says "the owner is considering *count* of this species". It's a separate table so that nothing about the living stock has to ask whether a row is real. Moving it to the stock adds its count to any entry already there.
- **Nothing is left pointing at a deleted record.** Deleting a user deletes their tanks, deleting a tank deletes what's stocked in it, and deleting a species from the catalog removes it from every tank. Database foreign keys enforce the same links.
- `Species.preferred_water` is one of `freshwater`, `brackish_water` or `saltwater`. For scraped species it records which Wikipedia list the species came from.

Until Nov 2026 the catalog only held fish, and `Species` was called `Fish` (table `fishes`, join table `aquariums_fishes`). The rename migration kept every existing row.

## The species scraper

The catalog comes from Wikipedia, scraped once at setup by [db/seeds.rb](db/seeds.rb) (`ruby bin/rails db:seed`). The app never contacts Wikipedia while it's running.

### Sources

| Page | `preferred_water` | `category` | Species (Nov 2026) |
|---|---|---|---|
| [Freshwater aquarium fish](https://en.wikipedia.org/wiki/List_of_freshwater_aquarium_fish_species) | `freshwater` | `fish` | 1450 fish across these three |
| [Brackish aquarium fish](https://en.wikipedia.org/wiki/List_of_brackish_aquarium_fish_species) | `brackish_water` | `fish` | |
| [Marine aquarium fish](https://en.wikipedia.org/wiki/List_of_marine_aquarium_fish_species) | `saltwater` | `fish` | |
| [Freshwater aquarium invertebrates](https://en.wikipedia.org/wiki/List_of_freshwater_aquarium_invertebrate_species) | `freshwater` | `invertebrate` | ~65 |
| [Marine aquarium invertebrates](https://en.wikipedia.org/wiki/List_of_marine_aquarium_invertebrate_species) | `saltwater` | `invertebrate` | ~140 |
| [Freshwater aquarium plants](https://en.wikipedia.org/wiki/List_of_freshwater_aquarium_plant_species) | `freshwater` | `plant` | ~610 |
| [Marine aquarium plants](https://en.wikipedia.org/wiki/List_of_marine_aquarium_plant_species) | `saltwater` | `plant` | ~135 (macroalgae, seagrass, mangroves) |
| [Freshwater aquarium amphibians](https://en.wikipedia.org/wiki/List_of_freshwater_aquarium_amphibian_species) | `freshwater` | `amphibian` | ~100 |

Not scraped: the [brackish invertebrate](https://en.wikipedia.org/wiki/List_of_brackish_aquarium_invertebrate_species) and [brackish plant](https://en.wikipedia.org/wiki/List_of_brackish_aquarium_plant_species) lists. They're short bullet lists (~35 entries in all, no pictures, many scientific names only) rather than tables, and their most useful entries (Amano shrimp, nerite snails) are already on the freshwater pages. Aquatic turtles were left out on purpose: they need land and basking areas, which a tank record doesn't describe.

### What the pages look like (as of Dec 2026)

- Each page holds many tables, one per family or group.
- Column names and order differ between pages, and sometimes between tables on the same page:
  - Freshwater fish: Common name, Scientific name, Image, Size, Remarks, Tank size, …
  - Brackish fish: Common name, Taxonomy, Picture, Size, Remarks, Salinity. One table has "Tank type" instead of Size.
  - Marine fish, invertebrates and plants: Common name(s), Image, Taxonomy, (Reef safe / Temperament / Care level / Lighting …), Description or Notes, Max size.
  - Freshwater invertebrates, plants and amphibians: (Family,) Genus, Species, Common name, (Size, Care notes, Distribution, Status,) Commercial sources, Image. The Species column holds the full binomial.
- Tables contain blank rows and family-name divider rows: a single cell spanning the table width.
- The Genus/Species pages use `rowspan`: one Genus cell covers all the species rows below it.
- Some freshwater plant rows list a whole genus in one Species cell: "*Anubias afzelii* (Narrow-leafed anubias)", one per line. These were bulleted lists until late 2026; now they're paragraphs, some with `*` between entries and a few with nothing at all.
- Several common names in one cell are separated by commas, semicolons or "or". Slashes usually join half-names ("Adolfo's catfish/corydoras", "Regal / Hippo tang").
- Empty cells are sometimes written as "none", "N/A" or "?". Missing pictures are sometimes the text "Needs quality image".
- Image `src`s are protocol-relative (`//upload.wikimedia.org/...`) and carry tracking query parameters.

### How it handles that

1. **Find the species tables.** Any `<table>` whose first row has a header matching "Common name".
2. **Expand spans into a grid.** Before reading anything, each table becomes a plain grid of rows and columns: a cell with `rowspan` or `colspan` is copied into every position it covers. After that, column *n* of every row really is column *n*.
3. **Map columns by header text, not position.** `SpeciesScraper::COLUMNS` holds one regex per field. Each table works out its own column indexes from its header row, so the same code handles every page.

   | Field | Matches headers like |
   |---|---|
   | `common_name` | Common name, Common name(s), Common names |
   | `taxonomic_name` | Scientific name, Taxonomy, Binomial, Species |
   | `genus` | Genus (only used when the Species cell is blank or "?") |
   | `image_url` | Image, Picture, Photo |
   | `size` | Size, Max size, Max size (bell diameter), but not "Tank size" |
   | `min_tank_gallons` | Tank size (freshwater fish only, and mostly empty) |
   | `other_remarks` | Remarks, Description, Notes, Care notes |

   A column a table doesn't have becomes `nil`.
4. **Skip rows that don't fit.** A row is used only when it has one cell per header and isn't a single cell spanning the whole width. That drops blank rows and divider rows without special-casing them.
5. **Split genus lists.** On the plant pages, a Species cell that repeats its genus becomes one species per entry, split wherever the genus comes round again, whatever the markup. In each entry, the text before the parentheses is the scientific name, the text inside is the common name(s). The row's picture shows only one of them, so these entries get no picture.
6. **Split common names into aliases.** Commas, semicolons and " or " separate names, except inside parentheses ("Siamese fighting fish (sometimes Betta, esp. US)" stays whole). In genus lists only commas and semicolons do: there "or" joins two adjectives sharing a noun ("Crinkled or ruffled aponogeton"). The first name is `common_name`; the rest are saved as `SpeciesAlias` rows, minus any that just repeat the scientific name.
7. **Clean the values.**
   - Remove footnote markers like `[12]`, `[a]` and `[citation needed]`, and collapse whitespace.
   - Treat "none", "N/A", "?", "-" and "unknown" as blank.
   - Prefix image URLs with `https:` and strip the query string.
   - If a species has no common name, use its scientific name, so the dropdown never shows a blank entry.
   - Skip rows with neither name.
   - Store sizes as the full text (`50 cm (19.5 in)`), exactly as written; the numeric `adult_length_cm` beside it is worked out from that.
8. **Upsert, don't append.** Species are matched on `taxonomic_name` + `preferred_water` + `category` + `common_name` and updated in place, so re-running the seed refreshes the catalog without duplicating anything or breaking tanks that reference it. A species can appear once per water type (Guppy is in both the freshwater and brackish lists). Older seeds stored the whole multi-name cell as `common_name`, so a row is also matched on that, which lets those rows be split into aliases in place. A species that gains a common name, or loses the one it had, is matched on its scientific name, and keeps the common name it had.
9. **Don't erase saved values.** A field that's blank on Wikipedia this time is left out of the update, so it doesn't wipe a value saved earlier. A species with no picture keeps `image_url` blank, and the view shows the placeholder.

All writes happen in one transaction, so a failed run leaves the catalog unchanged.

### When Wikipedia changes again

- **A renamed column:** adjust the matching regex in `COLUMNS`.
- **A new column:** nothing to do, it's ignored.
- **A new list page:** add it to `PAGES` with its water type and category.
- **Fewer species than expected:** usually rows are being skipped by the cell-count check. Print a table's grid (`SpeciesScraper.grid(table)`) and compare row lengths with the header.
- **Odd-looking names** (very long, or several names run together): usually a new cell layout, like the genus lists. Look for the longest `common_name`s after seeding. Worth checking on a copy of the database first (`DATABASE_URL=sqlite3:tmp/copy.sqlite3`), since the seed never deletes species.
- **Debugging:** load one page in `ruby bin/rails console`, then print each table's header row and the cell count per row. Wikipedia asks automated clients to send a descriptive User-Agent, which the scraper does.
