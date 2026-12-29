# Eduvia Mobile — Architecture Rules

> These rules are **mandatory** for every developer and AI agent working in this repository.
> They are derived 1:1 from the `atlashub_mobile` app. If a rule here conflicts with a convenient shortcut, the rule wins.
> The `auth` feature is the canonical reference implementation.

---

## 1. Stack (fixed)

| Concern | Package | Rule |
| --- | --- | --- |
| State management | `flutter_bloc` | `Bloc` for event-driven workflows, `Cubit` for simple app-wide state. **No Riverpod, Provider, GetX, or `setState` for business state.** |
| Dependency injection | `get_it` (`sl`) | Constructor injection only. Never call `sl<T>()` inside domain or data classes. |
| Result handling | `fpdart` | Repositories/use cases return `Either<Failure, T>`. Never throw across the domain boundary. |
| HTTP | `dio` | Only inside `core/network` and feature `data/datasources`. |
| Secure storage | `flutter_secure_storage` | Only through `SecureStorageService`. |
| Routing | `go_router` | Typed path constants in `router/paths`. No hard-coded path strings. |
| Fonts | `google_fonts` | Only inside `core/theme`. |
| Native Google Auth | `google_sign_in` | Only inside `features/auth/data/datasources/google_auth_data_source.dart`; requires `AppConfig.googleWebClientId` (`serverClientId`) on Android. |
| IDs | `uuid` | — |

Adding a new package requires a reason; add it to the table above in the same change.

---

## 2. Top-Level Folder Layout

```
lib/
├── main.dart                     # Composition root ONLY
├── core/                         # Shared, feature-agnostic infrastructure
│   ├── common/
│   │   ├── cubits/<name>/        # App-wide cubits (e.g. app_user)
│   │   ├── entities/             # Shared business entities (e.g. User)
│   │   ├── utils/                # Pure helpers (e.g. show_snackbar)
│   │   └── widgets/              # Shared, feature-agnostic widgets (loader, loading_screen, app_logo)
│   ├── config/                   # app_config.dart (API base URL, constants)
│   ├── device/                   # Device services (fingerprint)
│   ├── di/                       # service_locator.dart + core_injection.dart (shared infra ONLY)
│   ├── error/                    # exceptions.dart (data) + failures.dart (domain)
│   ├── network/                  # api_client, api_response, api_exception_mapper
│   ├── storage/                  # secure_storage_service
│   ├── theme/                    # theme, app_pallet (web tokens), app_radius, app_button_styles, app_input_styles
│   └── usecase/                  # usecase.dart (shared Usecase contract + NoParams)
├── features/
│   └── <feature>/
│       ├── domain/
│       │   ├── entities/
│       │   ├── repository/       # abstract interface classes
│       │   └── usecases/
│       ├── data/
│       │   ├── datasources/      # *_remote_data_source.dart, *_local_data_source.dart
│       │   ├── models/           # extend/map to domain entities, own fromJson
│       │   └── repository/       # *_repository_impl.dart
│       ├── presentation/
│       │   ├── bloc/             # <feature>_bloc.dart, _event.dart, _state.dart (part files)
│       │   ├── pages/            # Route-level screens, *_page.dart (composition only)
│       │   ├── validators/       # Pure form validators (mirror web zod schemas)
│       │   └── widgets/          # Feature-specific reusable components
│       └── di/
│           └── <feature>_injection.dart
├── router/
│   ├── paths/                    # One <area>_paths.dart per product area
│   ├── app_router.dart           # Route graph + auth redirects
│   ├── app_navigation_shell.dart # Tab layout (bottom NavigationBar)
│   ├── app_route_placeholder_page.dart
│   └── auth_refresh_notifier.dart
assets/branding/                  # App icon + logo assets only
test/                             # Mirrors lib/ intent: theme, router, models, blocs
```

- **A feature may omit layers it does not need** (e.g. `splash` is presentation-only, `profile` has no presentation yet), but the layers it has must use the names above.
- Do **not** invent new top-level folders under `lib/` or `lib/core/` without updating this document.
- Do **not** create generic buckets like `utils/`, `helpers/`, `services/`, `models/`, `screens/`, `views/` at the top level or inside features.
- Approved shared sub-directories inside `core/common/`:
  - `core/common/cubits/active_lesson_session/` (persistent LiveKit call session across navigation)
  - `core/common/widgets/eduvia_data_table/` (Web-parity full-width paginated DataTable kit)
  - `core/common/widgets/` parity primitives: `eduvia_data_view_toggle.dart`, `eduvia_data_card.dart`, `eduvia_page_header_row.dart`, `eduvia_drawer.dart`, `eduvia_draggable_sheet.dart`, `eduvia_popover_card.dart`, `floating_lesson_session_bar.dart`.

