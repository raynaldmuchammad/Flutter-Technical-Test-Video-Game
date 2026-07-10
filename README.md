# PS5 Games — Latest Releases Browser

A Flutter app that lists the latest released PlayStation 5 games (via the
[RAWG Video Games Database API](https://api.rawg.io/docs/)) and lets you
drill into a game for more details. Built as a take-home engineering
assessment, with an emphasis on clean architecture, testability, and
maintainability.

## Features

- 📃 Paginated list of the latest PS5 games released in the last 12 months (name, release date, background image, Metacritic score)
- ♾️ Infinite scroll — the next page loads automatically as you approach the bottom
- 🔄 Pull-to-refresh
- 🎮 Detail screen: description, genres, platforms, developers, publishers, and screenshots
- 🎨 Material 3 UI with light/dark theme support
- 🧪 Unit tests for use cases, repository, models, and Cubits

## Architecture

This project follows **Clean Architecture**, split into three layers per
feature, plus a `core/` module of cross-cutting concerns:

```
lib/
├── core/                     # Shared, feature-agnostic building blocks
│   ├── constants/            # API endpoints, keys, platform ids
│   ├── error/                # Failure (domain) & Exception (data) types
│   ├── network/              # Dio client wrapper + connectivity check
│   ├── usecases/             # Generic UseCase<Type, Params> contract
│   └── utils/                # Date range helper, etc.
│
├── features/games/
│   ├── domain/                       # Pure Dart, no Flutter/Dio imports
│   │   ├── entities/                 # Game, GameDetail, PaginatedGames
│   │   ├── repositories/             # GamesRepository (abstract contract)
│   │   └── usecases/                 # GetLatestPs5Games, GetGameDetail
│   │
│   ├── data/                         # Talks to the outside world
│   │   ├── models/                   # GameModel/GameDetailModel (JSON <-> entity)
│   │   ├── datasources/              # GamesRemoteDataSource (Dio/RAWG)
│   │   └── repositories/             # GamesRepositoryImpl (maps Exceptions -> Failures)
│   │
│   └── presentation/                 # Flutter UI
│       ├── cubit/                    # GamesListCubit, GameDetailCubit (+ States)
│       ├── pages/                    # GamesListPage, GameDetailPage
│       └── widgets/                  # GameListItem, MetacriticBadge, ErrorView
│
├── injection/injection_container.dart  # GetIt service locator (DI)
└── main.dart
```

**Dependency rule:** `presentation` → `domain` ← `data`. The domain layer
never imports Flutter, Dio, or anything data-layer-specific — it only
defines contracts (`GamesRepository`) and business rules (`UseCase`s). This
is what makes the Cubits and use cases trivially unit-testable without ever
touching the network, and lets the data source or even the entire API be
swapped later (e.g. add local caching, or migrate off RAWG) without
touching a single line of UI or business logic.

### State management: Cubit (flutter_bloc)

Two Cubits, each with a single responsibility:

- **`GamesListCubit`** — owns pagination state (`currentPage`, `hasNextPage`,
  accumulated `games` list) and exposes `fetchFirstPage()`, `refresh()`, and
  `fetchNextPage()`. A plain Cubit (rather than a full `Bloc`) is used
  because interactions are simple imperative calls with no need for event
  stream transformers (debounce/throttle) — Bloc's extra ceremony wouldn't
  buy anything here.
- **`GameDetailCubit`** — owns the detail screen's single async fetch.

State is modeled as one immutable class per feature (`GamesListState`,
`GameDetailState`) with a `status` enum, rather than a sealed class per
status. This makes "loading more while already showing data" trivial to
express (`status == loadingMore && games.isNotEmpty`) without the UI having
to merge two disjoint state types.

### Error handling

- Data sources throw `ServerException` / `ParsingException`.
- `GamesRepositoryImpl` catches these and returns `Either<Failure, T>`
  (using `dartz`), converting them into domain-level `Failure`s
  (`ServerFailure`, `NetworkFailure`, `ParsingFailure`, `UnknownFailure`).
- Connectivity is checked *before* hitting the network, so a `NetworkFailure`
  is returned immediately when offline instead of waiting for a timeout.
- Cubits never see exceptions — they pattern-match on `Either` via `.fold()`
  and emit the appropriate state.

### Dependency Injection

[`get_it`](https://pub.dev/packages/get_it) is used as a simple service
locator, wired up once in `injection/injection_container.dart` and
initialized in `main()`. Cubits are registered as **factories** (fresh
instance per screen) while data sources/repositories/use cases are
**lazy singletons**.

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.22+ (Dart 3.3+)
- A configured emulator/simulator, or a physical device with USB debugging enabled
- Run `flutter doctor` to confirm your environment is ready

### Setup

```bash
git clone <your-fork-url>
cd ps5_games_app
flutter pub get
```

### API Key

The app ships with the RAWG API key provided in the assignment as a
default, so it works out of the box. To use your own free key from
https://rawg.io/apidocs instead, run with `--dart-define`:

```bash
flutter run --dart-define=RAWG_API_KEY=your_key_here
```

### Run

```bash
flutter run                 # runs on the first connected/booted device
flutter devices             # list available devices/simulators
flutter run -d chrome       # run in a browser, for quick UI iteration
```

### Debug

- **VS Code / Android Studio:** open the project, set a breakpoint, and
  press F5 / the Debug ▶ button — standard Flutter debugging works as-is
  (hot reload with `r`, hot restart with `R` in the terminal runner).
- **DevTools:** `flutter run` prints a DevTools URL you can open in a
  browser for widget inspector, network, and performance profiling.

### Test

```bash
flutter test                          # run all unit tests
flutter test --coverage               # generate lcov coverage report
flutter test test/features/games/presentation/cubit/games_list_cubit_test.dart  # single file
```

Test coverage includes:
- `get_latest_ps5_games_test.dart` — use case delegates to the repository correctly
- `games_repository_impl_test.dart` — offline short-circuit + exception-to-failure mapping
- `game_model_test.dart` — JSON parsing edge cases (missing/null fields)
- `games_list_cubit_test.dart` — initial load, error state, and pagination (append + stop at last page)
- `game_detail_cubit_test.dart` — detail load success/failure

### Build a release APK/IPA

```bash
flutter build apk --release --dart-define=RAWG_API_KEY=your_key_here
flutter build ios --release --dart-define=RAWG_API_KEY=your_key_here
```

## Design Decisions & Trade-offs

- **Cubit over Bloc:** simpler surface area for what are essentially two
  "fetch and hold the result" screens; no complex event choreography needed.
- **`dartz`'s `Either`** over throwing exceptions across layers: makes
  failure a first-class, exhaustively-handled return value instead of an
  easily-forgotten `try/catch` at the call site.
- **Single state class with a status enum** per feature instead of a
  `freezed` sealed-union: fewer generated files/build_runner dependency,
  and naturally supports "stale data + new loading indicator" pagination UI.
- **`get_it`** over `provider`-based DI or `riverpod`: minimal boilerplate,
  works well alongside `flutter_bloc`'s own `BlocProvider`, and is easy to
  reason about for a project this size. `BlocProvider` is still used at the
  widget-tree level to scope each Cubit's lifecycle to its screen.
- **Screenshots as a best-effort secondary call:** RAWG splits game details
  and screenshots across two endpoints; rather than fail the whole detail
  screen if screenshots 404/timeout, that call is wrapped separately so the
  core detail content still renders.

## Possible Next Steps

- Local caching (e.g. `hive`/`sqflite`) for offline-first browsing of
  already-seen pages
- Search/filter by genre or platform
- Golden/widget tests for `GamesListPage` and `GameDetailPage`
- CI workflow (GitHub Actions) running `flutter analyze` + `flutter test` on every PR
