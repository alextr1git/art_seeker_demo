# Art Seeker App – Technical Documentation

This document describes the architecture, project structure, data flow, key modules, conventions, and testing strategy of the Art Seeker demo application.


## Overview
- **Platform:** Flutter (Dart 3.6)
- **Architecture:** Clean Architecture + BLoC
- **DI:** GetIt (`lib/di/app_di.dart`)
- **Navigation:** AutoRoute (`lib/src/navigation/router.dart` + generated `router.gr.dart`)
- **State management:** `bloc` / `flutter_bloc`
- **Networking:** `dio`
- **Codegen/Models:** Freezed + json_serializable
- **Async:** Future/Stream + rxdart (debounce/switchMap)


## Project Layout
- `lib/app.dart` – App widget configuring `MaterialApp.router` with router from DI
- `lib/main.dart` – Entry point; initializes DI and runs `App`
- `lib/di/app_di.dart` – Service locator (GetIt) registrations
- `lib/src/navigation/router.dart` – Route declarations (AutoRoute config)
- `lib/src/data/` – Data and domain models, repos
  - `models/` – Freezed data classes: pagination, previews, details
  - `inputs/` – Request input DTOs
  - `repositories/` – Repository interfaces and implementations
- `lib/src/presentation/` – UI layer by feature
  - `landing/` – Landing screen and animated button
  - `search/` – Search screen, BLoC, widgets, helpers
  - `common/` – UI primitives, constants


## Dependency Injection (GetIt)
- File: `lib/di/app_di.dart`
- Registers:
  - `AppRouter` (singleton)
  - `Dio` (singleton) with base URL `https://api.artic.edu/api/v1` and logging interceptor
  - `ArtRepository` (singleton) implemented by `ArtRepositoryImpl`
- Initialization: `AppDI.initDependencies()` is called in `main()` (and in integration tests when `pumpWidget(App)` is used directly)


## Navigation (AutoRoute)
- File: `lib/src/navigation/router.dart`
- Routes:
  - `LandingRoute` – `/`
  - `SearchRoute` – `/search`
  - `DetailsRoute` – `/details`
- Navigation from BLoC is performed by injecting `AppRouter` into BLoC (no BuildContext dependency inside business logic).
- Example: in `SearchBloc._onSearchResultSelected()` pushing `DetailsRoute` with `artId`.


## Data Layer
- `lib/src/data/models/pagination/pagination.dart`
  - `Pagination` and `PaginatedResponse<T>` via Freezed.
- `lib/src/data/models/preview/art_preview.dart`
  - Fields include `imageId` and derived getter `previewImageUrl`.
- `lib/src/data/repositories/art_repository.dart`
  - Abstract interface exposing `searchArtPreviews(...)` and `fetchArtDetails(...)`.
- `lib/src/data/repositories/art_repository_impl.dart` (not shown above, but wired in DI)
  - Concrete implementation using `Dio`.


## Search Feature (BLoC)
- Files:
  - `lib/src/presentation/search/bloc/search_bloc.dart`
  - `lib/src/presentation/search/bloc/search_event.dart`
  - `lib/src/presentation/search/bloc/search_state.dart`
  - `lib/src/presentation/search/bloc/search_pagination_state.dart`
- Key logic:
  - Debounced query stream using rxdart (`debounceTime` + `switchMap`).
  - Emits `SearchLoading` then `SearchSuccess` or `SearchFailure`.
  - Pagination handled by `SearchScrollEvent` and `SearchPaginateEvent`.
  - Selection triggers `DetailsRoute` navigation from within the BLoC.
- UI:
  - `lib/src/presentation/search/ui/search_screen.dart` – provides `SearchBloc`
  - `lib/src/presentation/search/ui/search_content.dart` – composes `SearchBarWidget` and `SearchPreviewWidget`
  - `lib/src/presentation/search/ui/widgets/search_bar_widget.dart` – uses `SearchAnchor`/`SearchBar`. On blur, it updates suggestions/history via `SearchBarHelper`.
  - `lib/src/presentation/search/ui/widgets/search_states_widgets/search_preview_widget.dart` – chooses state widget
  - `lib/src/presentation/search/ui/widgets/search_states_widgets/search_success_widget.dart` – list of results (with image, title, subtitle) and pagination footer


