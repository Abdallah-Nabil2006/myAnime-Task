# MyAnime — Professional Flutter Anime App

A production-ready Flutter application powered by the real **Kitsu API**, built with clean architecture, resilient error handling, infinite-scroll pagination, multi-account local authentication, search, and per-user favourites.

> **Allowed Packages Only:** `dio`, `go_router`, `shared_preferences` (no external state management packages).

---

## Features & Architecture

### Implemented Features
- **Resilient Networking (Part A):**
  - Singleton `ApiClient` with centralized `Dio` `BaseOptions` (`baseUrl`, timeouts, and Kitsu `application/vnd.api+json` headers).
  - Null-safe `Anime` model with fallbacks (`N/A` rating, `No description` synopsis, placeholder poster image) and item-level `try/catch` list parsing so one malformed item never crashes the screen.
  - Structured error handling via `ApiException` extracting `errors[0].detail` for Kitsu 400/406 errors (e.g., `page[limit]=25` → `"Limit exceeds maximum page size of 20."`).
  - Sparse fieldsets (`fields[anime]=canonicalTitle,slug,synopsis,averageRating,episodeCount,posterImage`) on every request.
  - Infinite-scroll pagination (20 items/page) with duplicate-request guards, end-of-list detection (`links.next`), bottom loading indicator, `SnackBar` retry on page 2+ errors, and `RefreshIndicator`.
- **Core App Features (Part B):**
  - Multi-account **Sign up / Log in / Log out** backed by `SharedPreferences`, form validation, and `GoRouter` authentication redirects.
  - Real-time **Search** (`filter[text]`) with race-condition protection (`_requestId`) and empty-state feedback.
  - Per-user **Favourites** stored by anime ID (`fav_<username>`), fetched in a **single batch request** (`GET /anime?filter[id]=...`), with immediate removal and Drawer navigation.

### Project Structure
```text
lib/
├── main.dart                         # App entry point & MaterialApp.router
├── core/
│   ├── network/
│   │   ├── api_client.dart           # Singleton Dio client with Kitsu BaseOptions
│   │   └── api_exception.dart        # DioException -> user-friendly ApiException
│   └── router/
│       └── app_router.dart           # Standard GoRoute config & auth redirect
├── models/
│   └── anime.dart                    # Null-safe Anime model & JSON parsing
├── services/
│   ├── anime_service.dart            # Kitsu /anime API requests & pagination
│   ├── auth_service.dart             # Multi-account auth via SharedPreferences
│   └── favourites_service.dart       # Per-user favourite IDs storage
├── pages/
│   ├── login_page.dart               # Login & Sign up screen
│   ├── home_page.dart                # Main grid, search, filter, pagination
│   └── favourites_page.dart          # Batch-loaded favourites grid
└── widgets/
    ├── anime_card.dart               # Reusable anime card with heart toggle
    └── app_drawer.dart               # Navigation drawer & logout

```

---

## Part C: Spot the Problem — go vs push

Setup: `debugPrint("Home: initState")` is in Home's `initState`, and Home and Favourites are normal `GoRoute` pages (no `ShellRoute`).

### 1. Test 1 (`context.go`) — why was the heart updated?
`context.go("/home")` replaces the whole route stack, so the old Home page is disposed and a brand-new one is built. The console prints `"Home: initState"` a second time, `initState` re-runs the initial load, and the favourite IDs are re-read from `SharedPreferences` — so the heart reflects the removal and shows the correct (unfilled) state.

### 2. Test 2 (`context.push` / `pop`) — why is the heart still filled?
`context.push("/fav")` keeps Home alive underneath Favourites in the navigation stack. Popping back only resumes Home instead of rebuilding it, so `initState` does **not** run again — the console shows no new `"Home: initState"` — nothing re-reads the favourites, and Home keeps its old `_favouriteIds` set in its state, so the heart stays filled.

### 3. Which screen is correct, and which shows an old copy?
The Favourites screen is correct: it removed the anime from its own list right away. Home is showing an old copy — its `_favouriteIds` still contains the removed anime's ID, because nothing told Home that the data changed while it was sitting underneath Favourites.

### 4. How to fix Test 2 with only what we know so far?
Reload after coming back: `await context.push('/fav');` and then re-read the favourite IDs from the service and call `setState` (checking `mounted` after the `await`). That is exactly what `_navigateToFav()` in `home_page.dart` already does. What is hard or ugly about it: every place that navigates to Favourites must remember to do this reload, the same code is duplicated at every navigation call, it is easy to forget one, and Home still cannot know if favourites change from anywhere else.

### 5. Would that fix still work with 10 screens showing favourites?
No. With 10 screens, the manual fix does not scale: every screen would need its own reload-after-navigation code on every path that can change favourites, so the refresh logic multiplies (10 screens × every navigation), one forgotten reload means one stale screen, and the same data lives as separate copies in each screen's state. That is exactly the problem a shared state solution (like Riverpod, which we meet in Section 8) solves: one source of truth, and every screen rebuilds automatically when it changes.
