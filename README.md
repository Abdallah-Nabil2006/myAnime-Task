# MyAnime — Professional Flutter Anime App

A production-ready Flutter application powered by the real **Kitsu API**, built with clean architecture, resilient error handling, infinite-scroll pagination, multi-account local authentication, search, and per-user favourites.

> **Allowed Packages Only:** `dio`, `go_router`, `shared_preferences` (no external state management packages).

---

## Demo Video

**[Watch Demo Video (1–2 min)](YOUR_VIDEO_LINK_HERE)**

The recording demonstrates:
- No internet connection → clear error message with a **Retry** button.
- Loading **Upcoming** anime safely with fallbacks (`N/A`, placeholder image, `No description`).
- Searching with no matching results (`No results for "..."`) and clearing search to restore the full list.
- Two separate accounts on the same device maintaining independent favourites lists.

---

## Screenshots

| Login Screen | Home Screen | Upcoming Filter (Fallbacks) |
| :---: | :---: | :---: |
| ![Login Screen](screenshots/login.png) | ![Home Screen](screenshots/home.png) | ![Upcoming Anime](screenshots/upcoming.png) |

| Search (No Results) | Favourites Screen | No Internet + Retry |
| :---: | :---: | :---: |
| ![Search No Results](screenshots/search_empty.png) | ![Favourites Screen](screenshots/favourites.png) | ![No Internet](screenshots/no_internet.png) |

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