---

## 3. Layer Dependency Rules (DDD / Clean Architecture)

```
presentation ──▶ domain ◀── data
        └──────── core ────────┘
```

1. **Domain** depends only on Dart, `fpdart`, `core/error`, `core/usecase`, `core/common/entities`. It must **not** import Flutter, Dio, models, data sources, or presentation.
2. **Data** implements domain repository contracts and is the **only** layer that imports Dio, `ApiClient`, `SecureStorageService`, and JSON parsing. Data sources throw `ServerException`; repositories catch it and return `Left(Failure(...))`.
3. **Presentation** talks to **use cases** (or a repository interface via a Bloc where Atlas Hub does so, e.g. `ProfileRepository` in `AuthBloc`). It must **not** call data sources, `ApiClient`, or Dio directly.
4. **Features must not import other features' `data` or `presentation` layers.** Cross-feature needs go through a domain contract (repository interface / use case) or through `core/common` (shared entity/cubit).
5. `core` must **not** import from `features` or `router`.
6. `router` may import feature `presentation/pages` and `presentation/bloc` only.

---

## 4. Naming & File Rules

| Item | Rule | Example |
| --- | --- | --- |
| Files | `snake_case.dart`, one primary public class per file | `login_page.dart` |
| Page | `<Name>Page` in `presentation/pages/<name>_page.dart` | `SignUpPage` |
| Widget | `presentation/widgets/<name>.dart` | `auth_layout.dart` |
| Bloc | `<feature>_bloc.dart` + `part '<feature>_event.dart'` + `part '<feature>_state.dart'` | `auth_bloc.dart` |
| States/events | `sealed class` hierarchies, `final class`/`class` variants | `AuthState` |
| Use case | One class per file in `domain/usecases`, implements `Usecase<Success, Params>`, `Params` class in the same file | `login.dart` |
| Repository | Interface: `abstract interface class <Name>Repository` in `domain/repository`; impl: `<Name>RepositoryImpl` in `data/repository` | — |
| Data source | `<Name>RemoteDataSource` / `<Name>LocalDataSource` | — |
| Model | `<Name>Model` in `data/models`, owns `fromJson` | `UserProfileModel` |
| Injection | `setup<Feature>Dependencies()` in `features/<feature>/di/<feature>_injection.dart` | `setupAuthDependencies()` |
| Paths | `abstract final class <Area>Paths` with `static const` strings | `ClassroomsPaths` |

- **Imports:** always absolute `package:eduvia_mobile/...`. No relative imports.
- **Directory name plurality is intentional and must be preserved:** domain/data use `repository` (auth) — keep consistent within a feature; `profile` currently uses `repositories`. When creating a **new** feature use `repository`.
- Every public class that is not self-explanatory gets a `///` doc comment. Existing comments must never be removed unless the code they describe is removed.

---

## 5. Dependency Injection

- `sl` (`core/di/service_locator.dart`) is the single `GetIt.instance`.
- `core/di/core_injection.dart` registers **only** genuinely shared infrastructure (secure storage, uuid, device fingerprint, `ApiClient`, `AppUserCubit`).
- Each feature owns its registrations in `features/<feature>/di/<feature>_injection.dart`.
- `main.dart` calls `setupCoreDependencies()` first, then each feature's `setup…Dependencies()` in dependency order (`profile` before `auth`).
- Registration types: data sources, repositories, and use cases → `registerLazySingleton`; Blocs → `registerFactory`; app-wide Cubits → `registerLazySingleton`.
- Register repositories by their **interface type**: `registerLazySingleton<AuthRepository>(...)`.

---

## 6. Authentication, Protection & Routing