## Landing Screen
- File: `lib/src/presentation/landing/ui/landing_content.dart`
- Tapping `AnimatedContinueButton` navigates to search via `router.replaceNamed(AppConstants.SEARCH_ROUTE)`.
- Carousel background plus overlay, central call-to-action.


## Animations
- Button component: `lib/src/presentation/landing/ui/animated_continue_button.dart`
  - Hover/press scaling via `AnimationController`
  - Animated gradient “ring” + soft glow using `SweepGradient` + `RadialGradient`
  - Continuous rotation controller for gradient
- Shared constants/helpers: `lib/src/presentation/landing/const/landing_animations_const.dart`
  - Timings, bounds, deltas, gradient palette and stops
  - Helper functions: `landingAnimMod`, `landingGlowOpacity`, `landingBorderPad`, `landingSpinSpeed`, `landingSpinRadians`, etc.


## Constants
- App-level: `lib/src/presentation/common/constants/app_constants.dart`
  - Debounce durations, page limits, route constants, scroll thresholds, etc.
- Dimensions: `lib/src/presentation/common/constants/dimens.dart`
- Animation constants: `lib/src/presentation/landing/const/landing_animations_const.dart`


## Error Handling
- Search:
  - Errors during fetch yield `SearchFailure` and an `ErrorScreen` placeholder.
- Images:
  - `Image.network` specifies `errorBuilder` to show a fallback icon when an image fails to load.


## Testing
### Unit tests
- Location: `test/`
- Example:
  - `test/search_bloc_images_fetch_test.dart` – verifies `SearchBloc` emits loading → success and checks `ArtPreview.previewImageUrl`; also tests that selecting a result triggers `DetailsRoute` with the expected `artId` (via a test router).
- Mocks:
  - `test/mocks/mocked_repository.dart` – `FakeArtRepository` returning deterministic data.
  - `test/mocks/mocked_router.dart` (if present) – test router scaffolding.
- Run:
  - `flutter test`

### Integration tests
- Location: `integration_test/`
- Example:
  - `integration_test/search_flow_test.dart` – launches the app, navigates to search, searches for “Van Gogh”, awaits results, re-opens suggestions/history and asserts that the query appears there.
- Setup:
  - Ensure `integration_test` added to `dev_dependencies` in `pubspec.yaml`.
- Run (typical):
  - `flutter test integration_test` (or use `flutter drive` for device-specific runs)


## Build & Run
- Devices: iOS/Android, macOS (desktop), Chrome (web) as available
- Commands:
  - Run unit tests: `flutter test`
  - Run integration tests: `flutter test integration_test`
  - Launch app: `flutter run` (select device)


## Code Generation
- Freezed/json_serializable generated files live alongside their sources (e.g., `*.freezed.dart`, `*.g.dart`).
- Regenerate after model changes:
  - `flutter pub run build_runner build --delete-conflicting-outputs`


## Linting & Style
- Lints defined in `analysis_options.yaml`.
- Conventions:
  - One file = one widget where possible (`common` has shared widgets/constants).
  - Prefer small, composable widgets and clear separation by feature directory.
  - Keep BLoC free of BuildContext; inject dependencies via constructors.


## Environment & Config
- Base URL and `Dio` configured in `AppDI`.
- Add environment-specific setups by parameterizing `AppDI.initDependencies()` (e.g., swapping repository with a fake for integration tests).


## Extending the App
- Add features by creating a new module under `lib/src/presentation/<feature>` with its BLoC, UI widgets, and any helpers.
- Register routes in `router.dart` and re-run code generation if route annotations change.
- Add repo methods to `ArtRepository`, implement in `ArtRepositoryImpl`, and inject via DI.


## Known Considerations
- Integration tests currently use live `Dio` unless you override DI for a fake repository in the test. For fully deterministic tests, register a fake repo in `AppDI` during test setup.
- Hover effects are only visible on desktop/web pointer devices.
