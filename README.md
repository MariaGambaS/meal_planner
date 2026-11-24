# MealPlanner 🍽️

A Flutter app for people who live together (roommates, couples, families) to share **one weekly meal plan**. Anyone in the household adds recipes to a day, and the app builds **one shared grocery list** from the planned meals. Checking an item at the store checks it for everyone in real time.

Everything runs for free: [TheMealDB](https://www.themealdb.com/) public test API + Firebase **Spark plan** (no billing).

---

## Features

- 🔐 **Auth** — email/password and Google sign-in, with a splash + redirect flow.
- 🏠 **Households** — create one or join with a 6-character invite code; shared in real time.
- 🔎 **Explore recipes** — categories, debounced search, "Surprise me" random, and a recipe detail with ingredients, steps and a YouTube link. Responses are cached locally (Hive) so they open offline.
- 📅 **Weekly plan** — Monday–Sunday with breakfast / lunch / dinner slots, who added each meal, week navigation, and swipe-to-remove with undo.
- 🛒 **Grocery list** — automatically merged and categorized from the week's meals, with shared check marks, a progress bar, and share-as-text.
- ❤️ **Favorites** — save recipes to your own list.
- 🎨 **Light / dark / system theme**, Material 3.

---

## Tech stack

| Concern | Choice |
|---|---|
| State management | `flutter_riverpod` |
| Routing | `go_router` (`StatefulShellRoute` for the bottom nav) |
| HTTP | `dio` (interceptor: logging, timeouts, error mapping) |
| Auth | `firebase_auth`, `google_sign_in` |
| Database | `cloud_firestore` (offline persistence on) |
| Local cache | `hive` / `hive_flutter` |
| Sharing | `share_plus` |
| Images | `cached_network_image` |
| Animations | `animations`, `flutter_animate`, `shimmer` |
| Tests | `flutter_test`, `mocktail`, `fake_cloud_firestore` |

---

## Getting started

### Prerequisites
- Flutter SDK (3.44+) and Dart 3.12+
- A Chrome browser (the app is developed and run on Flutter **web**)

### Run it

```bash
flutter pub get
flutter run -d chrome
```

Firebase is already configured for this repo (`lib/firebase_options.dart` and
`android/app/google-services.json` are committed), so teammates only need to
`pub get` and run.

> **Running on Android?** Add your machine's debug **SHA-1** to the Firebase
> Android app (Project settings → your app → Add fingerprint) so Google
> Sign-In works, then re-download `google-services.json`. Email/password works
> without this.

### Firestore security rules

The rules live in `firestore.rules`. Deploy them with:

```bash
firebase deploy --only firestore:rules
```

---

## Architecture

Three layers per feature. Screens never call Dio or Firestore directly.

```
lib/
  main.dart            # init Firebase + Hive, ProviderScope
  app.dart             # MaterialApp.router + theme
  core/
    router/            # go_router config, transitions, auth redirect
    theme/             # colors, light/dark theme, theme mode
    network/           # dio client, Failure
    utils/             # week id, ingredient normalizer, invite code
    widgets/           # shared widgets (error, empty, shimmer, nav shell)
  features/
    auth/        data/ domain/ presentation/
    household/   data/ domain/ presentation/
    recipes/     data/ domain/ presentation/
    plan/        data/ domain/ presentation/
    grocery/     data/ domain/ presentation/
    favorites/   data/ domain/ presentation/
    settings/    presentation/
```

```mermaid
flowchart TD
    UI[Presentation<br/>screens + Riverpod providers] --> REPO[Domain<br/>repository interfaces + models]
    REPO --> DATA[Data<br/>repository implementations]
    DATA --> DIO[Dio → TheMealDB]
    DATA --> HIVE[Hive cache]
    DATA --> FS[(Cloud Firestore)]
    DATA --> AUTH[Firebase Auth]
```

### Data model (Firestore)

```mermaid
erDiagram
    USERS ||--o{ FAVORITES : has
    HOUSEHOLDS ||--o{ PLAN_ENTRIES : contains
    HOUSEHOLDS ||--o{ MANUAL_ITEMS : contains
    HOUSEHOLDS ||--o{ GROCERY_CHECKS : contains
    USERS }o--|| HOUSEHOLDS : "member of"
    INVITE_CODES }o--|| HOUSEHOLDS : "points to"

    USERS { string displayName string email string householdId }
    HOUSEHOLDS { string name string ownerId string inviteCode array memberIds }
    PLAN_ENTRIES { string weekId timestamp date string slot string mealName }
    MANUAL_ITEMS { string weekId string name string measure }
    GROCERY_CHECKS { bool checked string checkedByName timestamp updatedAt }
```

The grocery list is built client-side by a pure Dart class,
`GroceryListBuilder`: it normalizes ingredient names, groups duplicates,
merges measures (summing same-unit numbers, otherwise listing them),
and assigns an aisle category.

---

## Testing

```bash
flutter test
```

Covered: `GroceryListBuilder` (grouping, measures, categories), TheMealDB DTO
parsing (ingredients 1–20, null `meals`), the invite-code generator, the ISO
week helper, form validation, and repository behavior with
`fake_cloud_firestore` (household, plan).

---

## Screenshots

_Add screenshots here:_

| Plan | Explore | Grocery |
|---|---|---|
| _(screenshot)_ | _(screenshot)_ | _(screenshot)_ |