- `AuthBloc` owns the session workflow (`AuthInitial`, `AuthLoading`, `Authenticated`, `Unauthenticated`, `DeviceVerificationPending`). `AppUserCubit` owns the app-wide authenticated `User`.
- `main.dart` creates `AuthBloc` and fires `AuthStarted` once, builds `AppRouter(authBloc: ...)`, and provides `AppUserCubit` + `AuthBloc` above `MaterialApp.router`.
- **All route protection lives in `AppRouter._redirect`.** Pages never check auth themselves.
  - `AuthInitial` → `/splash`; `AuthLoading` → no redirect (so in-flight actions don't unmount the page).
  - `Authenticated` → leaves splash / public auth / device-verification and goes to `/home`.
  - `Unauthenticated` → anything that is not a public auth path goes to `/login`.
  - `DeviceVerificationPending` → `/device-verification`.
- Public (unauthenticated) paths are the `_publicAuthPaths` set. Adding a public screen means adding it to that set **and** to `AuthPaths`.
- `AuthRefreshNotifier` re-runs redirects on every `AuthBloc` state change; it is the router's `refreshListenable`.
- Tokens live only in `SecureStorageService`. `ApiClient` attaches the bearer token; it logs only in debug mode and **must redact** `password`, `accessToken`, `refreshToken`, `authorization`.
- Logout always clears local session and `AppUserCubit` even if the server call fails.

### Route graph rules

- Authenticated app = one `StatefulShellRoute.indexedStack` rendered by `AppNavigationShell` (bottom `NavigationBar`). **One `StatefulShellBranch` per tab, each with its own `navigatorKey`.**
- Tabs (index order): **Home `/home`**, **Classrooms `/classrooms`**, **Assessments `/assessments`**, **Progress `/progress`**, **More `/more`**.
- Tab order in `AppRouter` branches and `NavigationBar` destinations **must match**.
- Detail routes are nested under their tab root using `<Area>RouteSegments` (relative segment) while `<Area>Paths` holds the absolute path.
- Every route has a `name` (camelCase) and uses a path constant from `router/paths`.
- Until a feature page exists, a route uses `AppRoutePlaceholderPage(title: ...)`. Replace it in place when the real page is built.
- Full-screen flows outside the tabs (splash, auth) are top-level `GoRoute`s declared **before** the shell.

---

## 7. Styling System, Theme & UI Rules

### 7.1 The styling source of truth is the WEB app
Eduvia mobile **copies Atlas Hub's folder structure but NOT its styling**. Styling is derived from `eduvia-web` (`src/index.css`, shadcn "base-vega" / mist, `src/shared/ui/*`):

- **Colors** — `AppPallet` (`core/theme/app_pallet.dart`) is a `ThemeExtension` whose `light` / `dark` sets are the web `:root` / `.dark` CSS variables converted from OKLCH. Token names equal web names (`background`, `foreground`, `card`, `primary`, `primaryForeground`, `secondary`, `muted`, `mutedForeground`, `accent`, `destructive`, `border`, `input`, `ring`). Read them with `context.pallet`.
- **Light + dark** — both themes exist (`AppTheme.lightThemeMode`, `AppTheme.darkThemeMode`) and `MaterialApp.router` uses `ThemeMode.system`, exactly like the web's default `system` theme.
- **Typography** — Inter for body/labels, Roboto Slab for headings (web `--font-sans` / `--font-heading`). Page headings = `displaySmall` (web `text-3xl font-semibold tracking-tight`); descriptions = `bodyMedium`; field labels = `labelMedium`; eyebrow = `labelSmall`; buttons/links = `labelLarge`.
- **Radii** — `AppRadius` mirrors `--radius` (0.5rem) scale. Buttons/inputs/alerts use `AppRadius.lg`.
- **Components** — buttons, inputs and alerts replicate the web `button.tsx`, `input.tsx`, `alert.tsx` variants.
- **When the web design tokens change, update `app_pallet.dart` / `theme.dart` in the same change.** Never invent mobile-only tokens.

### 7.2 Theme rules
- **All colors come from `context.pallet`** (or `AppPallet.light/dark` inside `core/theme`). No `Color(0x…)` or `Colors.*` in features/widgets (only `AppPallet.transparent`).
- **All text styles come from `Theme.of(context).textTheme`.** No inline `GoogleFonts` outside `core/theme`.
- Buttons use the theme: `FilledButton` (default), `OutlinedButton` (outline), `TextButton` (ghost). Extra variants via `context.buttonStyles.<variant>` (`defaultStyle`, `secondary`, `outline`, `ghost`, `destructive`, `link`). Never restyle buttons ad hoc.
- Inputs use `context.inputStyles.<variant>` (`underlined`, `outlined` = web default, `pill`) or the theme default.
- New style families are added as a `ThemeExtension` in `core/theme` with `copyWith` + `lerp`, registered in `AppTheme._build`.

### 7.3 Reusable components (MANDATORY)
**Always build and reuse components; never rebuild the same UI inline in a page.**

1. Before writing UI, look for an existing component (`features/<feature>/presentation/widgets`, then `core/common/widgets`). Reuse or extend it (add a parameter/variant) instead of copying it.
2. If a piece of UI appears — or will plausibly appear — a second time (field, button, header, divider, card, list tile, banner, empty state…), extract it into a widget **first**.
3. Pages are **composition only**: they assemble components, hold form controllers/keys, and dispatch events. No styling decisions, repeated layout or duplicated blocks inside pages.
4. Components take data and callbacks through constructor parameters, are `const`-constructible, and contain no business logic or Bloc access (the page reads Bloc state and passes values down).
5. A component used by **one** feature lives in that feature's `presentation/widgets`; used by **two or more** features → move it to `core/common/widgets`.
6. One public component per file, named for what it is (`auth_field.dart` → `AuthField`).

**Auth component kit** (`features/auth/presentation/widgets`) — every auth screen is built from these:
`AuthLayout` (logo header + scrollable constrained column), `AuthFormHeader` (eyebrow/title/description), `AuthField` (label + icon + obscure toggle), `AuthButton` (primary/outline + loading state), `AuthGoogleButton` (standard Google Identity branded button), `AuthDivider`, `AuthErrorBanner`, `AuthFooterLink`, `OtpCodeField`. Shared brand marks live in `core/common/widgets` (`AppLogo`, `GoogleLogo`). Validators live in `presentation/validators/auth_validators.dart`. New auth screens must reuse these and add new shared pieces here.

### 7.4 Other UI & Rendering Stability Rules
- Unauthenticated screens **must** be built on `AuthLayout`.
- Blocking loading states use `LoadingScreen` (full screen, branded) or `Loader` (inline, wrapped in `RepaintBoundary` so ticker animations stay isolated from parent semantics boundaries); in-button loading uses `AuthButton.isLoading`. Don't hand-roll `CircularProgressIndicator` screens.
- User feedback uses `showSnackBar` from `core/common/utils`; inline form errors use `AuthErrorBanner` + field validators.
- Logo: always `AppLogo` (web logo asset), never a raw `Image.asset`.
- **Semantics & Layout Pipeline Safety (`!semantics.parentDataDirty` prevention — MANDATORY):**
  1. Never set `Size.fromHeight(h)` (`width: double.infinity`) inside shared `ButtonStyle.minimumSize` — always use `Size(0, h)` (`heightOnly`) so inline `Row`/`Wrap` buttons never receive infinite minimum width constraints.
  2. Never place multi-badge clusters or text alongside `Spacer()` inside an unconstrained horizontal `Row` — wrap variable-width content in `Expanded` + `Wrap` (with `TextOverflow.ellipsis` where single-line is desired) so narrow viewports (`360dp`) or enlarged text scales never throw `RenderFlex overflowed`.
  3. Wrap indeterminate loading indicators in `RepaintBoundary`, use `MergeSemantics` rather than bare `Semantics(liveRegion: true)` inside dynamically rebuilt banners, and always isolate `CustomPaint` interactive surfaces with `RepaintBoundary`.
  4. Never call `setState` synchronously during `build`, `layout`, or `paint`, and cover new screens/components with widget tests that enable `tester.ensureSemantics()` at phone dimensions (`360x780`).

---
## 8. Networking & Errors

- Base URL only in `core/config/app_config.dart` (`https://api.eduvia.name.ng`). Never hard-code URLs elsewhere.
- Endpoints match the Eduvia backend (`/auth/login`, `/auth/verify-otp`, `/auth/resend-otp`, `/auth/refresh`, `/auth/google/native`, `/logout`, `/me`).
- Backend error responses follow `{ success: false, error: { code, message, details? } }` and are parsed into `ServerException` via `mapDioException`.
- Data sources wrap calls: `try { ... } on ServerException { rethrow; } on FormatException … on DioException catch (e) { throw mapDioException(e); }`.
- Repositories convert `ServerException` → `Failure` (`left(Failure(message))`). Presentation shows `failure.message`.
- Do not add user-facing strings that reference another product ("AtlasHub"). The product name is **Eduvia**.

---

## 9. State Management Rules

- Bloc events/states are immutable (`@immutable`/`const` constructors).
- Pages read state with `BlocBuilder`/`BlocConsumer`; side effects (snackbars, navigation) go in `listener`, never in `builder`.
- Navigation from pages uses `context.go` / `context.push` with `*Paths` constants. Auth-driven navigation is **never** done manually; the router redirect handles it by reacting to `AuthBloc`.
- A Bloc must be disposed by its owner (`main.dart` for `AuthBloc`; `BlocProvider` for feature blocs).

---

## 10. Native / Branding Assets

- App icon source files live in `assets/branding/` (`eduvia_icon.png`, `eduvia_icon_ios.png`, `eduvia_icon_foreground.png`). Generate platform icons with `dart run flutter_launcher_icons`; never hand-edit `mipmap-*` / `AppIcon.appiconset`.
- Native splash: Android `drawable*/launch_background.xml` + `values/splash_colors.xml` (`splash_background`), iOS `LaunchScreen.storyboard`. The splash background must equal the palette `background` (white in light, `#090B0C` in dark via `values-night/splash_colors.xml`).
- The in-app splash is `SplashPage` (`features/splash`), shown on `/splash` until `AuthBloc` resolves.
- Display name is `Eduvia` on both platforms.

---

## 11. Testing Rules

- `flutter analyze` must be clean and `flutter test` green before every commit.
- Tests live in `test/`. Add tests appropriate to the change: theme variants, router paths, model parsing, use cases, Blocs, widgets.
- Do not delete or weaken existing tests to make a change pass.

---

## 12. Adding a Feature — Checklist

1. `features/<feature>/domain`: entities, `abstract interface class` repository, one use case per action.
2. `features/<feature>/data`: models (`fromJson`), remote/local data sources, `*RepositoryImpl`.
3. `features/<feature>/di/<feature>_injection.dart` → `setup<Feature>Dependencies()`; call it from `main.dart`.
4. `features/<feature>/presentation`: Bloc/Cubit (`part` files), pages, widgets.
5. Add/extend `router/paths/<area>_paths.dart`; register the route in `AppRouter` (replace the placeholder).
6. Tests for the new domain/data/bloc/router surface.
7. Run `flutter analyze` and `flutter test`.

---

## 13. Documentation, File Size & Cross-Platform Parity Rules

### 13.1 Detailed Header Comments (MANDATORY)
Every new or modified `.dart` file must begin with a `///` header comment explaining:
- **Purpose:** why the file exists.
- **Responsibilities:** what it owns.
- **Non-responsibilities:** what it delegates elsewhere.
- **Collaborators:** key Blocs/Cubits, use cases, repositories, or child widgets.

Existing comments must never be deleted unless the code they describe is removed.

### 13.2 File Size Cap (No God Files)
- Target **≤ 250 lines** per file; hard cap **~400 lines**. Split any touched oversized file into focused sibling widgets/helpers in the same phase.

### 13.3 No Hardcoded Values & Web Source of Truth
- Never hardcode pagination limits (e.g. `take = 30`), URLs, country codes, or role labels.
- **Eduvia Web is the source of truth** for UI layout and behaviour; verify every mobile change against `eduvia-backend/docs/12-web-mobile-parity.md`.

### 13.4 Git Commit Workflow Rule
- **Commit all completed code and rule edits in mini chunks immediately before running `flutter analyze`, `flutter test`, or builds.**

---

## 14. Prohibited (Quick Reference)

- ❌ Riverpod/Provider/GetX, `freezed`/`json_serializable` codegen (not part of the Atlas Hub-derived stack).
- ❌ Direct `Dio`/`ApiClient` use in presentation or domain.
- ❌ Hard-coded colors, fonts, URLs, or route strings.
- ❌ Copying Atlas Hub styling (palette, fonts, radii) — styling comes from the web app.
- ❌ Rebuilding a field/button/header/banner inline in a page instead of reusing (or extracting) a component.
- ❌ Auth checks inside pages or widgets.
- ❌ Cross-feature imports of `data`/`presentation`.
- ❌ `core` importing `features`/`router`.
- ❌ Business logic in `main.dart`, pages, or widgets.
- ❌ New top-level folders under `lib/` or `lib/core/` not listed in section 2.
- ❌ Relative imports.
